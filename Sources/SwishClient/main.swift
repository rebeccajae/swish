import Swish
import SwishLib

let env = createGlobalEnvironmentWithStdlib()
let fzfg = #lisp(
    """
    (defun fizzbuzz (n)
      (if (= (mod n 15) 0) "FizzBuzz"
        (if (= (mod n 3) 0) "Fizz"
          (if (= (mod n 5) 0) "Buzz"
            (to-string n)))))
    """
)

_ = eval(fzfg, env)

print("FizzBuzz 1-15 in lisp:")
let printFizzbuzz = eval(#lisp("(map fizzbuzz (range 1 16))"), env)
print(printFizzbuzz)
let fizzbuzz = eval(#lisp("(print (map fizzbuzz (range 1 16)))"), env)
print("Swift interop")
if let fzb = env.getFunction("fizzbuzz") {
    print(fzb)
    let result = (1...15).map({ fzb.call($0).asString! })
    print(result)
}

print(
    eval(
        #lisp(
            """
            (-> "foo,bar,baz"
              (str-split ",")
              length
              (* 5))
            """
        ),
        env
    ).asInt!
)
