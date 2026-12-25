type token = LParen | RParen | Atom of string

let token_of_string s =
    match s with 
    | "(" -> LParen
    | ")" -> RParen
    | _ -> Atom s

let tokenize s =
    List.map token_of_string
        (List.filter (fun w -> w <> "")(String.split_on_char ' ' s))