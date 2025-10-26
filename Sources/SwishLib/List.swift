import Swish

// Basic list operations
public func car(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("car requires 1 argument")
    }
    guard case .l(let xs) = args[0] else {
        return .error("car: expected list, got \(args[0])")
    }
    guard !xs.isEmpty else {
        return .error("car: empty list")
    }
    return xs[0]
}

public func cdr(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("cdr requires 1 argument")
    }
    guard case .l(let xs) = args[0] else {
        return .error("cdr: expected list, got \(args[0])")
    }
    guard !xs.isEmpty else {
        return .error("cdr: empty list")
    }
    return .l(Array(xs.dropFirst()))
}

public func cons(_ args: [Expr]) -> Expr {
    guard args.count == 2 else {
        return .error("cons requires 2 arguments")
    }
    let elem = args[0]
    if case .l(let xs) = args[1] {
        return .l([elem] + xs)
    }
    return .l([elem, args[1]])
}

public func list(_ args: [Expr]) -> Expr {
    return .l(args)
}

public func length(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("length requires 1 argument")
    }
    guard case .l(let xs) = args[0] else {
        return .error("length: expected list, got \(args[0])")
    }
    return .n(xs.count)
}

public func nth(_ args: [Expr]) -> Expr {
    guard args.count == 2 else {
        return .error("nth requires 2 arguments")
    }
    guard case .n(let n) = args[0] else {
        return .error("nth: first argument must be a number")
    }
    guard case .l(let xs) = args[1] else {
        return .error("nth: second argument must be a list")
    }
    guard n >= 0 && n < xs.count else {
        return .error(
            "nth: index \(n) out of range for list of length \(xs.count)"
        )
    }
    return xs[n]
}

public func isEmpty(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("empty? requires 1 argument")
    }
    guard case .l(let xs) = args[0] else {
        return .error("empty?: expected list, got \(args[0])")
    }
    return .b(xs.isEmpty)
}

// Higher-order functions
// These work by receiving already-evaluated functions (either .f or .lambda)
public func map(_ args: [Expr]) -> Expr {
    guard args.count == 2 else {
        return .error("map requires 2 arguments: function and list")
    }

    let fn = args[0]
    guard case .l(let xs) = args[1] else {
        return .error("map: second argument must be a list")
    }

    var results: [Expr] = []

    for x in xs {
        let result: Expr
        switch fn {
        case .f(_, let f):
            result = f([x])
        case .lambda(let params, let body, let closure):
            guard params.count == 1 else {
                return .error("map: function must take exactly 1 argument")
            }
            let localEnv = Environment(parent: closure)
            localEnv.define(params[0], x)
            result = eval(body, localEnv)
        default:
            return .error("map: first argument must be a function")
        }

        if case .error = result {
            return result
        }
        results.append(result)
    }

    return .l(results)
}

public func filter(_ args: [Expr]) -> Expr {
    guard args.count == 2 else {
        return .error("filter requires 2 arguments: predicate and list")
    }

    let pred = args[0]
    guard case .l(let xs) = args[1] else {
        return .error("filter: second argument must be a list")
    }

    var results: [Expr] = []

    for x in xs {
        let result: Expr
        switch pred {
        case .f(_, let f):
            result = f([x])
        case .lambda(let params, let body, let closure):
            guard params.count == 1 else {
                return .error("filter: predicate must take exactly 1 argument")
            }
            let localEnv = Environment(parent: closure)
            localEnv.define(params[0], x)
            result = eval(body, localEnv)
        default:
            return .error("filter: first argument must be a function")
        }

        if case .error = result {
            return result
        }
        if case .b(true) = result {
            results.append(x)
        }
    }

    return .l(results)
}

public func reduce(_ args: [Expr]) -> Expr {
    guard args.count == 3 else {
        return .error(
            "reduce requires 3 arguments: function, initial value, and list"
        )
    }

    let fn = args[0]
    var accumulator = args[1]
    guard case .l(let xs) = args[2] else {
        return .error("reduce: third argument must be a list")
    }

    for x in xs {
        let result: Expr
        switch fn {
        case .f(_, let f):
            result = f([accumulator, x])
        case .lambda(let params, let body, let closure):
            guard params.count == 2 else {
                return .error("reduce: function must take exactly 2 arguments")
            }
            let localEnv = Environment(parent: closure)
            localEnv.define(params[0], accumulator)
            localEnv.define(params[1], x)
            result = eval(body, localEnv)
        default:
            return .error("reduce: first argument must be a function")
        }

        if case .error = result {
            return result
        }
        accumulator = result
    }

    return accumulator
}

// Append lists
public func append(_ args: [Expr]) -> Expr {
    var result: [Expr] = []
    for arg in args {
        guard case .l(let xs) = arg else {
            return .error("append: all arguments must be lists")
        }
        result.append(contentsOf: xs)
    }
    return .l(result)
}

// Reverse a list
public func reverse(_ args: [Expr]) -> Expr {
    guard args.count == 1 else {
        return .error("reverse requires 1 argument")
    }
    guard case .l(let xs) = args[0] else {
        return .error("reverse: expected list, got \(args[0])")
    }
    return .l(xs.reversed())
}

// Range function
public func range(_ args: [Expr]) -> Expr {
    guard args.count >= 1 && args.count <= 3 else {
        return .error("range requires 1-3 arguments")
    }
    var start = 0
    var end = 0
    var step = 1
    if args.count == 1 {
        guard case .n(let e) = args[0] else {
            return .error("range: arguments must be numbers")
        }
        end = e
    } else if args.count == 2 {
        guard case .n(let s) = args[0],
            case .n(let e) = args[1]
        else {
            return .error("range: arguments must be numbers")
        }
        start = s
        end = e
    } else {
        guard case .n(let s) = args[0],
            case .n(let e) = args[1],
            case .n(let st) = args[2]
        else {
            return .error("range: arguments must be numbers")
        }
        start = s
        end = e
        step = st
        if step == 0 {
            return .error("range: step cannot be 0")
        }
    }
    var result: [Expr] = []
    if step > 0 {
        var current = start
        while current < end {
            result.append(.n(current))
            current += step
        }
    } else {
        var current = start
        while current > end {
            result.append(.n(current))
            current += step
        }
    }
    return .l(result)
}
