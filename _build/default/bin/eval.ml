open Ast
open Heap
open Collector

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
        | Closure (x, body, cenv) ->
           let v = eval env arg in
           roots := env :: !roots;
           let result = eval ((x, v) :: cenv) body in
           roots := List.tl !roots;
           result 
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

    |Gc ->
      List.iter (fun (_, v) -> mark_value v) env;
      List.iter (fun e -> List.iter (fun (_, v) -> mark_value v) e) !roots;
      sweep ();
      Int (heap_size ())
