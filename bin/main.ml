type expr = 
    |Num of int
    |Add of expr * expr
    |Mul of expr * expr
    |Var of string
    |Let of string * expr * expr
    |Fun of string * expr
    |App of expr * expr
    |New of expr
    |Deref of expr
    |Assign of expr *expr


type value = 
    |Int of int
    |Closure of string * expr * (string * value) list
    |Ref of int

let heap : (int, value) Hashtbl.t = Hashtbl.create 16

let next  = ref 0

let alloc v =
    let h = !next in
    Hashtbl.replace heap h v;
    next := !next +1;
    h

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
    |New e1 -> Ref(alloc(eval env e1))
    |Deref e1 ->
        (match eval env e1 with
        |Ref h -> Hashtbl.find heap h
        | _ -> assert false)
    |Assign (r, e1) ->
        (match eval env r with
        |Ref h ->
            let v = eval env e1 in Hashtbl.replace heap h v;
            v
        | _ -> assert false)


let show v =
  match v with
  | Int n -> print_endline (string_of_int n)
  | Closure _ -> print_endline "closure"
  | Ref h -> print_endline ("ref " ^ string_of_int h)
let () = show (eval [] (Let ("r", New (Num 1),
  Let ("s", Var "r",
    Let ("_", Assign (Var "s", Num 9),
      Deref (Var "r"))))))