# Swish - A Swift Lisp
It's a lisp that's also a Swift!

## What?
This was a goofball project that came out of a desire to make Swift cursed.
It's actually super straight forward, and the intricacies of it are fairly
well-defined. Swish expressions are more-or-less just a pile of Swift lists.
This enables a lot of back-and-forth between Swift code and Swish operations.

## Demo
You can create simple one-off functions and inspect their structure.
```swift
let mapOver = #lisp("(map + (range 1 16))")
print(mapOver)
/*
Swish.Expr.l([
  Swish.Expr.sym("map"),
  Swish.Expr.sym("+"),
  Swish.Expr.l([
    Swish.Expr.sym("range"),
    Swish.Expr.n(1),
    Swish.Expr.n(16)])])
*/
```
In fact, we can define entire function structures with bindings.
```swift
let doubler = #lisp("(defun timesTwo (n) (* n 2))")
print(doubler)
/*
Swish.Expr.l([
  Swish.Expr.sym("defun"),
  Swish.Expr.sym("timesTwo"),
  Swish.Expr.l([
    Swish.Expr.sym("n")]),
  Swish.Expr.l([
    Swish.Expr.sym("*"),
    Swish.Expr.sym("n"),
    Swish.Expr.n(2)])])
*/
```
We can also evaluate our defined functions in a environment.
```swift
let env = createGlobalEnvironmentWithStdlib()
// This will define `timesTwo` in the `env`
_ = eval(doubler, env)
let result = eval(#lisp("(timesTwo 5)"), env)
print(result)
// Swish.Expr.n(10)
```
Or even reuse our defined functions outside of Swish.
```swift
if let dl = env.getFunction("timesTwo") {
    let result = timesTwo.call(.n(5))
    print(result)
    // Swish.Expr.n(10)
}
```
Or inject a Swift function into a environment and call it.
```swift
func timesTwoSwift(_ args: [Expr]) -> Expr {
    guard args.count == 1,
        case .n(let a) = args[0]
    else {
        return .error("timesTwoSwift requires 1 number")
    }
    return .n(2 * a)
}
env.define("tts", .f("tts", timesTwoSwift))
let result = eval(#lisp("(tts 5)"), env)
print(result)
// Swish.Expr.n(10)
```

## Why?
For the lols, I guess. I used to use Clojure a lot to handle data processing
pipelines, and for representing compact expressions, it's pretty handy. This
isn't super well optimized so you should be a little careful about using it in
production, but if you want to, have fun.
