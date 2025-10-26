public indirect enum Expr: Equatable {
    // Types
    case b(Bool)  // Boolean
    case l([Expr])  // List
    case n(Int)  // Number
    case s(String)  // String
    case sym(String)  // Symbol (unevaluated identifier)
    case void  // Void/Nil/Unit
    case error(String)  // Error type

    // Callables (now with names for debugging)
    case f(String, ([Expr]) -> Expr)  // Function
    case m(String, ([Expr]) -> Expr)  // Macro
    case lambda([String], Expr, Environment)  // Lambda with closure

    // Equatable conformance (best effort for functions)
    public static func == (lhs: Expr, rhs: Expr) -> Bool {
        switch (lhs, rhs) {
        case (.b(let a), .b(let b)): return a == b
        case (.l(let a), .l(let b)): return a == b
        case (.n(let a), .n(let b)): return a == b
        case (.s(let a), .s(let b)): return a == b
        case (.sym(let a), .sym(let b)): return a == b
        case (.void, .void): return true
        case (.error(let a), .error(let b)): return a == b
        case (.f(let a, _), .f(let b, _)): return a == b
        case (.m(let a, _), .m(let b, _)): return a == b
        case (.lambda(let p1, let b1, _), .lambda(let p2, let b2, _)):
            return p1 == p2 && b1 == b2
        default: return false
        }
    }
}
