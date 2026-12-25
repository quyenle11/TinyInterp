open Ast
open Eval
open Lexer
open Parser

let show v =
  match v with
  | Int n -> print_endline (string_of_int n)
  | Closure _ -> print_endline "closure"
  | Ref h -> print_endline ("ref " ^ string_of_int h)

let run s = 
    let tokens = tokenize s in
    let (e, _) = parse tokens in
    show (eval [] e)