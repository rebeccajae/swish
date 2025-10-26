import Swish

// Arithmetic operations with error handling
public func add(_ args: [Expr]) -> Expr {
    var sum = 0
    for arg in args {
        guard case .n(let x) = arg else {
            return .error("add: expected number, got \(arg)")
        }
        sum += x
    }
    return .n(sum)
}

public func subtract(_ args: [Expr]) -> Expr {
    guard !args.isEmpty else { return .n(0) }

    var nums: [Int] = []
    for arg in args {
        guard case .n(let x) = arg else {
            return .error("subtract: expected number, got \(arg)")
        }
        nums.append(x)
    }

    if nums.count == 1 { return .n(-nums[0]) }
    return .n(nums.dropFirst().reduce(nums[0], -))
}

public func multiply(_ args: [Expr]) -> Expr {
    var product = 1
    for arg in args {
        guard case .n(let x) = arg else {
            return .error("multiply: expected number, got \(arg)")
        }
        product *= x
    }
    return .n(product)
}

public func divide(_ args: [Expr]) -> Expr {
    guard args.count >= 2 else {
        return .error("divide requires at least 2 arguments")
    }

    var nums: [Int] = []
    for arg in args {
        guard case .n(let x) = arg else {
            return .error("divide: expected number, got \(arg)")
        }
        nums.append(x)
    }

    let first = nums[0]
    for divisor in nums.dropFirst() {
        if divisor == 0 {
            return .error("divide: division by zero")
        }
    }

    return .n(nums.dropFirst().reduce(first, /))
}

public func mod(_ args: [Expr]) -> Expr {
    guard args.count == 2,
        case .n(let a) = args[0],
        case .n(let b) = args[1]
    else {
        return .error("mod requires 2 numbers")
    }

    if b == 0 {
        return .error("mod: division by zero")
    }

    return .n(a % b)
}

// Comparison - NOW RETURNS BOOLEANS
public func eq(_ args: [Expr]) -> Expr {
    guard args.count == 2 else {
        return .error("= requires 2 arguments")
    }

    return .b(args[0] == args[1])
}

public func numEq(_ args: [Expr]) -> Expr {
    guard args.count == 2,
        case .n(let a) = args[0],
        case .n(let b) = args[1]
    else {
        return .error("= requires 2 numbers")
    }
    return .b(a == b)
}

public func lt(_ args: [Expr]) -> Expr {
    guard args.count == 2,
        case .n(let a) = args[0],
        case .n(let b) = args[1]
    else {
        return .error("< requires 2 numbers")
    }
    return .b(a < b)
}

public func gt(_ args: [Expr]) -> Expr {
    guard args.count == 2,
        case .n(let a) = args[0],
        case .n(let b) = args[1]
    else {
        return .error("> requires 2 numbers")
    }
    return .b(a > b)
}

public func gte(_ args: [Expr]) -> Expr {
    guard args.count == 2,
        case .n(let a) = args[0],
        case .n(let b) = args[1]
    else {
        return .error(">= requires 2 numbers")
    }
    return .b(a >= b)
}

// Min and Max
public func minVal(_ args: [Expr]) -> Expr {
    guard !args.isEmpty else {
        return .error("min requires at least 1 argument")
    }

    var nums: [Int] = []
    for arg in args {
        guard case .n(let x) = arg else {
            return .error("min: expected number, got \(arg)")
        }
        nums.append(x)
    }

    return .n(nums.min()!)
}

public func maxVal(_ args: [Expr]) -> Expr {
    guard !args.isEmpty else {
        return .error("max requires at least 1 argument")
    }

    var nums: [Int] = []
    for arg in args {
        guard case .n(let x) = arg else {
            return .error("max: expected number, got \(arg)")
        }
        nums.append(x)
    }

    return .n(nums.max()!)
}

public func lte(_ args: [Expr]) -> Expr {
    guard args.count == 2,
        case .n(let a) = args[0],
        case .n(let b) = args[1]
    else {
        return .error("<= requires 2 numbers")
    }
    return .b(a <= b)
}

// Absolute value
public func absVal(_ args: [Expr]) -> Expr {
    guard args.count == 1,
        case .n(let x) = args[0]
    else {
        return .error("abs requires 1 number")
    }
    return .n(Swift.abs(x))
}
