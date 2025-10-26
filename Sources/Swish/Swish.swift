public func eval(_ expr: Expr, _ env: Environment) -> Expr {
    switch expr {
    // Self-evaluating types
    case .b, .n, .s, .void, .error:
        return expr

    // Symbol lookup
    case .sym(let name):
        if let value = env.get(name) {
            return value
        }
        return .error("Undefined symbol: \(name)")

    // List evaluation
    case .l(let xs):
        guard !xs.isEmpty else { return .l([]) }

        let first = xs[0]
        let args = Array(xs.dropFirst())

        // Check for special forms first (before evaluation)
        if case .sym(let name) = first {
            switch name {
            case "quote":
                return args.first ?? .void

            case "if":
                return evalIf(args, env)

            case "define":
                return evalDefine(args, env)

            case "defun":
                return evalDefun(args, env)

            case "lambda":
                return evalLambda(args, env)

            case "let":
                return evalLet(args, env)

            case "begin":
                return evalBegin(args, env)

            case "set!":
                return evalSet(args, env)

            default:
                break
            }
        }

        // Evaluate first element
        let evalFirst = eval(first, env)

        // Handle macros (don't evaluate args)
        if case .m(_, let macro) = evalFirst {
            let expanded = macro(args)
            return eval(expanded, env)
        }

        // Handle functions (evaluate args)
        if case .f(_, let fn) = evalFirst {
            let evalArgs = args.map { eval($0, env) }
            return fn(evalArgs)
        }

        // Handle lambdas
        if case .lambda(let params, let body, let closure) = evalFirst {
            let evalArgs = args.map { eval($0, env) }
            return evalLambdaCall(params, body, closure, evalArgs)
        }

        return .error("Cannot call \(first)")

    // Callables are self-evaluating
    case .f, .m, .lambda:
        return expr
    }
}

// Special forms
private func evalIf(_ args: [Expr], _ env: Environment) -> Expr {
    guard args.count >= 2 else {
        return .error("if requires at least 2 arguments")
    }

    let condition = eval(args[0], env)

    if case .b(false) = condition {
        return args.count > 2 ? eval(args[2], env) : .void
    } else if case .error = condition {
        return condition
    } else {
        return eval(args[1], env)
    }
}

private func evalDefine(_ args: [Expr], _ env: Environment) -> Expr {
    guard args.count == 2 else {
        return .error("define requires 2 arguments")
    }

    guard case .sym(let name) = args[0] else {
        return .error("define requires a symbol as first argument")
    }

    let value = eval(args[1], env)
    env.define(name, value)
    return .void
}

private func evalDefun(_ args: [Expr], _ env: Environment) -> Expr {
    guard args.count >= 3 else {
        return .error(
            "defun requires at least 3 arguments: (defun name (params) body)"
        )
    }

    guard case .sym(let name) = args[0] else {
        return .error("defun requires a symbol as function name")
    }

    guard case .l(let paramList) = args[1] else {
        return .error("defun requires a list of parameters")
    }

    var params: [String] = []
    for param in paramList {
        guard case .sym(let p) = param else {
            return .error("defun parameters must be symbols")
        }
        params.append(p)
    }

    let body: Expr =
        args.count == 3
        ? args[2] : .l([.sym("begin")] + Array(args.dropFirst(2)))

    let lambda = Expr.lambda(params, body, env)
    env.define(name, lambda)
    return .void
}

private func evalLambda(_ args: [Expr], _ env: Environment) -> Expr {
    guard args.count >= 2 else {
        return .error(
            "lambda requires at least 2 arguments: (lambda (params) body)"
        )
    }

    guard case .l(let paramList) = args[0] else {
        return .error("lambda requires a list of parameters")
    }

    var params: [String] = []
    for param in paramList {
        guard case .sym(let p) = param else {
            return .error("lambda parameters must be symbols")
        }
        params.append(p)
    }

    let body: Expr =
        args.count == 2
        ? args[1] : .l([.sym("begin")] + Array(args.dropFirst()))

    return .lambda(params, body, env)
}

private func evalLambdaCall(
    _ params: [String],
    _ body: Expr,
    _ closure: Environment,
    _ args: [Expr]
) -> Expr {
    guard params.count == args.count else {
        return .error(
            "Function expects \(params.count) arguments, got \(args.count)"
        )
    }

    let localEnv = Environment(parent: closure)
    for (param, arg) in zip(params, args) {
        localEnv.define(param, arg)
    }

    return eval(body, localEnv)
}

private func evalLet(_ args: [Expr], _ env: Environment) -> Expr {
    guard args.count >= 2 else {
        return .error(
            "let requires at least 2 arguments: (let ((bindings)) body)"
        )
    }

    guard case .l(let bindings) = args[0] else {
        return .error("let requires a list of bindings")
    }

    let localEnv = Environment(parent: env)

    for binding in bindings {
        guard case .l(let pair) = binding, pair.count == 2 else {
            return .error("let binding must be (symbol value)")
        }

        guard case .sym(let name) = pair[0] else {
            return .error("let binding must start with a symbol")
        }

        let value = eval(pair[1], env)
        localEnv.define(name, value)
    }

    let body: Expr =
        args.count == 2
        ? args[1] : .l([.sym("begin")] + Array(args.dropFirst()))
    return eval(body, localEnv)
}

private func evalBegin(_ args: [Expr], _ env: Environment) -> Expr {
    var result: Expr = .void
    for arg in args {
        result = eval(arg, env)
        if case .error = result {
            return result
        }
    }
    return result
}

private func evalSet(_ args: [Expr], _ env: Environment) -> Expr {
    guard args.count == 2 else {
        return .error("set! requires 2 arguments")
    }

    guard case .sym(let name) = args[0] else {
        return .error("set! requires a symbol as first argument")
    }

    guard env.get(name) != nil else {
        return .error("Cannot set undefined variable: \(name)")
    }

    let value = eval(args[1], env)
    env.set(name, value)
    return .void
}

// Improved print function
public func print_expr(_ args: [Expr]) -> Expr {
    for arg in args {
        switch arg {
        case .b(let x): print(x, terminator: " ")
        case .l(let xs):
            print("(", terminator: "")
            _ = print_expr(xs)
            print(")", terminator: " ")
        case .n(let x): print(x, terminator: " ")
        case .s(let x): print("\"\(x)\"", terminator: " ")
        case .sym(let x): print(x, terminator: " ")
        case .void: print("void", terminator: " ")
        case .error(let msg): print("ERROR: \(msg)", terminator: " ")
        case .f(let name, _): print("<function:\(name)>", terminator: " ")
        case .m(let name, _): print("<macro:\(name)>", terminator: " ")
        case .lambda(let params, _, _):
            print("<lambda:\(params)>", terminator: " ")
        }
    }
    print()
    return .void
}
