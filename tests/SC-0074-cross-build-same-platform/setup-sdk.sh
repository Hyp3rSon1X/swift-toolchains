#!/bin/bash
# setup-sdk.sh <work dir> <aarch64|x86_64>: glibc Swift SDK (Ubuntu 24.04) for that architecture, in two layouts.
#   split:  sysroot/ (C only) + swift-usr/lib/swift (Swift resources)
#   merged: the Swift resources inside sysroot/usr/lib/swift, as swift-sdk-generator lays them out
# The Swift part comes from swift.org's toolchain for that architecture, the C part from Ubuntu's packages.
set -euo pipefail
W=$1; A=$2; V=${SWIFT_VERSION:?}
case "$A" in
  aarch64) deb=arm64; mirror=http://ports.ubuntu.com/ubuntu-ports; dir=ubuntu2404-aarch64; suffix=ubuntu24.04-aarch64;;
  x86_64) deb=amd64; mirror=http://archive.ubuntu.com/ubuntu; dir=ubuntu2404; suffix=ubuntu24.04;;
  *) echo "unknown architecture $A"; exit 2;;
esac
mkdir -p "$W/debs" "$W/sdk" "$W/apt/src" "$W/apt/lists/partial" "$W/apt/cache/archives/partial"; cd "$W"
B=$W/sdk/cross.artifactbundle; mkdir -p "$B/split/sysroot" "$B/split/swift-usr" "$B/merged"
curl -fsSL --retry 3 "https://download.swift.org/swift-$V-release/$dir/swift-$V-RELEASE/swift-$V-RELEASE-$suffix.tar.gz" |
  tar -xz -C "$B/split/swift-usr" --strip-components=2 --wildcards '*/usr/lib/swift/*' '*/usr/lib/swift_static/*' '*/usr/lib/clang/*' &
T=$!
cat > apt/src/cross.sources <<S
Types: deb
URIs: $mirror
Suites: noble noble-updates
Components: main universe
Architectures: $deb
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
S
O="-o Dir::Etc::sourcelist=/dev/null -o Dir::Etc::sourceparts=$W/apt/src -o Dir::State::lists=$W/apt/lists -o Dir::Cache=$W/apt/cache -o APT::Architecture=$deb -o APT::Architectures::=$deb -o APT::Sandbox::User=root"
# shellcheck disable=SC2086
apt-get $O -qq update
# shellcheck disable=SC2086
(cd debs && apt-get $O -qq download libc6 libc6-dev linux-libc-dev libgcc-s1 libgcc-13-dev libstdc++6 libstdc++-13-dev libcrypt-dev libcrypt1 zlib1g zlib1g-dev gcc-13-base)
for d in debs/*.deb; do dpkg-deb --fsys-tarfile "$d" | tar -x -C "$B/split/sysroot" --keep-directory-symlink; done
cd "$B/split/sysroot"
for l in lib lib64; do
  if [ -d $l ] && [ ! -L $l ]; then mkdir -p usr/$l; cp -a $l/. usr/$l/; rm -rf $l; fi
  [ -e usr/$l ] && ln -sfn usr/$l $l
done
find . -type l -lname '/*' | while read -r l; do t=$(readlink "$l"); ln -sfn "$(realpath -m --relative-to="$(dirname "$l")" ".$t")" "$l"; done
wait "$T"; cd "$W"
cp -a "$B/split/sysroot" "$B/merged/"; cp -a "$B/split/swift-usr/lib/." "$B/merged/sysroot/usr/lib/"
meta() {
  echo '{ "schemaVersion": "1.0", "rootPath": "/usr/bin", "linker": { "path": "ld.lld" } }' > "$B/$1/toolset.json"
  cat > "$B/$1/swift-sdk.json" <<J
{ "schemaVersion": "4.0", "targetTriples": { "$A-unknown-linux-gnu": {
  "sdkRootPath": "sysroot", "swiftResourcesPath": "$2/swift", "swiftStaticResourcesPath": "$2/swift_static", "toolsetPaths": ["toolset.json"] } } }
J
}
meta split swift-usr/lib; meta merged sysroot/usr/lib
cat > "$B/info.json" <<J
{ "schemaVersion": "1.0", "artifacts": {
 "cross-split":  { "type": "swiftSDK", "version": "1", "variants": [ { "path": "split" } ] },
 "cross-merged": { "type": "swiftSDK", "version": "1", "variants": [ { "path": "merged" } ] } } }
J
test -f "$B/split/swift-usr/lib/swift/linux/$A/swiftrt.o" && test -f "$B/merged/sysroot/usr/lib/swift/linux/$A/swiftrt.o"
du -sh "$B"/*
