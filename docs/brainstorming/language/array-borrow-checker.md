# Array borrow checker: function summaries

Status: **Design approved** on 2026-12-28. Implemented on 2026-12-29, and not accepted by the Author
yet. The choices made during the implementation are in the
[task file](../../../context/tasks/intrinsic-arrays.md#choices-for-the-author).

This document describes how the array borrow checker should handle calls. It expands the
[function summaries](../../../context/tasks/intrinsic-arrays.md#function-summaries-for-the-borrow-analysis)
section of the intrinsic arrays task. **Decided** marks what the Author chose or approved.
Section 12 lists the questions that are still open.

"Today" means the checker before this design, as of commit `a472b33c`. The verdicts given for today
come from compiling the programs with the compiler installed on 2026-12-28. The summaries are
worked out by hand.

## Decisions

An independent review checked the first version of this design. The table holds the decisions on
its findings and on the earlier open questions. The sections below follow them.

| # | Question | State | Decision |
|---|---|---|---|
| 1 | How to name what an unknown function returns (section 3) | Decided | By the call expression. All rounds of a recursion share that name, and a borrow can start at it. Some valid recursive programs can be refused. |
| 2 | How to tell local arrays of different calls apart (section 6) | Decided | Number the local arrays inside each condition: the same number is the same array. Arrays that appear in exactly the same places count as one. |
| 3 | Where to cut a path that keeps growing (section 6) | Decided | At the argument of the recursive call. The path then covers everything below that argument. |
| 4 | Which nested closures share a name (section 5) | Decided | The first closure keeps its own name. Closures that contain a closure of the same lambda share one. |
| 5 | How to avoid reporting one mistake twice (section 8) | Decided | Work out all errors first, without links between conditions. Then hide the error at a use of `t` only if the error at `let t = s` is reported. |
| 6 | Applications that double at each level of nested calls | Decided | Accepted as a known cost. |
| 7 | Whether an error also names the call (section 8) | Decided | Yes, the first call that causes it. |
| 8 | A function parameter that the module never supplies (section 8) | Decided | It counts as an unknown function, so today's refusal stays. |
| 9 | A value borrowed in one branch and new in the other (section 9) | Decided | Stays refused. It is separate work after this redesign. |
| 10 | Whether a summary records that an array escapes (section 3) | Decided | Yes. The later work on storage placement needs it. |
| 11 | Whether path length also has a fixed limit (section 6) | Decided | No. The cut at the argument is enough. |

The Author also approved the definition of an escape (section 3), how applications are told apart
and how function arguments are named (section 5), and the other kinds of conditions (section 7).

## 1. The rule being checked

Reading a non-scalar element of an array borrows it. Writing any slot of the array ends all
earlier borrows of its elements.

```mml
let xs = ["old"];
let x = xs.[0];          // x borrows an element of xs
xs.[0] = int_to_str 1;   // releases "old"
println x;               // refused: the borrow expired
```

The checker ignores the index. It names storage with a **path**, which starts at an **owner**
(a variable) and follows fields and elements:

- `xs.[]` is any element of `xs`.
- `box.items.[]` is any element of the array in the field `items` of `box`.

A write to a path **covers** a borrow when the borrowed path is the written path or lies
below it. A write to `rows.[]` covers a borrow of `rows.[].[]`. The opposite is not true.

In a recursion, a path can be **cut** (section 6). It then stands for any storage below the point
of the cut, so a write covers a borrow when the two can be the same storage or the write can be
above the borrow. In particular, a write below the cut covers a borrow whose path was cut.

**Decided:** this rule does not change. Only the way calls are checked changes.

## 2. Why calls are difficult

A function body can be correct for one caller and wrong for another.

```mml
fn copy_first(src: Array String, dst: Array String): Unit =
  let s = src.[0];
  dst.[0] = "new";
  println s;
;
```

- `copy_first xs ys` is valid.
- `copy_first xs xs` is refused, because the write releases `s`.

Today the checker evaluates the body of the callee again at each call, with the arguments of
that call. This has three problems.

**Repeated work.** Each function below calls the previous one four times:

```mml
fn f0(a: Array String, b: Array String): Unit = a.[0] = "new";;
fn f1(a: Array String, b: Array String): Unit = f0 a b; f0 b a; f0 a a; f0 b b;;
// f2 calls f1 in the same way, and so on
```

Compiling up to `f7` takes 2.9 s, `f8` takes 6.4 s and `f9` takes 19.8 s.

**Merged closures.** This recursion passes a new closure around the previous one each time:

```mml
fn rep(f: Unit -> Unit, k: Int): Unit =
  if k > 0 then rep { f (); println "x"; } (k - 1);
  else f ();
  ;
;
```

No call repeats an earlier one, so the checker merges the captures of nested closures in order
to stop. Three consecutive reviews found programs that were accepted because this merge lost a
write.

**No result.** On some valid programs the analysis never ends, or overflows the stack. They are
listed in [open finding 13](../../../context/tasks/intrinsic-arrays.md#open-findings).

## 3. The approach

**Decided.** Evaluate each function body once, with its parameters and captures as unknowns.
Keep a **summary** of what the function does. A call fills in the unknowns of the summary
instead of evaluating the body.

The parameters and captures of a function are its **inputs**. A summary can refer to the
storage of an input, to the elements that an input borrows, and to an input as a function.

A summary has five parts.

### Writes

The storage that the function can write or move, as paths from its inputs and from module
values.

```
f0:  writes a.[]
f1:  writes a.[], b.[]
f2:  writes a.[], b.[]
```

Storage created inside the function is left out, because the caller cannot name it.

### Result

What the returned value can refer to: paths and borrows from the inputs, and the function that
it returns, if any.

### Conditions

A condition describes an error that only some callers cause. It holds:

- the use to report;
- the borrow that the use needs;
- a write that happens after the borrow starts and before the use.

The use is an error if the write covers the borrow.

```
copy_first:
  writes dst.[]
  condition: `println s` is wrong if dst.[] covers src.[]
```

At `copy_first xs ys` the question is whether `ys.[]` covers `xs.[]`. It does not, and the
condition is dropped. At `copy_first xs xs` it does, and the error is reported.

If the caller does not know either, the condition moves into the caller's summary:

```mml
fn outer(p: Array String, q: Array String): Unit = copy_first p q;;
```

```
outer:
  writes q.[]
  condition: `println s` is wrong if q.[] covers p.[]
```

The borrow can also arrive with an argument:

```mml
fn g(s: String, a: Array String): Unit =
  a.[0] = "new";
  println s;
;
```

```
g:
  writes a.[]
  condition: `println s` is wrong if a.[] covers an element that s borrows
```

`g xs.[0] xs` is refused and `g xs.[0] ["b"]` is accepted.

When both paths have the same owner and the write covers the element, the function reports the
error itself. When the write goes to another part of that owner, the two parts are separate
storage, except in a value that native code supplies: two fields of it can be one array. That
condition is passed on, and only a native value turns it into an error.

**Decided:** a module value can be an owner in a condition.

```mml
let words = ["old"];
fn f(a: Array String): Unit =
  let s = a.[0];
  words.[0] = "new";
  println s;
;
```

```
f:
  writes words.[]
  condition: `println s` is wrong if words.[] covers a.[]
```

`f words` stays refused, and `f xs` stays accepted. Passing a module array to a function that
only reads it needs no clone.

### Applications

An application is a call to a function that is not known yet, because it comes from an input.

```mml
fn around(a: Array String, f: Unit -> Unit): Unit =
  let s = a.[0];
  f ();
  println s;
;
```

```
around:
  applies f
  condition: `println s` is wrong if the writes of that application cover a.[]
```

`around xs { ys.[0] = "new"; }` is accepted and `around xs { xs.[0] = "new"; }` is refused.

The arguments are part of an application, except the scalar ones. `f k` and `f (k - 1)` are the
same application. Without this rule, a recursion that counts down would add a new application in
every round.

**Decided:** the result of an application has a name, which stands for the call expression that
makes it. The result can be called:

```mml
fn h(f: Int -> (Unit -> Unit), a: Array String): Unit =
  let s = a.[0];
  let g = f 1;
  g ();
  println s;
;
```

```
h:
  applies f, giving R
  applies R
  condition: `println s` is wrong if the writes of either application cover a.[]
```

Passing an `f` that returns a function writing to `words` is refused for `h f words` and
accepted for `h f ["b"]`.

The result can also hold a borrow:

```mml
fn view(s: String): String = @metal:ffi;;
fn first(f: String -> String, a: Array String): Unit =
  let s = f a.[0];
  a.[0] = "new";
  println s;
;
```

```
first:
  writes a.[]
  applies f to an element of a, giving R
  condition: `println s` is wrong if a.[] covers an element that R borrows
```

`first view xs` is refused, because the string that `view` returns can be the element itself.
With an MML function that returns a new string, `first` is accepted.

All rounds of a recursion share the name of a result:

```mml
fn loop(w: (Unit -> Unit) -> (Unit -> Unit), g: Unit -> Unit, k: Int): Unit =
  if k > 0 then
    let n = w g;
    loop w n (k - 1);
  else g ();
  ;
;
```

```
loop:
  applies w to g, giving R
  applies w to R, giving R
  applies g
  applies R
```

A separate name for each round would give `w g`, `w (w g)` and so on without end. With one name,
results of different rounds look the same, so some valid recursive programs can be refused.

### Escapes

**Decided:** a summary records which inputs can outlive the call. The later work on
[storage placement](../../../context/tasks/intrinsic-arrays.md#storage-placement-optimization)
uses it to decide whether an array can live on the stack. It does not change any verdict of the
borrow checker.

**Decided:** a value escapes from a function when it escapes itself, or when it escapes
transitively by any means. This holds for every value, not only for arrays. For example, a value
escapes when it moves into

- the result;
- a slot or field of an input or of a module value;
- a parameter that escapes in the called function;
- a local struct, array or closure that itself escapes.

A value that moves to native code or to an unknown function counts as escaping, because the
compiler cannot see what happens to it.

```mml
let grid = [["old"]];
fn keep(~a: Array String): Array (Array String) = [a];;
fn put(rows: Array (Array String), ~a: Array String): Unit = rows.[0] = a;;
fn store(~a: Array String): Unit = grid.[0] = a;;
fn local(~a: Array String): Unit =
  let rows = [["old"]];
  rows.[0] = a;
  println rows.[0].[0];
;
```

```
keep:   a escapes, in the result
put:    a escapes, in a slot of rows
store:  a escapes, in a module value
local:  a does not escape, because rows does not
```

**Decided:** nothing that borrows a value can let the borrow escape, directly or indirectly. So
only a value that moves can escape. The ownership analysis already refuses to return a borrowed
array, to store it in a slot, or to return a closure that captures it by borrow.

An array that a function creates is checked in the same way, at the expression that creates it.
For an application, the answer waits until the function is known. The compiler cannot check that
native code keeps the rule for borrows. That belongs to
[Metal safety](../../../context/tasks/metal-safety.md).

## 4. Checking a call

For a call to a known function:

1. Evaluate the arguments in order, as today.
2. Replace the inputs in the callee's summary with the arguments.
3. Where an argument is a known function, replace each application of that input with the
   effects of the function. This can produce more applications, which are handled the same way.
4. Decide each condition, drop it, or move it to the caller's summary.
5. Apply the writes to the borrows that the caller holds.
6. Add the writes to the caller's own summary, except those to storage that the caller created.
7. Give the call its result, with the inputs replaced in the same way.
8. Pass on the escapes: when an argument reaches a parameter that escapes, it escapes too.

For a call to a function that comes from an input, add an application to the caller's summary.
Every borrow that is alive across the call and used later gets a condition.

## 5. Function values

A closure is the summary of its lambda with the captures filled in at the place where the
closure is created. A captured function contributes its effects:

```
W = { f (); println "x"; }

W:  applies f
```

If `f` is itself such a closure around `g`, the result is again "applies `g`". The
nesting leaves no trace, so nothing has to be merged for captures.

### Telling applications apart

**Decided.** The task's draft joins all applications made by one call expression. That is too
coarse. This program is valid and accepted today:

```mml
fn put(a: Array String): Unit = a.[0] = "new";;
fn loop(f: Array String -> Unit, a: Array String, b: Array String, k: Int): Unit =
  let s = a.[0];
  f b;
  println s;
  if k > 0 then loop f b a (k - 1); ;
;
pub fn main(): Unit = loop put ["a"] ["b"] 3;;
```

The recursion exchanges `a` and `b`. In terms of the inputs of the first call, there are two
cases:

```
s borrows a.[] while f is applied to b
s borrows b.[] while f is applied to a
```

Both come from the expression `f b`. Joining them gives "`s` borrows `a.[]` or `b.[]` while `f`
is applied to `a` or `b`", which would refuse the program.

Instead, two applications are the same when they apply the same function to the same arguments,
leaving out scalars. A condition refers to one application.

### Naming function arguments

**Decided.** An argument of an application can be a closure that makes the same application:

```mml
fn loop(f: (Unit -> Unit) -> Unit, a: Array String, k: Int): Unit =
  a.[0] = "new";
  if k > 0 then f { loop f a (k - 1); }; ;
;
```

Written out, the summary never ends:

```
loop:  writes a.[]
       applies f to { writes a.[], applies f to { writes a.[], applies f to { ... } } }
```

Give each closure that is passed to an application a **name**. The name consists of the lambda,
the storage that it captured and the names of the functions that it captured. The effects of the
closure are stored once under the name, and applications refer to the name:

```
C = the lambda inside loop, capturing f and a

loop:  writes a.[]
       applies f to C
C:     writes a.[]
       applies f to C
```

Suppose that `f` is `run`, which only calls its argument. Applying it runs `C`, which writes
`a.[]` and runs `C` again. `C` is already being evaluated, so the evaluation repeats until the
effects of `C` stop growing. The call writes `a.[]`.

With `run` for `f` and a borrow of `xs` alive across the call, `loop run ["b"] 3` is accepted
today and `loop run xs 3` is refused. Both verdicts must stay.

The captured storage has to be part of the name. If the first `loop` of this section passed
`{ b.[0] = "new"; }` to `f`, one round would capture `b` and the next would capture `a`. With one
name for both, that valid program would be refused.

### What is still merged

A closure can capture an earlier closure of the same lambda, which would put a name inside
itself. **Decided:** the first closure, which captured none of its own lambda, keeps its own name.
All closures that contain a closure of their own lambda share one name. The shared name holds all
the storage and functions that any of them captured, and the effects of all of them.

```
{ g }           its own name
{ { g } }       shared
{ { { g } } }   shared
```

One name for all three would refuse a valid program that is accepted today.

The merge used today also combines captures, and a write is lost when a later lookup misses one.
Here the shared name stores the combined effects next to the combined captures, so finding a write
needs no lookup through nested closures. Every captured array and function is kept. The merge
should therefore only add writes, which can refuse a valid program but cannot accept a wrong one.
This is an argument, not a proof.

### Cost

**Decided:** one kind of program stays slow. Here each level passes two different closures to the
level below, so the number of applications doubles at each level:

```mml
fn n1(h: (Unit -> Unit) -> Unit, f: Unit -> Unit): Unit =
  n0 h { f (); println "x"; };
  n0 h { f (); println "y"; };
;
// n2 calls n1 in the same way, and so on
```

Today, twelve levels take 10 s. Treating closures with equal effects as the same would fix this
program, and can be added if a real program needs it.

### Arrays that a closure owns

A returned or stored closure owns the arrays that it captured. Its callback can call it again:

```mml
fn make(): (Array String -> Unit) -> Unit =
  let ys = ["old"];
  ~{ g: (Array String -> Unit) -> g ys; };
;
pub fn main(): Unit =
  let h = make ();
  h { a: Array String ->      // a is ys
    let s = a.[0];
    h put;                    // writes ys
    println s;                // refused
  };
;
```

`ys` has no name in `main`. The array therefore gets one name for all functions, made from the
captured binding. Every closure of that lambda uses it. A closure that is read from a struct or an
array uses it too, because only a closure that owns its captures can be stored.

Two closures from two calls of `make` own different arrays with one name. With
`let k = make ();` and `k put` in place of `h put`, the program is valid and is refused.

### Closures in array slots

Replacing a slot destroys the closure in it, with everything that it captured. That can happen
while the closure runs:

```mml
let hs = [make ()];
hs.[0] { a: Array String ->
  let s = a.[0];
  hs.[0] = make ();         // destroys the running closure and its array
  println s;                // reads a released string
};
```

The slot therefore has to outlast the call. The error is at `hs.[0]`, the function that is called.
Writing another slot of `hs` counts too, as for every element. A function without captures has
nothing to destroy, so its slot can be replaced.

## 6. Recursion

Functions whose summaries depend on each other form a **group**. A function depends on the
functions it calls, on the closures it creates, and on the functions that can be in a slot or
field that it calls.

The summaries of a group start empty. They are evaluated in rounds until none changes. For `rep`
in section 2:

1. In round 1 the call to `rep` contributes nothing. The `else` branch gives "applies `f`".
2. In round 2 the closure `{ f (); println "x"; }` also gives "applies `f`". Passing it to `rep`
   gives "applies `f`" again.
3. The summary did not change, so the evaluation stops.

### Paths that grow

A recursion over a tree can make a path longer in every round: `t.kids.[]`, then
`t.kids.[].kids.[]`, and so on.

**Decided:** the path is cut at the argument of the recursive call. When a summary of the group
being evaluated is used and a path would enter the same field a second time, the path becomes
"everything below the argument".

```mml
struct T { kids: Array T, names: Array String, tags: Array String };
fn walk(t: T, k: Int): Unit =
  let s = t.kids.[0].tags.[0];
  t.names.[0] = "new";
  if k > 0 then walk t.kids.[0].kids.[0] (k - 1); ;
  println s;
;
```

```
round 1:  writes t.names.[]
round 2:  writes t.names.[], everything below t.kids.[].kids.[]
round 3:  the same
```

`s` borrows `t.kids.[].tags.[]`, which is outside both writes, and `walk` is accepted. Cutting
before the repeated field instead would give "everything below `t.kids.[]`". That includes `tags`
and would refuse this valid program.

Borrows are cut in the same way. A write below the cut covers such a borrow, as section 1 says.

The cut makes a write or a borrow cover more, so a valid recursive program can be refused. A
summary from outside the group is used without a cut. **Decided:** path length has no other limit.

### Why the evaluation ends

- A module has a finite number of functions, lambdas and call expressions, so there is a finite
  number of names for results.
- The cut leaves a finite number of paths.
- A closure name contains its own lambda at most once, because deeper nesting shares a name.
- Scalar arguments do not count.

So there is a finite number of names, applications and conditions. A round only adds to a
summary: borrows are never removed during the evaluation (section 8).

Local storage needs care, because each recursive call creates its own arrays.

### Local storage

A condition can mention an array that the function created itself:

```mml
fn around(f: Array String -> Unit): Unit =
  let ys = ["local"];
  let s = ys.[0];
  f ys;
  println s;
;
```

```
around:
  applies f to ys
  condition: `println s` is wrong if the writes of that application cover ys.[]
```

The caller supplies `f`, so the condition moves to the caller while `ys` belongs to `around`.
Passing a function that writes its argument is refused, and one that only reads it is accepted.

In a recursion, `ys` of one call and `ys` of the next are different arrays. If they share a name,
valid programs are refused. If each call gets a new name, the number of names has no limit.

**Decided:** each condition numbers the local arrays that it mentions. The same number is the same
array, and different numbers are different arrays.

```mml
fn put(a: Array String): Unit = a.[0] = "new";;
fn loop(f: Array String -> Unit, a: Array String, k: Int): Unit =
  let ys = ["local"];
  let s = a.[0];
  f ys;
  println s;
  if k > 0 then loop f ys (k - 1); ;
;
pub fn main(): Unit = loop put ["first"] 3;;
```

```
round 1:  s borrows a.[]  while f is applied to #1
round 2:  s borrows #1.[] while f is applied to #2
round 3:  the same as round 2
```

`put` writes `#2`, which is not `#1`, so the program is accepted.

Numbers alone are not enough when closures capture these arrays. Here each round wraps `g` in a
closure that captures one more array:

```mml
fn run(h: Unit -> Unit): Unit = h ();;
fn loop(f: (Unit -> Unit) -> Unit, g: Unit -> Unit, prev: Array String, k: Int): Unit =
  let ys = [int_to_str k];
  let s = prev.[0];
  f g;
  println s;
  if k > 0 then loop f { prev.[0] = "new"; g (); } ys (k - 1); ;
;
pub fn main(): Unit = loop run { println "go"; } ["first"] 3;;
```

The nested closures share a name (section 5), and that name collects the arrays of every call:

```
round 3:  s borrows #1.[] while f is applied to a closure over #2
round 4:  s borrows #1.[] while f is applied to a closure over #2, #3
round 5:  s borrows #1.[] while f is applied to a closure over #2, #3, #4
```

**Decided:** local arrays that appear in exactly the same places of a condition or an application
count as one. `#2`, `#3` and `#4` appear only in the closure, so they become one array, and round 4
gives the same condition as round 3.

- The evaluation ends, because a condition has a finite number of places and so a finite number
  of ways in which an array can appear in them.
- No error is lost. An error needs one array that is both borrowed and written. That array appears
  in both places, so it never becomes one with an array that appears in only one of them.

The closure writes `#2`, which is not `#1`, so the program is accepted. Today it is refused.

This valid program is refused today. The cause has not been investigated:

```mml
fn loop(f: Unit -> Unit, k: Int): Unit =
  let ys = ["local"];
  let s = ys.[0];
  f ();                 // writes to the array of the previous call
  println s;            // refused, but valid
  if k > 0 then loop { ys.[0] = "new"; } (k - 1); ;
;
pub fn main(): Unit = loop { println "x"; } 2;;
```

## 7. Other checks that depend on the caller

The task's draft gives conditions only to expired borrows. Other checks also depend on
arguments, and evaluating the body at each call handles them today. **Decided:** each becomes a
kind of condition, unless a check at the call is enough.

**One struct stored twice.** A struct without cleanup can move into only one slot.

```mml
struct P { x: Int };
fn pair(~a: P, ~b: P): Array P = [a, b];;
```

`pair p q` is accepted and `pair p p` is refused. The condition is "wrong if `a` and `b` are the
same struct".

**Array initializers.** `array_init` needs a function that supplies a new value for each slot.

```mml
struct P { x: Int };
fn mkp(i: Int): P = P i;;
fn fill(f: Int -> P): Array P = array_init 2 f;;
```

`fill mkp` is accepted. `fill { i: Int -> p; }` is refused, because every slot would share the
captured `p`. The condition holds the initializer that has to be checked, and is decided when
`f` is known.

**Functions borrowed from a slot.** A function read from an array can be called only if the call
does not use up its environment.

```mml
fn take(~s: String): Int = println s; 1;;
fn call(f: Int -> Int): Int = f 1;;
```

`call xs.[0]` is accepted when `xs` holds an ordinary function. It is refused when `xs` holds
`~{ x: Int -> (take s) + x }`, with one error inside `call` and another at the argument. The
error at the argument may be enough on its own. If it is not, the error inside `call` needs a
condition.

**An unknown function that takes ownership.** A borrowed element cannot be given away.

```mml
struct Cell { n: Int };
fn eat(~c: Cell): Int = c.n;;
fn ap(f: Cell -> Int, xs: Array Cell): Int = f xs.[0];;
```

`ap eat [Cell 1]` is refused. With a function that borrows its argument, `ap` is accepted.

**A struct used after it moved through another parameter.**

```mml
fn keep(~a: P, ~b: P): Unit =
  let ps = [a];
  println (int_to_str b.x);
;
```

`keep p p` is refused, because `b` is the struct that moved into the array. `keep p q` is
accepted.

**A borrow that leaves its block through a result.** A borrowed element cannot outlive its array.

```mml
fn mk(f: String -> String): Int =
  let t = (let ys = [int_to_str 1]; f ys.[0]);   // ys is released here
  println t;
  1;
;
```

`mk view` is refused, because the string that the native `view` returns can be the element itself.
With an MML function that returns a new string, `mk` is accepted. The condition is "wrong if the
result of `f` can hold a borrow of `ys`".

Whether an argument that is a struct without cleanup is owned, borrowed or a borrowed element
also changes the checks. As in the task's draft, a function gets one summary for each combination
of these that its callers use.

## 8. Reporting errors

### Functions without a known caller

Today the two cases below differ, in a module that never calls `around` or `copy_first`:

```mml
fn around(f: Array String -> Unit, a: Array String): Unit =
  let s = a.[0];
  f a;
  println s;          // refused: an unknown f can write a
;
fn copy_first(src: Array String, dst: Array String): Unit =
  let s = src.[0];
  dst.[0] = "new";
  println s;          // accepted: src and dst are assumed to be different
;
```

If the module calls `around` with a function that only reads, `around` is accepted, also when it
is `pub`.

**Decided:** both results stay. When the summaries are complete, a function parameter for which the
module supplies no function counts as an unknown function. It can write every array that it
receives, and it can call every function that it receives. This is refused too:

```mml
fn give(f: (Unit -> Unit) -> Unit, a: Array String): Unit =
  let s = a.[0];
  f { a.[0] = "new"; };
  println s;          // refused: an unknown f can call the closure
;
```

Conditions between two different inputs are not reported.

### Repeated errors

After an error at one use, some later uses must not report it again:

```mml
fn copy_first(src: Array String, dst: Array String): Unit =
  let s = src.[0];
  dst.[0] = "new";
  let t = s;          // the error is reported here
  println t;          // and not repeated here
;
```

While the body is evaluated, it is not known whether `s` has expired. The borrow has to stay on
`t`, or a wrong program could be accepted.

**Decided:** every error is worked out first, without looking at repetitions. The error at a use of
`t` is then hidden if the error at `let t = s`, for the same borrow, is in the final list. The
only error of a program can never be hidden this way.

### Naming the call

The error points at the use inside the callee. This `main` gives a single error, at
`println s`, although two calls are wrong:

```mml
copy_first xs xs;
copy_first ys ys;
```

**Decided:** the error also names the first call that makes the condition true.

## 9. What stays the same

- The rules inside one body for borrows, writes, moves and expiry.
- The effects of native calls, which can write every slot they receive and call every function
  they receive.
- The rules for functions read from slots, fields and native code, except the correction below.
- The writes made when closures and values are released.
- The ownership analysis that runs before this one.

[Open finding 14](../../../context/tasks/intrinsic-arrays.md#open-findings) needs a correction to
the lookup of functions in slots. A recursive function that passes on its own array parameter
must not count that as an unknown array.

**Decided:** a value that is an element in one branch and new in the other stays refused:

```mml
let y = if b then xs.[0]; else int_to_str 1;;
println y;         // refused, but valid
```

This is [open finding 19](../../../context/tasks/intrinsic-arrays.md#open-findings). An earlier
correction accepted programs that read released memory, and was withdrawn. It is separate work.

## 10. Alternative not chosen

**Decided against.** A simpler rule refuses a call when storage that the callee writes is shared
between two arguments. It needs no conditions and reports at the call. It also refuses valid
programs:

```mml
fn both(a: Array String, b: Array String): Unit =
  a.[0] = "one";
  b.[0] = "two";
  println a.[0];      // reads the element again, so nothing has expired
;
```

`both xs xs` is accepted today and stays accepted.

## 11. Expected results

These verdicts must hold in the new checker. The last six rows change.

| Program | Today | Expected |
|---|---|---|
| `copy_first xs ys` | accepted | accepted |
| `copy_first xs xs`, directly or through `outer` | refused | refused |
| `f xs`, where `f` writes to `words` | accepted | accepted |
| `f words` | refused | refused |
| `g xs.[0] ["b"]` | accepted | accepted |
| `g xs.[0] xs` | refused | refused |
| `around` with a closure that writes another array | accepted | accepted |
| `around` with a closure that writes the borrowed array | refused | refused |
| `h` with a returned function that writes another array | accepted | accepted |
| `h` with a returned function that writes the borrowed array | refused | refused |
| `loop` that exchanges `a` and `b`, applying `f` to `b` or to a closure that writes `b` | accepted | accepted |
| The same `loop`, writing `a` | refused | refused |
| `loop run ["b"] 3`, with `xs` borrowed | accepted | accepted |
| `loop run xs 3`, with `xs` borrowed | refused | refused |
| `pair p q` | accepted | accepted |
| `pair p p` | refused | refused |
| `fill mkp` | accepted | accepted |
| `fill` with a closure that returns its capture | refused | refused |
| `call xs.[0]`, where `xs` holds an ordinary function | accepted | accepted |
| `call xs.[0]`, where the call uses up the environment | refused | refused |
| `both xs xs` | accepted | accepted |
| `first view xs` | refused | refused |
| `first` with a function that returns a new string | accepted | accepted |
| `loop` of section 3, where `w` returns a function | accepted | accepted |
| `loop put ["first"] 3`, with a local array in each call | accepted | accepted |
| `walk` of section 6 | accepted | accepted |
| `ap eat [Cell 1]` | refused | refused |
| `keep p p` | refused | refused |
| `give`, never called | refused | refused |
| `mk view` | refused | refused |
| `mk` with a function that returns a new string | accepted | accepted |
| `loop` with a closure that writes the previous call's array, at the end of section 6 | refused | accepted |
| `loop` with `prev` and `ys` in section 6 | refused | accepted |
| The same `loop`, where `s` borrows `ys` and the closure writes `ys` | refused | accepted |
| The same `loop`, where `s` borrows `ys`, the closure writes `ys` and the next call gets `prev` | refused | accepted |
| The program with `Box` in open finding 13 | no result in 25 s | accepted |
| `run_all` in open finding 14 | refused | accepted |

The expectations of `ArrayBorrowTests` also stay. The two checkers are then compared on the
programs of the earlier reviews and on generated programs, and every difference is explained.

## 12. Open questions

1. Is the list of checks that depend on the caller (section 7) complete?
2. Can an argument of a recursive call grow by itself, for example when it comes from a result of
   the same group? The cut would then not limit the number of paths. **Answered during the
   implementation:** yes, through a callback. The cut also applies to what the functions of a
   recursive call produce. See choice 5 in the task file.
3. How many conditions and applications do ordinary programs have? The number is finite, but no
   useful limit has been worked out.

## 13. For reviewers

The most useful finding is a small MML program for which the design gives a wrong verdict or does
not end. In order of importance:

1. A program that reads released memory and would be accepted.
2. A program for which the evaluation would not end.
3. A valid program that is accepted today and would be refused.
4. A check that depends on the caller and is missing from section 7.

Compile each program with `mmlc ast <file>.mml` to get today's verdict, and use a time limit.
Report the verdict together with the result that the design gives.
