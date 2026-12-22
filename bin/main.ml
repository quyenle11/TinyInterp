type expr = 
    |Num of int
    |Add of expr * expr
    |Mul of expr * expr
    |Var of string
    |Let of string * expr * expr
    |Fun of string * expr
    |App of expr * expr
type value = 
    |Int of int
    |Closure of string * expr * (string * value) list
let rec eval env e = 
match e with
    |Num n -> Int n
    |Add (a, b) -> 
        (match eval env a, eval env b with
            |Int x, Int y -> Int(x + y)
            | _ -> assert false)
    |Mul (a, b) -> 
        (match eval env a, eval env b with
            |Int x, Int y -> Int(x * y)
            | _ -> assert false)
    |Var (x) ->  List.assoc x env
    |Let (x, e1 ,e2) -> 
        let v = eval env e1 in eval((x,v)::env) e2
    |Fun (x, body) -> Closure(x, body, env)
    |App (f, arg) ->
        (match eval env f with
        |Closure(x,body,cenv)->
            let v  = eval env arg in eval((x,v)::cenv)body 
        | _ -> assert false)




let show v =
  match v with
  | Int n -> print_endline (string_of_int n)
  | Closure _ -> print_endline "closure"

let () = show (eval [] (App (Fun ("x", Add (Var "x", Num 1)), Num 5)))