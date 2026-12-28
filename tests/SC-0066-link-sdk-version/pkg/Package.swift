// swift-tools-version:6.0
import PackageDescription
let package = Package(
  name: "App", platforms: [.macOS(.v14)],
  targets: [.executableTarget(name: "App"), .testTarget(name: "AppTests")])
