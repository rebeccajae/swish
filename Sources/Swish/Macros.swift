@freestanding(expression)
public macro lisp(_ code: String) -> Expr =
    #externalMacro(
        module: "SwishMacros",
        type: "LispMacro"
    )
