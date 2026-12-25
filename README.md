# Tiny interpreter in OCaml

This is a tiny interpreter written in OCaml. I built it to solidify my understanding of the concepts from the "Structure of Higher Level Languages" course (CS450). The main concepts are parsing, abstract syntax trees, environments and closures.

## How it works
A program goes through four stages:

string -> tokens -> expression tree -> value

- `tokenize`: takes the input string and splits it into a list of tokens
- `parse`: takes the tokens and uses pattern matching on their shape to build an expression tree
- `eval`: takes the expression tree and computes its value, using the environment for variables and the heap for references
- `show`: takes the final value and prints it

## Syntax

Every form is written in parentheses, with spaces around each one.

## Syntax

Every form is written in parentheses, with spaces around each one.
| Form              | Example                           | Meaning |
|-------------------|-----------------------------------|---------|
| `( + a b )`       | `( + 3 4 )`                       | Adds two numbers (gives `7`) |
| `( * a b )`       | `( * 3 4 )`                       | Multiplies two numbers (gives `12`) |
| `( let x e1 e2 )` | `( let x 5 ( + x 1 ) )`           | Binds `x` to the value of `e1`, then evaluates `e2` (gives `6`) |
| `( fun x body )`  | `( fun x ( + x 1 ) )`             | Creates a function with parameter `x` (shows as `closure`) |
| `( f arg )`       | `( ( fun x ( + x 1 ) ) 5 )`       | Calls function `f` on `arg` (gives `6`) |
| `( new e )`       | `( new 1 )`                       | Stores the value of `e` on the heap and gives back a reference (shows as `ref 0`) |
| `( deref r )`     | `( let r ( new 1 ) ( deref r ) )` | Reads the value a reference points to (gives `1`) |
| `( set r e )`     | `( let r ( new 1 ) ( set r 9 ) )` | Writes a new value into a reference (gives `9`) |

## Limitations

- Parentheses must have spaces around them. `( + 1 2 )` works, but `(+ 1 2)` does not.
- Only integers, with `+` and `*`. There is no subtraction, division, booleans, `if` or comparison.
- Functions take exactly one argument.
- Mistakes in a program are not reported nicely. A bad program stops with an `Assertion failed` or `Not_found` exception instead of a clear error message.
- The heap is never cleaned up. References are never freed, even when nothing points to them.
- Programs are strings inside `main.ml`. There is no file input or interactive prompt yet.
