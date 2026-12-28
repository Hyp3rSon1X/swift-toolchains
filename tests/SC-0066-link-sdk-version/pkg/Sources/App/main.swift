// Not in the public headers; macOS frameworks ask it for the SDK a program was built with.
@_silgen_name("dyld_get_program_sdk_version") func dyld_get_program_sdk_version() -> UInt32
let v = dyld_get_program_sdk_version()
print("program sdk \(v >> 16).\((v >> 8) & 0xff)")
