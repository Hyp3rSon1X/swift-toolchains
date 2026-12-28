import Common
import Foundation
try "public let generatedOn = \"\(arch())\"\n".write(toFile: CommandLine.arguments[1], atomically: true, encoding: .utf8)
