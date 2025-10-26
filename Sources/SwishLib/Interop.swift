import Swish

extension Expr {
    public var asInt: Int? {
        if case .n(let x) = self { return x }
        return nil
    }
    
    public var asString: String? {
        if case .s(let x) = self { return x }
        return nil
    }
    
    public var asBool: Bool? {
        if case .b(let x) = self { return x }
        return nil
    }
    
    public var asList: [Expr]? {
        if case .l(let x) = self { return x }
        return nil
    }
    
    public var asError: String? {
        if case .error(let msg) = self { return msg }
        return nil
    }
    
    // Try to get as native Swift array of specific type
    public func asArray<T>(_ transform: (Expr) -> T?) -> [T]? {
        guard case .l(let exprs) = self else { return nil }
        var result: [T] = []
        for expr in exprs {
            guard let value = transform(expr) else { return nil }
            result.append(value)
        }
        return result
    }
}

public protocol LispConvertible {
    func toLisp() -> Expr
}

extension Int: LispConvertible {
    public func toLisp() -> Expr { .n(self) }
}

extension String: LispConvertible {
    public func toLisp() -> Expr { .s(self) }
}

extension Bool: LispConvertible {
    public func toLisp() -> Expr { .b(self) }
}

extension Array: LispConvertible where Element: LispConvertible {
    public func toLisp() -> Expr {
        .l(self.map { $0.toLisp() })
    }
}

extension Optional: LispConvertible where Wrapped: LispConvertible {
    public func toLisp() -> Expr {
        switch self {
        case .some(let value): return value.toLisp()
        case .none: return .void
        }
    }
}

// MARK: - Calling Lisp from Swift

public struct LispFunction {
    let expr: Expr
    let env: Environment
    
    public init(_ expr: Expr, _ env: Environment) {
        self.expr = expr
        self.env = env
    }
    
    public func call(_ args: Expr...) -> Expr {
        let application = Expr.l([expr] + args)
        return eval(application, env)
    }
    
    public func call(_ args: LispConvertible...) -> Expr {
        let lispArgs = args.map { $0.toLisp() }
        let application = Expr.l([expr] + lispArgs)
        return eval(application, env)
    }
}

extension Environment {
    public func getFunction(_ name: String) -> LispFunction? {
        guard let expr = get(name) else { return nil }
        return LispFunction(expr, self)
    }
}
