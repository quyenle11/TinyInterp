open Ast
open Eval
open Lexer
open Parser


open Runner

let tests = [
  "( gc )";
  "( let make ( fun x ( let r ( new x ) ( fun y ( deref r ) ) ) ) ( let g ( make 7 ) ( gc ) ) )";
  "( let r ( new 0 ) ( let _ ( set r r ) ( gc ) ) )";
  "( let _ ( let a ( new 0 ) ( let _ ( set a a ) 0 ) ) ( gc ) )"
]

let () = List.iter run tests
