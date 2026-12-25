open Ast
open Heap

let marked : (int, unit) Hashtbl.t = Hashtbl.create 16

let rec mark_value v = 
    match v with
    | Int _ -> ()
    | Ref h ->
        if not (Hashtbl.mem marked h) then begin
            Hashtbl.replace marked h();
            mark_value(Hashtbl.find heap h)
        end
    |Closure (_,_, env) -> List.iter (fun (_,v) -> mark_value v) env

let sweep () =
    let dead =
        Hashtbl.fold
            (fun h _ acc -> if Hashtbl.mem marked h then acc else h :: acc)
            heap[]
    in
    List.iter (fun h -> Hashtbl.remove heap h) dead;
    Hashtbl.reset marked 

let roots : (string * value) list list ref = ref []