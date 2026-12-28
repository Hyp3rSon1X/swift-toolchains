import Common
import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxMacros
/// Expands to the architecture the macro itself was built for.
public struct HostArch: ExpressionMacro {
    public static func expansion(of node: some FreestandingMacroExpansionSyntax, in context: some MacroExpansionContext) -> ExprSyntax { "\(literal: arch())" }
}
@main struct Plugin: CompilerPlugin { let providingMacros: [Macro.Type] = [HostArch.self] }
