open Lexer
open Ast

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

    
    | LParen :: Atom "gc" :: RParen ::rest -> (Gc, rest)

    | LParen :: rest ->
        let (f, rest1) = parse rest in
        let (arg,rest2) = parse rest1 in
        (match rest2 with
            | RParen :: rest3 -> (App(f, arg), rest3)
            | _ -> assert false)
    | _ -> assert false     

