import Swish

public func attachStdlib(_ env: Environment) {
    // Math operations
    env.define("+", .f("add", add))
    env.define("-", .f("subtract", subtract))
    env.define("*", .f("multiply", multiply))
    env.define("/", .f("divide", divide))
    env.define("mod", .f("mod", mod))
    env.define("abs", .f("absVal", absVal))
    env.define("min", .f("minVal", minVal))
    env.define("max", .f("maxVal", maxVal))

    // Comparison
    env.define("=", .f("eq", eq))
    env.define("<", .f("lt", lt))
    env.define(">", .f("gt", gt))
    env.define("<=", .f("lte", lte))
    env.define(">=", .f("gte", gte))

    // Boolean operations
    env.define("not", .f("not", not))
    env.define("and", .m("and", and_macro))
    env.define("or", .m("or", or_macro))

    // Type predicates
    env.define("bool?", .f("isBool", isBool))
    env.define("number?", .f("isNumber", isNumber))
    env.define("string?", .f("isString", isString))
    env.define("list?", .f("isList", isList))
    env.define("symbol?", .f("isSymbol", isSymbol))
    env.define("void?", .f("isVoid", isVoid))

    // List operations
    env.define("car", .f("car", car))
    env.define("cdr", .f("cdr", cdr))
    env.define("cons", .f("cons", cons))
    env.define("list", .f("list", list))
    env.define("length", .f("length", length))
    env.define("nth", .f("nth", nth))
    env.define("empty?", .f("isEmpty", isEmpty))
    env.define("append", .f("append", append))
    env.define("reverse", .f("reverse", reverse))
    env.define("range", .f("range", range))

    // Higher-order functions
    env.define("map", .f("map", map))
    env.define("filter", .f("filter", filter))
    env.define("reduce", .f("reduce", reduce))

    // String operations
    env.define("str-concat", .f("strConcat", strConcat))
    env.define("str-length", .f("strLength", strLength))
    env.define("substring", .f("substring", substring))
    env.define("str-upper", .f("strUpper", strUpper))
    env.define("str-lower", .f("strLower", strLower))
    env.define("str-trim", .f("strTrim", strTrim))
    env.define("str-split", .f("strSplit", strSplit))
    env.define("str-join", .f("strJoin", strJoin))

    // Conversion functions
    env.define("to-string", .f("toString", toString))
    env.define("to-number", .f("toNumber", toNumber))

    // I/O
    env.define("print", .f("print_expr", print_expr))

    // Macros
    env.define("->", .m("thread_first", thread_first))
    env.define("->>", .m("thread_last", thread_last))
}

public func createGlobalEnvironmentWithStdlib() -> Environment {
    let env = Environment()
    attachStdlib(env)
    return env
}
