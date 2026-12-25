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

type token = LParen | RParen | Atom of string

let token_of_string s =
    match s with 
    | "(" -> LParen
    | ")" -> RParen
    | _ -> Atom s

let tokenize s =
    List.map token_of_string
        (List.filter (fun w -> w <> "")(String.split_on_char ' ' s))
    
let rec parse tokens = 
    match tokens with
    | Atom a :: rest ->
        (match int_of_string_opt a with
        | Some n -> (Num n,rest)
        | None ->(Var a,rest))

    | LParen :: Atom "+" :: rest ->
        let (a, rest1) = parse rest in
        let (b, rest2) = parse rest1 in
        (match rest2 with
            | RParen :: rest3 ->(Add (a,b), rest3)
            | _ -> assert false) 

    | LParen :: Atom "*" :: rest ->
        let (a,rest1) = parse rest in
        let (b,rest2) = parse rest1 in
        (match rest2 with
            | RParen :: rest3 ->(Mul (a,b), rest3)
            | _ -> assert false)

    | LParen :: Atom "let" :: Atom x :: rest ->
        let (e1, rest1) = parse rest in
        let (e2, rest2) = parse rest1 in
        (match rest2 with
            | RParen :: rest3 -> (Let(x,e1,e2), rest3)
            | _ -> assert false)

    | LParen :: Atom "fun" :: Atom x :: rest ->
        let(body,rest1) = parse rest in
        (match rest1 with
            | RParen :: rest2 ->(Fun(x, body), rest2)
            | _ -> assert false)

    | LParen :: Atom "new" :: rest ->
        let (e1, rest1) = parse rest in 
        (match rest1 with
            | RParen :: rest2 -> (New e1, rest2)
            | _ -> assert false)

    | LParen :: Atom "deref" :: rest ->
        let (e1, rest1) = parse rest in
        (match rest1 with
            | RParen :: rest2 -> (Deref e1, rest2)
            | _ -> assert false)
    
    | LParen :: Atom "set" :: rest ->
        let (r,rest1) = parse rest in 
        let (e1, rest2) = parse rest1 in
        (match rest2 with
         | RParen :: rest3 ->(Assign(r, e1), rest3)
         | _ -> assert false)

    | LParen :: rest ->
        let (f, rest1) = parse rest in
        let (arg,rest2) = parse rest1 in
        (match rest2 with
            | RParen :: rest3 -> (App(f, arg), rest3)
            | _ -> assert false)
    | _ -> assert false     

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

let run s = 
    let tokens = tokenize s in
    let (e, _) = parse tokens in
    show (eval [] e)
let () =
  run "( + 3 ( * 2 4 ) )";
  run "( let x 5 ( + x 1 ) )";
  run "( let r ( new 1 ) ( let s r ( let _ ( set s 9 ) ( deref r ) ) ) )"