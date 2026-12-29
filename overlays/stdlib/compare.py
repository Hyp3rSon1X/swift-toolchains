#!/usr/bin/env python3
"""Compares two builds of a library (for example libswiftCore or libswiftDispatch, .so or .a, 64-bit ELF, any architecture).

compare.py same <a> <b>              the same library?
compare.py changed <objects> <a> <b> the same library except for the objects <objects> (comma-separated member names)?

"same", shared library: byte for byte, except the build id and .comment (compiler names).
Archive: the members have the same sections with the same contents, and their relocations name the same symbols. Not compared:
debug info, .comment (compiler vendor), the numbering of the symbol table, .llvm_addrsig (uses these numbers) and .swift_modhash (a
hash that also covers the paths of the build).
"changed", archive: exactly the members <objects> differ, and the global symbols are the same.
"changed", shared library: same exported and imported symbols with the same versions, same dependencies, same section list; prints
the functions that got another size. Exit status 1 when a check fails."""
import struct, sys

def archive(path):
    d = open(path, "rb").read()
    if d[:8] != b"!<arch>\n": sys.exit(f"{path}: not an archive")
    i, names, out = 8, b"", {}
    while i < len(d):
        name, size = d[i:i + 16].decode().strip(), int(d[i + 48:i + 58])
        body = d[i + 60:i + 60 + size]; i += 60 + size + (size & 1)
        if name == "//": names = body; continue
        if name in ("/", "/SYM64/"): continue
        if name[0] == "/": o = int(name[1:]); name = names[o:names.index(b"\n", o)].decode()
        name = name.rstrip("/")
        if name in out: sys.exit(f"{path}: two members named {name}")
        out[name] = body
    return out

def text(table, offset): return table[offset:table.index(b"\0", offset)].decode()

class Elf:
    def __init__(self, data):
        if data[:5] != b"\x7fELF\x02": sys.exit("not a 64-bit ELF file")
        shoff, = struct.unpack_from("<Q", data, 40); count, names = struct.unpack_from("<HH", data, 60)
        raw = [struct.unpack_from("<IIQQQQIIQQ", data, shoff + 64 * k) for k in range(count or 1)]
        if count == 0 or names == 0xffff:   # more than 65279 sections: the real numbers are in section 0
            count, names = count or raw[0][5], raw[0][6] if names == 0xffff else names
            raw = [struct.unpack_from("<IIQQQQIIQQ", data, shoff + 64 * k) for k in range(count)]
        body = lambda s: b"" if s[1] == 8 else data[s[4]:s[4] + s[5]]
        strings = body(raw[names])
        # (name, type, flags, size, link, info, contents, file offset, (alignment, entry size))
        self.sections = [(text(strings, s[0]), s[1], s[2], s[5], s[6], s[7], body(s), s[4], s[8:10]) for s in raw]
    def named(self, name): return next((s for s in self.sections if s[0] == name), None)
    def symbols(self, table):
        """(name, type and binding, section index, value, size, visibility)"""
        t = self.named(table)
        if not t: return []
        strings, extra = self.sections[t[4]][6], next((s[6] for s in self.sections if s[1] == 18), b"")
        out = []
        for k, (n, info, other, shndx, value, size) in enumerate(struct.iter_unpack("<IBBHQQ", t[6])):
            if shndx == 0xffff: shndx, = struct.unpack_from("<I", extra, 4 * k)
            out.append((text(strings, n), info, shndx, value, size, other))
        return out

SKIP = (".debug", ".rela.debug", ".comment", ".symtab", ".strtab", ".shstrtab", ".swift_modhash", ".llvm_addrsig")
def contents(data):
    """What an object file contains, independent of the numbering of its sections and symbols."""
    e = Elf(data); symbols = e.symbols(".symtab"); out = []
    def symbol(k):
        name, info, shndx, value, _, other = symbols[k]
        return (name or e.sections[shndx][0], info, e.sections[shndx][0] if 0 < shndx < 0xff00 else shndx, value, other)
    for name, typ, flags, size, link, info, body, _, layout in e.sections[1:]:
        if name.startswith(SKIP): continue
        # A section that belongs to another one (link order, relocations) names it by number: compare the name.
        owner = [e.sections[k][0] for k, used in ((link, flags & 0x80), (info, typ == 4)) if used]
        if typ == 4: body = [(o, i & 0xffffffff, symbol(i >> 32), a) for o, i, a in struct.iter_unpack("<QQq", body)]
        elif typ == 17:                     # a group: the flag word, then section numbers
            body = [body[:4]] + [e.sections[k][0] for k, in struct.iter_unpack("<I", body[4:]) if not e.sections[k][0].startswith(SKIP)]
        out.append((name, typ, flags & ~0x800, size if typ == 8 else None, body, layout, owner))
    defined = sorted((s[0], s[1], e.sections[s[2]][0] if 0 < s[2] < 0xff00 else s[2], s[3], s[4], s[5]) for s in symbols if s[2] and s[0] and s[1] >> 4)
    return out, defined

