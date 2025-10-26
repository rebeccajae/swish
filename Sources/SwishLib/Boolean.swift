import Swish

// Boolean operations
public func not(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("not requires 1 argument")
    }

    guard case .b(let x) = args[0] else {
        return .error("not: expected boolean, got \(args[0])")
    }
    return .b(!x)
}

// Macros for short-circuit evaluation
public func and_macro(_ args: [Expr]) -> Expr {
    guard !args.isEmpty else { return .b(true) }

    if args.count == 1 {
        return .l([.sym("if"), args[0], .b(true), .b(false)])
    }

    var result = args.last!
    for arg in args.dropLast().reversed() {
        result = .l([.sym("if"), arg, result, .b(false)])
    }

    return result
}

public func or_macro(_ args: [Expr]) -> Expr {
    guard !args.isEmpty else { return .b(false) }

    if args.count == 1 {
        return .l([.sym("if"), args[0], .b(true), .b(false)])
    }

    var result = args.last!
    for arg in args.dropLast().reversed() {
        result = .l([.sym("if"), arg, .b(true), result])
    }

    return result
}

// Type checking predicates
public func isBool(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("bool? requires 1 argument")
    }

    if case .b = args[0] {
        return .b(true)
    }
    return .b(false)
}

public func isNumber(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("number? requires 1 argument")
    }

    if case .n = args[0] {
        return .b(true)
    }
    return .b(false)
}

public func isString(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("string? requires 1 argument")
    }

    if case .s = args[0] {
        return .b(true)
    }
    return .b(false)
}

public func isList(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("list? requires 1 argument")
    }

    if case .l = args[0] {
        return .b(true)
    }
    return .b(false)
}

public func isSymbol(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("symbol? requires 1 argument")
    }

    if case .sym = args[0] {
        return .b(true)
    }
    return .b(false)
}

public func isVoid(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("void? requires 1 argument")
    }

    if case .void = args[0] {
        return .b(true)
    }
    return .b(false)
}
