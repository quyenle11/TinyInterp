open Ast
let heap : (int, value) Hashtbl.t = Hashtbl.create 16

let next  = ref 0

let alloc v =
    let h = !next in
    Hashtbl.replace heap h v;
    next := !next +1;
    h
let heap_size () = Hashtbl.length heap 