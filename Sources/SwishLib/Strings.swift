import Foundation
import Swish

// String operations
public func strConcat(_ args: [Expr]) -> Expr {
    var result = ""

    for arg in args {
        guard case .s(let str) = arg else {
            return .error("str-concat: expected string, got \(arg)")
        }
        result += str
    }

    return .s(result)
}

public func strLength(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("str-length requires 1 argument")
    }

    guard case .s(let str) = args[0] else {
        return .error("str-length: expected string, got \(args[0])")
    }

    return .n(str.count)
}

public func substring(_ args: [Expr]) -> Expr {
    guard args.count == 3 else {
        return .error("substring requires 3 arguments: string, start, end")
    }

    guard case .s(let str) = args[0],
        case .n(let start) = args[1],
        case .n(let end) = args[2]
    else {
        return .error("substring: invalid arguments")
    }

    guard start >= 0 && end <= str.count && start <= end else {
        return .error("substring: invalid range")
    }

    let startIndex = str.index(str.startIndex, offsetBy: start)
    let endIndex = str.index(str.startIndex, offsetBy: end)

    return .s(String(str[startIndex..<endIndex]))
}

public func strUpper(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("str-upper requires 1 argument")
    }

    guard case .s(let str) = args[0] else {
        return .error("str-upper: expected string, got \(args[0])")
    }

    return .s(str.uppercased())
}

public func strLower(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("str-lower requires 1 argument")
    }

    guard case .s(let str) = args[0] else {
        return .error("str-lower: expected string, got \(args[0])")
    }

    return .s(str.lowercased())
}

public func strTrim(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("str-trim requires 1 argument")
    }

    guard case .s(let str) = args[0] else {
        return .error("str-trim: expected string, got \(args[0])")
    }

    return .s(str.trimmingCharacters(in: .whitespacesAndNewlines))
}

public func strSplit(_ args: [Expr]) -> Expr {
    guard args.count == 2 else {
        return .error("str-split requires 2 arguments: string and separator")
    }

    guard case .s(let str) = args[0],
        case .s(let sep) = args[1]
    else {
        return .error("str-split: expected strings")
    }

    let parts = str.components(separatedBy: sep)
    let exprs = parts.map { Expr.s($0) }

    return .l(exprs)
}

public func strJoin(_ args: [Expr]) -> Expr {
    guard args.count == 2 else {
        return .error("str-join requires 2 arguments: separator and list")
    }

    guard case .s(let sep) = args[0] else {
        return .error("str-join: first argument must be a string")
    }

    guard case .l(let exprs) = args[1] else {
        return .error("str-join: second argument must be a list")
    }

    var strings: [String] = []
    for expr in exprs {
        guard case .s(let str) = expr else {
            return .error("str-join: list must contain only strings")
        }
        strings.append(str)
    }

    return .s(strings.joined(separator: sep))
}

// Conversion functions
public func toString(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("to-string requires 1 argument")
    }

    switch args[0] {
    case .n(let x): return .s(String(x))
    case .b(let x): return .s(String(x))
    case .s(let x): return .s(x)
    case .sym(let x): return .s(x)
    case .void: return .s("void")
    case .l(let xs): return .s("(list of \(xs.count) elements)")
    case .f(let name, _): return .s("<function:\(name)>")
    case .m(let name, _): return .s("<macro:\(name)>")
    case .lambda(let params, _, _): return .s("<lambda:\(params)>")
    case .error(let msg): return .s("ERROR: \(msg)")
    }
}

public func toNumber(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("to-number requires 1 argument")
    }

    switch args[0] {
    case .n(let x): return .n(x)
    case .s(let str):
        if let num = Int(str) {
            return .n(num)
        }
        return .error("to-number: cannot convert \"\(str)\" to number")
    default:
        return .error("to-number: cannot convert \(args[0]) to number")
    }
}
