import Swish

public func thread_first(_ args: [Expr]) -> Expr {
    guard args.count >= 2 else { return .void }
    
    var result = args[0]
    
    // Thread through each form
    for i in 1..<args.count {
        switch args[i] {
        case .l(var form):
            // Insert result as first argument after the function
            form.insert(result, at: 1)
            result = .l(form)
        case .sym(let name):
            // If it's just a symbol, treat it as (symbol)
            result = .l([.sym(name), result])
        default:
            // For other types, wrap in a list
            result = .l([args[i], result])
        }
    }
    return result
}

public func thread_last(_ args: [Expr]) -> Expr {
    guard args.count >= 2 else { return .void }
    
    var result = args[0]
    
    // Thread through each form
    for i in 1..<args.count {
        switch args[i] {
        case .l(var form):
            // Append result as last argument
            form.append(result)
            result = .l(form)
        case .sym(let name):
            // If it's just a symbol, treat it as (symbol)
            result = .l([.sym(name), result])
        default:
            // For other types, wrap in a list
            result = .l([args[i], result])
        }
    }
    return result
}
