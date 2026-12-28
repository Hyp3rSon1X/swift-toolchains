import Common
@freestanding(expression) public macro hostArch() -> String = #externalMacro(module: "M", type: "HostArch")
public func report() -> String { "macro=\(#hostArch()) tool=\(generatedOn) code=\(arch())" }
