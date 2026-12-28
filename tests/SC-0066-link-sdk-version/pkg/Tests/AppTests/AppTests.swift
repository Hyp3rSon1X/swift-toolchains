import Testing
import XCTest

@_silgen_name("dyld_get_program_sdk_version") func dyld_get_program_sdk_version() -> UInt32
func programSDK() -> String { let v = dyld_get_program_sdk_version(); return "\(v >> 16).\((v >> 8) & 0xff)" }

@Test func swiftTesting() { print("swift-testing sdk \(programSDK())") }

final class AppTests: XCTestCase {
  func testXCTest() { print("xctest sdk \(programSDK())") }
}
