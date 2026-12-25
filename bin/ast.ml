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
    |Gc
type value = 
    |Int of int
    |Closure of string * expr * (string * value) list
    |Ref of int