# Tiny interpreter in OCaml

This is a tiny interpreter written in OCaml. I built it to solidify my understanding of the concepts from the "Structure of Higher Level Languages" course (CS450). The main concepts are parsing, abstract syntax trees, environments and closures, support for garbage collection.

## How it works
A program goes through four stages:

string -> tokens -> expression tree -> value

- `tokenize`: takes the input string and splits it into a list of tokens
- `parse`: takes the tokens and uses pattern matching on their shape to build an expression tree
- `eval`: takes the expression tree and computes its value, using the environment for variables and the heap for references
- `show`: takes the final value and prints it

## Garbage Collection
A heap entry is garbage when no variable, closure or reference can reach its handle. Collection runs only when a program calls `( gc )`.

- Mark: starts from the roots and follows every reference and closure environment, marking each handle it reaches.
- Sweep: goes through the whole heap and deletes every handle that was not marked.
- Roots: the current environment, plus the environments of all callers still waiting on the call stack.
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
| `( gc )`          | `( gc )`                          |  Deletes every heap entry that can no longer be reached and returns how many entries are left|

## Project layout

Each file in `bin/` does one thing, and uses only the files above it.

| File | What it holds |
|------|---------------|
| `ast.ml` | The `expr` and `value` types |
| `heap.ml` | The heap table, `alloc`, and `heap_size` |
| `collector.ml` | Mark and sweep, plus the stack of saved environments |
| `eval.ml` | `eval`, which computes the value of an expression |
| `lexer.ml` | The `token` type and `tokenize` |
| `parser.ml` | `parse`, which builds an expression tree from tokens |
| `runner.ml` | `show` and `run`, which chain all the stages |
| `main.ml` | The test programs |

## Limitations

- Parentheses must have spaces around them. `( + 1 2 )` works, but `(+ 1 2)` does not.
- Only integers, with `+` and `*`. There is no subtraction, division, booleans, `if` or comparison.
- Functions take exactly one argument.
- Mistakes in a program are not reported nicely. A bad program stops with an `Assertion failed` or `Not_found` exception instead of a clear error message.
- Programs are strings inside `main.ml`. There is no file input or interactive prompt yet.