mode, *rest = sys.argv[1:]
if mode not in ("same", "changed") or len(rest) != (2 if mode == "same" else 3): sys.exit(__doc__)
expected = set(rest.pop(0).split(",")) if mode == "changed" else set()
a, b = rest
problems = []

if a.endswith(".a"):
    x, y = archive(a), archive(b)
    if list(x) != list(y): problems.append(f"members: only in the first {sorted(set(x) - set(y))}, only in the second {sorted(set(y) - set(x))}, or another order")
    differ, functions = set(), []
    for n in x:
        if n not in y or x[n] == y[n]: continue
        p, q = contents(x[n]), contents(y[n])
        if p != q:
            differ.add(n)
            before, after = {s[0]: s for s in p[0]}, {s[0]: s for s in q[0]}
            functions += [f"{n} {s}" for s in sorted(set(before) | set(after)) if before.get(s) != after.get(s) and not s.startswith(".rela")]
        if [(*s[:2], s[5]) for s in p[1]] != [(*s[:2], s[5]) for s in q[1]]: problems.append(f"{n}: other global symbols")
    if differ != expected: problems.append(f"members that differ: {sorted(differ)}, expected: {sorted(expected)}")
    print(f"{len(x)} members, {len(differ)} differ")
    for f in functions[:20]: print("  differs:", f)
else:
    x, y = open(a, "rb").read(), open(b, "rb").read(); p, q = Elf(x), Elf(y)
    if mode == "same":
        def plain(data, e):
            for n in (".note.gnu.build-id", ".comment"):
                s = e.named(n); data = data[:s[7]] + bytes(s[3]) + data[s[7] + s[3]:]
            return data
        if plain(x, p) != plain(y, q): problems.append(f"contents differ (sizes {len(x)} and {len(y)})")
    else:
        if [s[:3] for s in p.sections] != [s[:3] for s in q.sections]: problems.append("other sections")
        for s in (".gnu.version_d", ".gnu.version_r"):
            if p.named(s)[6] != q.named(s)[6]: problems.append(f"{s} differs")
        # The order of the names follows the first use in the objects, so a changed object may reorder them (SC-0080).
        if sorted(p.named(".dynstr")[6].split(b"\0")) != sorted(q.named(".dynstr")[6].split(b"\0")): problems.append(".dynstr: other names")
        versions = [sorted(zip((s[0] for s in e.symbols(".dynsym")), struct.unpack(f"<{e.named('.gnu.version')[3] // 2}H", e.named(".gnu.version")[6]), strict=True)) for e in (p, q)]
        if versions[0] != versions[1]: problems.append(".gnu.version: other symbol versions")
        for t in (".dynsym", ".symtab"):
            u, v = p.symbols(t), q.symbols(t)
            if sorted((*s[:3], s[5]) for s in u) != sorted((*s[:3], s[5]) for s in v): problems.append(f"{t}: other symbols")
        # DT_NEEDED, DT_SONAME, DT_RPATH, DT_SYMBOLIC, DT_RUNPATH, DT_FLAGS, DT_FLAGS_1 (names are offsets into .dynstr)
        tags = [[(t, v) for t, v in struct.iter_unpack("<QQ", e.named(".dynamic")[6]) if t in (1, 14, 15, 16, 29, 30, 0x6ffffffb)] for e in (p, q)]
        if tags[0] != tags[1]: problems.append("other dependencies or flags in .dynamic")
        sizes = [{}, {}]
        for e, d in ((p, sizes[0]), (q, sizes[1])):
            for s in e.symbols(".symtab"): d.setdefault(s[0], []).append(s[4])
        for n in sorted(sizes[0]):
            if sorted(sizes[0][n]) != sorted(sizes[1].get(n, [])): print("  another size:", n, sizes[0][n], sizes[1].get(n))
    print(f"{len(p.symbols('.dynsym'))} dynamic symbols, {len(p.symbols('.symtab'))} symbols")
for t in problems: print("::error::" + t)
print("result:", mode, "FAILED" if problems else "ok")
sys.exit(bool(problems))
