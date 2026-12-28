// swift-tools-version: 6.4
// Everything a cross build has to keep apart: a macro and a build tool (host), a library used by them and by the target code (host and target), a test and an executable (target).
import CompilerPluginSupport
import PackageDescription
let package = Package(
    name: "Cross",
    products: [.library(name: "CDyn", type: .dynamic, targets: ["C"]), .executable(name: "App", targets: ["App"])],
    dependencies: [.package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0")],
    targets: [
        .target(name: "Common"),
        .macro(name: "M", dependencies: ["Common", .product(name: "SwiftSyntaxMacros", package: "swift-syntax"), .product(name: "SwiftCompilerPlugin", package: "swift-syntax")]),
        .executableTarget(name: "Gen", dependencies: ["Common"]),
        .plugin(name: "P", capability: .buildTool(), dependencies: ["Gen"]),
        .target(name: "C", dependencies: ["M", "Common"], plugins: ["P"]),
        .executableTarget(name: "App", dependencies: ["C"]),
        .testTarget(name: "CTests", dependencies: ["C"]),
    ]
)
