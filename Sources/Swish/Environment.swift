public class Environment {
    private var bindings: [String: Expr] = [:]
    private var parent: Environment?

    public init(parent: Environment? = nil) {
        self.parent = parent
    }

    public func get(_ name: String) -> Expr? {
        if let value = bindings[name] {
            return value
        }
        return parent?.get(name)
    }

    public func set(_ name: String, _ value: Expr) {
        bindings[name] = value
    }

    public func define(_ name: String, _ value: Expr) {
        bindings[name] = value
    }

    public func copy() -> Environment {
        let env = Environment(parent: parent)
        env.bindings = bindings
        return env
    }
}
