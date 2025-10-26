import Foundation
import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

@main
struct SwishMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        LispMacro.self,
    ]
}

public struct LispMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        guard let argument = node.arguments.first?.expression,
            let stringLiteral = argument.as(StringLiteralExprSyntax.self)
        else {
            throw MacroError.invalidArgument
        }

        var code = ""
        for segment in stringLiteral.segments {
            if case .stringSegment(let content) = segment {
                code += content.content.text
            }
        }

        let tokens = tokenize(code)
        let expr = try parse(tokens: tokens).expr
        return ExprSyntax(stringLiteral: expr)
    }

    static func tokenize(_ code: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inString = false
        var escaped = false

        for char in code {
            if escaped {
                current.append(char)
                escaped = false
                continue
            }

            if char == "\\" && inString {
                escaped = true
                current.append(char)
                continue
            }

            if char == "\"" {
                if inString {
                    current.append(char)
                    result.append(current)
                    current = ""
                    inString = false
                } else {
                    if !current.isEmpty {
                        result.append(current)
                        current = ""
                    }
                    current.append(char)
                    inString = true
                }
                continue
            }

            if inString {
                current.append(char)
                continue
            }

            if char == "(" || char == ")" {
                if !current.isEmpty {
                    result.append(current)
                    current = ""
                }
                result.append(String(char))
            } else if char.isWhitespace {
                if !current.isEmpty {
                    result.append(current)
                    current = ""
                }
            } else {
                current.append(char)
            }
        }

        if !current.isEmpty {
            result.append(current)
        }

        return result
    }

    static func parse(tokens: [String]) throws -> (
        expr: String, remaining: [String]
    ) {
        var tokens = tokens
        guard !tokens.isEmpty else {
            throw MacroError.invalidArgument
        }

        let token = tokens.removeFirst()

        if token == "(" {
            var elements: [String] = []
            while !tokens.isEmpty && tokens.first != ")" {
                let result = try parse(tokens: tokens)
                elements.append(result.expr)
                tokens = result.remaining
            }

            guard !tokens.isEmpty && tokens.first == ")" else {
                throw MacroError.unmatchedParen
            }
            tokens.removeFirst()

            return (".l([\(elements.joined(separator: ", "))])", tokens)
        } else if token == ")" {
            throw MacroError.unexpectedParen
        } else if let num = Int(token) {
            return (".n(\(num))", tokens)
        } else if token == "true" {
            return (".b(true)", tokens)
        } else if token == "false" {
            return (".b(false)", tokens)
        } else if token.hasPrefix("\"") && token.hasSuffix("\"") {
            // String literal
            let content = token.dropFirst().dropLast()
            let escaped = content.replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"")
            return (".s(\"\(escaped)\")", tokens)
        } else if token.first == "'" {
            // Quote shorthand: 'foo => (quote foo)
            let result = try parse(tokens: tokens)
            return (".l([.sym(\"quote\"), \(result.expr)])", result.remaining)
        } else {
            // It's a symbol (identifier)
            return (".sym(\"\(token)\")", tokens)
        }
    }
}

enum MacroError: Error, CustomStringConvertible {
    case invalidArgument
    case unmatchedParen
    case unexpectedParen

    var description: String {
        switch self {
        case .invalidArgument: return "Invalid macro argument"
        case .unmatchedParen: return "Unmatched parenthesis"
        case .unexpectedParen: return "Unexpected closing parenthesis"
        }
    }
}
