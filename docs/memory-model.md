# MML Memory Model

MML uses deterministic, compile-time memory management. There is no garbage collector
and no ambient reference counting. The compiler tracks ownership of heap-allocated
values and inserts cleanup calls for values that still belong to the current scope.

The model is affine: a binding cannot be used after transferring ownership. While it owns
a value, it may lend that value repeatedly. There are no lifetime annotations or sigils for
borrowing. Parameters borrow by default; consuming parameters and move captures use `~`.

Restrictions that follow from ownership are stated with their reasons in the relevant sections.
[Implementation limitations](#implementation-limitations) lists compiler restrictions and gaps
that do not follow from those ownership rules.

---

## Design principles

The ownership model exists to keep the language mechanically sympathetic. Allocation,
movement, destruction, and duplication should have a clear cost model.

- **Borrow by default.** Passing a value to an ordinary parameter does not transfer cleanup
  responsibility and does not copy heap data.
- **Move explicitly.** Passing a value to a consuming `~` parameter, returning it, storing it
  in an owned aggregate, or moving it into an owned closure environment transfers ownership.
  A move is not a deep copy.
- **Drop exactly once.** The owner of a heap value is responsible for destroying it exactly
  once. When ownership moves, drop responsibility moves with it.
- **Do not hide cloning.** A clone is the paid duplication path. It should be visible in the
  source-level ownership model rather than inserted to paper over unclear ownership.
- **Reject unclear ownership.** If the compiler cannot prove that a borrow stays within the
  owner's lifetime, the program is rejected.

The compiler's implicit clone insertion is an exception to source-visible duplication;
see [Clone operations](#clone-operations).

---

## Core invariant

- Every heap value has exactly one owner at a time.
- Owned values are destroyed exactly once.
- Borrowed values are never destroyed by the borrower.
- Ownership may be transferred (moved) but not duplicated unless it goes through the clone path.

---

## Heap types

A type is a **heap type** if values of that type require destruction.

- **Native types** that allocate memory, including `String` and `Buffer`.
- **Arrays** own their storage and every initialized element.
- **User-defined structs** that contain a heap-typed or function-typed field (transitively).

Primitive types (`Int`, `Float`, `Bool`, `Unit`) and structs with only primitive fields
need no destruction. A struct still moves into an owning array slot. Reading the
struct back [borrows it from the array](#array-element-borrows).

---

## Ownership states

Every binding tracked by the ownership analyzer is in one of these states:

| State        | Meaning |
|--------------|---------|
| **Owned**    | The binding is responsible for destroying the value. |
| **Mixed**    | The binding owns storage on some paths; a Boolean witness determines cleanup. |
| **Moved**    | Ownership has been transferred; further use is invalid. |
| **Borrowed** | The binding refers to a value owned elsewhere and must not destroy it. |
| **Literal**  | A compile-time constant; never destroyed. |
| **Global**   | A module-level binding or subvalue with static lifetime; never destroyed locally. |

---

## Globals

Globals have static lifetime from the ownership model's point of view.

- A global heap value may be borrowed.
- An ownership transfer requires an explicit `^` copy, leaving the global valid.
- Ordinary scalar copies need no cloning.
- Local cleanup never frees global-backed storage.

Owning aggregates store independent copies of global-backed fields. Their destructors release
those copies. See [Global-backed aggregates](#global-backed-aggregates) for provenance rules.

---

## Non-consuming parameters (default)

Function parameters are non-consuming by default. The callee may use the value, but it
does not become responsible for destroying it.

```mml
fn greet(name: String): Unit =
  println ("Hello " ++ name);
;
```

`name` is borrowed. The caller retains ownership.

---

## Consuming parameters (`~`)

The `~` sigil declares that a parameter consumes its argument:

```mml
fn consume(~s: String): Unit =
  println s;
;
```

Calling `consume s` transfers ownership of `s`. After the call, `s` is `Moved` and cannot
be used again.

A value passed to a consuming parameter must:

1. Be owned.
2. Not be used along any later control-flow path.

Literals and globals have no local owner to transfer. The compiler's handling of fresh ownership
at these boundaries is described under [Clone operations](#clone-operations).

Protocol instance members preserve the consuming parameter markers declared by their signature.
Type checking selects a concrete member, including through local binding inference, before
ownership analysis. The selected member follows the ordinary parameter, return, function-value,
and partial-application ownership rules described here.

---

## Ownership acquisition

A binding becomes `Owned` when it is bound to the result of an allocating expression:

- Calls to allocating functions (`int_to_str`, `readline`, string concatenation, etc.)
- Struct construction where the struct has heap fields
- Conditionals whose result owns storage on every branch

```mml
let s = int_to_str 42;   // Owned
let u = User name role;  // Owned
let x = "hello";         // Literal
```

Not all heap-typed expressions produce new ownership. Borrowed inputs remain borrowed
unless explicitly moved or duplicated through the clone path. A conditional that selects owned
storage on only some branches produces `Mixed` ownership, as described below.

---

## Struct move semantics

Binding a struct with heap fields transfers ownership rather than copying:

```mml
let a = User name role;
let b = a;   // a is Moved, b is Owned
```

This ensures a single owner for the struct and prevents double frees.

---

## Scope-end cleanup

At the end of a scope, the compiler inserts `free` calls for owned bindings that do not
escape. If the scope produces a result, that result is captured first.

```text
Source:
let s = int_to_str 42;
println s

Effect:
s is freed after println returns
```

An owned closure or partial application may be destroyed before a terminal call when
the compiler proves that destruction only releases storage and the call cannot borrow
that closure. Every eager argument runs first, once in source order, so an argument may borrow
the closure to compute a scalar result before cleanup. Transferred values keep their
new owner; conditional cleanup keeps its ownership witness.

Pointer results and aggregates containing pointers can still depend on the closure's
storage even when their own type needs no destructor. Their consumer keeps the owner
alive. This also applies to aliases created before their backing storage moves into a
closure. Local aliases and parameters of immediately invoked lambdas preserve these
dependencies; only proven primitive values without storage references are independent.
Releasing an environment does not release its borrowed captures or the callable that created
it. Sharing those borrowed values does not by itself prevent early environment cleanup.

The proof accepts trusted runtime deallocators and composes through owned captures and
generated struct fields. It requires complete callable origins, including every returned
or conditional alternative. Unknown targets, custom native destructors, and analysis
cycles retain ordinary scope-end cleanup. A recursive call with cleanup still required
afterward remains an ordinary call; eligible calls become loops through the usual tail-call
optimization.

---

## Escaping values

- Returning an owned value moves ownership to the caller.
- Values passed to consuming parameters move ownership to the callee.
- Values moved into owned aggregates or owned closure environments become the responsibility of
  that aggregate or environment.
- Moved values are no longer the responsibility of the original binding.

Returning a value is a move: local cleanup skips the
returned value because drop responsibility has moved to the caller.

---

## Temporary values

Intermediate allocating expressions are turned into temporaries and freed after use:

```text
Source:
println ((int_to_str n) ++ (int_to_str n))

Effect:
A = int_to_str n
B = int_to_str n
R = A ++ B
free A
free B
```

If a temporary is passed to a consuming parameter, ownership transfers and it is not
freed at the call site.

A temporary record used as a field qualifier stays alive through the field's local use.
For example, `println (make_user ()).name` destroys the record after `println`, and
`let name = (make_user ()).name; ...` retains it through the local binding's body.
The projected field remains borrowed. It cannot escape a scope that destroys its owner,
including a conditional branch; bind the owner outside that branch when the borrow must
remain available afterward.

---

## Struct constructors

Constructors of structs with heap fields consume those fields:

```mml
struct User { name: String, role: String };
```

Struct construction is an ownership sink. Passing a value to a heap-typed struct
field transfers ownership to the constructed struct, so the argument must be owned.
Borrowed values cannot be assigned into owning struct fields.

You can think of that as:

```mml
fn User(~name: String, ~role: String): User
```

What happens to each argument depends on its state:

- **Owned** -> moved
- **Literal** -> cloned to create an owned field value (see [Clone operations](#clone-operations))
- **Global** -> compile error; use `^` to provide an independent owned copy
- **Borrowed** -> compile error

---

## Conditional ownership

When ownership depends on control flow, the compiler still makes sure destruction happens
exactly once.

### Both branches allocate

```mml
let s =
  if flag then
    int_to_str a;
  else
    int_to_str b;
  ;
;
```

`s` is always `Owned`.

### Mixed ownership

```mml
let s =
  if flag then
    int_to_str a;
  else
    "none";
  ;
;
```

`s` is `Mixed`: it may or may not own a value. The compiler records a Boolean witness for the
selected result and frees it only when that witness is true. It also retains whether the other
alternatives are literal, global, borrowed, or resource-free values.

Binding `s` to another local moves the complete cleanup obligation, including the witness.
It does not clone the value. The same rule applies when an inner scope produces the result for
an outer local. Unrelated locals still die at the inner scope's exit, and a borrow cannot escape
an owner destroyed there. Conditions and result expressions run once, in their original scopes.

A reference selected by a conditional initializer retains its existing owner. For example,
`let selected = if flag then int_to_str 1; else existing;;` borrows `existing` on that branch;
only the new allocation belongs to `selected`. A borrowing call uses the same distinction for
its temporary: existing references remain borrowed, while fresh scoped results transfer into
the temporary and are destroyed after the call. A direct alias such as `let alias = s`, or an
unconditional scoped result such as `let alias = (let ignored = (); s)`, moves the complete
obligation.

When a consuming call or owning struct field receives a mixed owned/static result, the owned
alternative moves and the static alternative uses the permitted clone operation. A borrowed
alternative cannot supply ownership, even when another branch allocates. A borrowing call may
use either alternative; the caller retains and later destroys only storage it owns.

### Conditional consumption

```mml
let s = int_to_str 1;

if flag then
  consume s;
else
  println s;
;
```

In the non-consuming branch, the compiler inserts a `free` so the value is always
destroyed exactly once.

If `s` itself is mixed, this branch cleanup uses its original ownership witness. Ownership
selection and consumption selection are independent: the retained owned value is destroyed,
while retained static or borrowed storage is left alone. After the merge, the binding is
unavailable because one path transferred it.

---

## Return values and borrow escape

Returning an owned heap value moves ownership to the caller.

Returning a borrowed value from a heap-returning function is invalid:

```mml
fn identity(s: String): String = s;   // error
```

Use a consuming parameter (`~s`) so the function receives ownership to return. A borrow does
not give the function ownership to transfer to its caller.

### Mixed return branches

When a function returns owned storage on one path, its static result branches must also produce
ownership for the caller. The compiler promotes literal results through nested branches
and local scopes; global-backed results require an explicit `^` copy.
See [Clone operations](#clone-operations) for the remaining literal promotion boundary.
Functions whose results are entirely static need no caller cleanup, even if they allocate and
release local temporaries. Calls proven to return literals or globals retain that provenance
through helpers, aliases, and recursion. An unowned return contract alone does not prove a static result;
unknown native results and borrowed parameters do not acquire clone permission.

This applies to a named mixed local or an alias as well as a conditional written directly at the
return. The owned alternative moves without cloning, and the witness selects cloning only for
the literal alternative. Global-backed and borrowed alternatives remain invalid. A value allocated
before a conditional is destroyed on paths that return something else.

The compiler records this promise as a `ReturnContract`, separately from local `Mixed`
ownership. A function with an owning return contract gives the caller an ordinary owned value
on every path; its local witness is not part of the returned value's representation.

---

## Generated memory functions

For each struct with heap fields, the compiler generates a destructor that frees those fields.
Eligible structs also receive Clone instances: scalar fields are copied and other fields use
registered Clone members. This includes scalar-only structs. Structs with function fields,
directly or transitively, do not receive generated Clone instances.

Native Clone instances explicitly call FFI helpers with allocating result contracts. Native
layout and helper naming do not imply clone support. See [Clone operations](#clone-operations).

---

## Closures

A **non-capturing function value** is represented as the same fat pointer shape used for
closures: a function entry pointer plus a null environment pointer. The entry pointer uses the
closure-call ABI and accepts the environment pointer as its final argument, even though it ignores
that value.

A **capturing lambda** (closure) is represented as a fat pointer with a non-null environment
pointer. What matters is how that closure captures.

Direct calls to top-level functions use the plain direct-call ABI. When a named function is used as
a first-class value, codegen creates or reuses a closure-entry wrapper whose body calls the plain
direct symbol.

### Capture semantics

Captured values with runtime storage are written into the environment when the lambda is created.
Unit captures remain available in the closure body without an environment field.

For value types (`Int`, `Float`, `Bool`, etc.), capture is just a copy. The original
binding stays usable.

```mml
fn runWith(a: Int, x: Int): Int =
  let addA = { y: Int -> y + a };   // a is copied into the closure env
  addA x;
;
```

Heap captures split into two cases.

### Borrow closures (default)

Borrow is the default:

- lambda literals use `{ ... }`
- local inner functions use `fn name(...) = ...`

Borrow closures keep their environment on the stack.

- Capturing an **owned** heap binding borrows it; the outer binding stays `Owned`.
- Capturing a **borrowed**, **literal**, or **global** heap binding is also allowed.
- Inside the lambda body, captured heap fields are treated as borrowed.
- Multiple borrow closures may share the same enclosing heap binding.

That stack lifetime is the key restriction: a borrow-capturing closure cannot escape its
defining scope. Returning one is rejected.

```mml
fn withPrefix(prefix: String) =
  let printPrefixed = {
    println (prefix ++ "!");
  };
  printPrefixed ();
;
```

### Move closures (`~`)

Prefix the closure with `~` when it should own its heap captures:

- lambda literals use `~{ ... }`
- local inner functions use `fn ~name(...) = ...`

Move closures allocate their environment on the heap, and the closure value owns it.

- Capturing an **owned** heap binding moves it into the environment.
- The original outer binding becomes `Moved`.
- Capturing a **borrowed** heap binding is rejected.
- Heap literals are cloned into the environment when an owned capture is needed; see
  [Clone operations](#clone-operations).
- For a mixed owned/literal binding, the capture moves the owned alternative and clones only
  the literal alternative. This happens when the closure is created, using the binding's
  ownership witness. The environment holds an owned payload and needs no witness field.
- A mixed binding with a borrowed alternative cannot become an owned capture.
- A move lambda can borrow its owned captures repeatedly, or transfer them through
  consuming calls, local moves, returns, and nested move captures. Transferring a capture
  makes invocation consume the outer lambda too.

```mml
fn makeGreeter(~name: String): Unit -> Unit =
  ~{
    println ("Hello, " ++ name);
  };
;
```

### Closure ownership

A move-capturing closure is an owned heap value. The binding that receives it is
responsible for freeing it, just like any other owned heap object. It can also be passed
to consuming parameters or returned to move ownership to the caller.

Owning captures does not make the closure call-once. Its body can borrow those captures
repeatedly while the environment retains ownership. Transferring a captured value out gives
up that ownership, so the same value cannot be transferred again.

A conditional selecting a call-once owned closure or a non-capturing function can be invoked
directly. The call consumes the selected binding on both paths; cleanup safely ignores the
non-capturing function's null environment. A borrowed closure alternative cannot supply that
ownership.

A payload established from mixed ownership at creation follows these same rules. Dropping the
closure uncalled destroys it; a borrowing invocation retains it; and a return, consuming call,
or nested move capture transfers it once. Moving into an inner closure makes that inner
environment responsible for destruction, even if the inner closure is never invoked.

A move lambda that invokes a consuming PAP capture is call-once. A local binding of the
capture is optional: calling it directly and moving it into a local before calling both
transfer ownership. The invocation takes responsibility for the owned captures, destroys
those it retains, and leaves only the raw outer environment for caller cleanup. Dropping
the lambda uncalled destroys its captures through the environment destructor.
A move lambda can also return its owned PAP instead of invoking it. Returning consumes
the outer lambda, and the returned PAP retains its own call-once contract through local
bindings and higher-order calls.
An ordinary function can likewise receive or allocate an owned argument, move it into a
PAP, and return that PAP. The caller owns the returned environment and may invoke a PAP
that transfers its stored payload only once.
See [returned-lambda-pap.mml](../mml/samples/returned-lambda-pap.mml) for both call forms,
returning the PAP, and
[returned-lambda-pap-borrow-fail.mml](../mml/samples/returned-lambda-pap-borrow-fail.mml)
for the rejected borrowing version.

```mml
fn makeAdder(a: Int): Int -> Int =
  ~{ x: Int -> x + a };
;

fn main() =
  let add5 = makeAdder 5;    // add5 owns the move closure
  let r = apply add5 37;     // add5 is borrowed by apply
  println (int_to_str r)
;                             // add5 is freed here
```

### Environment destruction

When a capturing closure goes out of scope, its environment is destroyed automatically.

For a borrow closure, that just ends the lifetime of the stack environment.

For a move closure, the heap environment is released when the closure goes out of scope.
If it holds heap captures, those are destroyed first.

### Capture style

Closures capture referenced bindings implicitly from the body. The capture mode is
chosen for the whole closure:

- default borrow capture with `{ ... }` / `fn name(...)`
- explicit move capture with `~{ ... }` / `fn ~name(...)`

---

## By-name arguments

For `=> text: String`, the caller supplies a function that produces a string on
demand. The callee borrows this function. Its captures follow the ordinary closure
rules. In particular, a deferred read of `text.length` still borrows `text` during
the call. A later eager argument cannot move it before that read.

Each read has its own result. For a consuming input `=> ~text: String`, passing
`to_str 42` can supply two owned results for two consuming reads. Binding the string
first and passing the local instead would require the wrapper to return a captured
borrow, which is rejected. A consuming call through the wrapper also needs proof
of ownership for a literal. Use `^"hi"` or `^greeting` to make a fresh copy on demand.

A read used only for printing may return a literal or a global without cloning.
An allocating result is released after use. Mixing static and allocated results
at a single indirect call is rejected because the possible callees disagree on
who owns the result.

## Partial applications

A partial application is a function value that stores the arguments already supplied and waits
for the remaining arguments. If a stored payload has a heap type, the PAP environment must know
whether that payload is borrowed or owned.

Supplied eager expressions run once, in source order, when the PAP is created. Calling the PAP
reuses those stored values. This includes `Unit` expressions: their effects occur at creation
even though `Unit` occupies no payload field.

For a by-name input, creation stores the deferred function. Its body runs only on a
read, including for `Unit`. An unused partial application skips those effects.
A partial application retaining a borrowing wrapper cannot outlive its captures.

In a chain that partially applies a returned callable, supplied eager operands run left to right
before the completed callee stages. For `(make (first ())) (second ())`, creation runs `first`,
then `second`, then `make`. The residual PAP retains the returned callee: owned storage
transfers into the PAP, while a non-owning result retains its borrow and escape restrictions.
The PAP remains reusable unless invocation transfers an owned payload or the returned callee
is itself call-once.

### Ownership rules

The same ownership rules apply to PAP payloads as to ordinary values:

- An already-applied non-consuming parameter stores a borrow.
- An already-applied consuming `~` parameter stores ownership only through an explicit move.
- A stored consuming argument with mixed owned/static alternatives is rejected. PAP creation
  does not implicitly clone its static alternative. This is a storage policy, independent of
  the clone permissions for ordinary consuming calls and move closures.
- Borrowed heap payloads may be stored only when the PAP cannot outlive the owner.
- An escaping PAP must not contain borrowed heap payloads.
- Owned heap payloads are destroyed by the PAP environment if the PAP is dropped before it is
  fully applied.
- When a PAP with owned payloads is fully applied, those payloads are forwarded to the consuming
  callee and later PAP cleanup frees only the raw environment.
- A full call consumes a PAP that transfers an owned payload. A second call or use through a
  moved alias is rejected because the first call gives up ownership of the payload. The callee
  may destroy it, return it, or transfer it elsewhere; the PAP cannot supply it again. Passing
  such a PAP to another function requires a consuming `~` parameter because invocation
  consumes the PAP. Borrowing PAPs remain reusable while their owners remain valid.

This rule applies equally to ordinary callables and direct-callable lowering. The source callable
may be direct and non-escaping while the generated PAP value itself escapes; ownership is checked
on the generated value that actually stores the payloads.

An owning function return or an ordinary move capture can establish ownership before a value
reaches PAP storage. Storing that already-owned value transfers it without another clone.

See [pap-ownership.mml](../mml/samples/pap-ownership.mml) for a commented example comparing
a reusable owning closure, a borrowing PAP, and a PAP that transfers its payload on invocation.

### Remaining consuming parameters

A remaining consuming parameter transfers its argument when that argument is supplied.
Creating the PAP does not transfer an argument that has not been supplied yet.

```mml
fn measure(extra: Int, ~text: String): Int = extra + text.length;;

fn example(): Int =
  let measure10 = measure 10;
  let text = int_to_str 123;
  let first = measure10 text;
  let second = measure10 (int_to_str 456);
  first + second;
;
```

The first invocation moves `text`. Each invocation supplies a fresh owned String, and
`measure10` retains its scalar capture, so it can be reused. Borrowed arguments and later
uses of moved arguments are rejected. Aliases, returned PAPs, and higher-order calls preserve
the consuming contract.

In staged application, supplying a consuming argument moves it into the next PAP if more
arguments remain. That PAP must either destroy the payload on drop or transfer it once on
invocation. A PAP with both stored and remaining consuming arguments still obeys this
call-once rule for its stored payloads.

### PAPs in struct fields

An owning struct can receive an owned PAP or move closure. Construction moves the function
value into the field, and the original binding becomes unavailable. This applies to scalar
PAPs even when a constant payload allows codegen to omit the environment allocation.
Non-capturing ordinary functions are also accepted; their null environments need no cleanup.
Borrowing PAPs and borrow-capturing closures cannot enter owning fields.

```mml
struct Holder { f: Int -> Int };
fn add(a: Int, b: Int): Int = a + b;;

fn example(): Int =
  let p = add 1;
  let holder = Holder p;
  let first = holder.f 2;
  holder.f first;
;
```

The holder owns the environment through moves, returns, and nesting in other structs. Its
destructor releases the environment once. Function-bearing structs have no generated clone
helper, including structs that contain them transitively.

Field calls preserve the callable's return ownership: allocated results need cleanup, while
static results do not. Callable alternatives reaching the same indirect call must agree on
result ownership and which remaining parameters consume their arguments. Mixing either
contract at that call is rejected.

A field access lends the function value. A local alias can call it while its owner is alive;
it cannot return the borrowed field or transfer it into another owning field or consuming
function parameter. Pass the whole holder to a consuming parameter to transfer its ownership.

Calling a PAP that transfers a stored payload requires ownership of the enclosing aggregate.
An aggregate selected from mixed allocating and borrowed branches cannot authorize this call.
The call marks that field consumed; later calls through the field or its aliases are rejected.
Other fields remain usable, but the aggregate cannot be passed or returned as a whole after
one of its fields is consumed. At scope end its destructor releases the consumed field's raw
environment and destroys any remaining fields. Conditional calls retain this cleanup behavior.
Remaining consuming arguments still move at invocation and do not make a reusable PAP call-once.

### Nested consuming PAP calls

A consuming PAP can be called inside an allocating argument expression:

```mml
println (int_to_str (consuming 0));
```

This transfers the stored payload once, just as binding `consuming 0` to a local result
would. The returned `Int` needs no heap ownership. The String allocated by `int_to_str`
is borrowed by `println` and destroyed after the call.

Eager arguments are evaluated once, in source order. A move in an argument remains visible to
later arguments and statements; nesting does not permit another call to the consumed PAP.
See [pap-nested-consuming.mml](../mml/samples/pap-nested-consuming.mml) for both forms.

An argument conditional can select an allocated value or borrow an existing value. When the
parameter borrows, the caller destroys only an allocated result after the call. Conditions
run once, including effectful nested predicates. When the parameter consumes, each branch
must supply ownership: owned sources move, borrowed sources are rejected, and static values
use the implicit clone boundary described below.

### Environment cleanup

For a transfer-bearing PAP, the generated entry changes its environment destructor to the raw
deallocator before forwarding the payload. The consuming caller dispatches destruction after
the call. A dropped, uncalled PAP retains its payload destructor. This keeps the same closure
representation for borrowing and consuming higher-order calls.

PAPs and move closures share the [scope-end cleanup](#scope-end-cleanup) placement rules.
Storage-only cleanup can run after terminal-call arguments and before the call when no
argument or callee retains the owner. Borrowed closures and aliases keep the owner alive.
Custom or unknown payload destructors retain their execution order.

---

## Implementation limitations

These restrictions describe compiler support. Ownership alone does not require them.
Use-after-move rejection and keeping borrows within their owners' lifetimes remain model rules.

### Array element borrows

Reading a scalar copies it. Reading an aggregate, including a scalar-only struct,
borrows it from the array. A pointer projected from a borrowed string retains the
borrow. A function can return an independent copy made with `^` or a copied scalar.
It cannot return the borrowed element.

Replacing any slot ends all earlier element borrows of that array. The compiler
checks borrows held in arguments, closures and local aliases through calls.
For nested arrays, updating `row.[0]` leaves `row` usable. Replacing an element
of `rows` invalidates a row borrowed from `rows`. A fresh read starts a new borrow.
The write installs the replacement before destroying the displaced value.

Calling a closure that is stored in an array uses its slot until the call returns. The call
cannot replace a slot of that array, because that would destroy what the closure captured.

The compiler cannot inspect a native function. A call to one ends the element borrows
of every array it receives, including arrays in struct fields. It can also call any
function it receives, and pass it storage from its other arguments. When the compiler
cannot tell which function the native code receives, the call counts as running every
function of that type that the module uses as a value. This applies to functions inside a
struct or an array, and to a function argument that can come from outside the module.

Unless the native function allocates its result, a returned array, string or function may
share storage with the arguments and with other native results. It may also be part of an
array element, so replacing a slot in an array that the function received ends its use.

The compiler does not track a raw pointer that a native function returns, such as a
`RawPtr` or `CharPtr`. Only native code can read through it, and that code must not use
it after the array element or string it points to is replaced, moved or released.

A raw pointer in a returned struct is tracked only when the struct also holds a value that
MML would have to destroy, such as a string, an array, a function or a `Buffer`. The
struct can then be part of an array element, and a pointer read from it ends with the
struct:

```mml
struct View { p: CharPtr, s: String };
fn view(s: String): View = @metal:ffi;;
fn show(p: CharPtr): Unit = @metal:ffi;;

fn test(xs: Array String): Unit =
  let v = view xs.[0];
  xs.[0] = "new";
  show v.p;            // rejected: v can be part of the old element
;
```

The compiler assumes that a native function does not return an array that is itself an
element of an array it stores.

A field of a native struct cannot hold an MML array. Copying a native struct copies its
fields, and the struct may have no destructor, so such an array would have no single
owner. The compiler reports the field at the struct's declaration.

Releasing a closure runs the destructors of the values it owns, whether or not it was
called. A destructor that replaces a slot in a global array therefore ends borrows of
that array's elements. When the compiler does not know which closure is released, for
example one stored in an array, it applies the destructors of every closure that owns
its captures.

The compiler does not follow functions through a cloned array. When the elements of
`handlers` are structs that hold a function, calling a function read from `^handlers` is
rejected. Clone each element instead, as in
`array_init (length handlers) { i -> ^(handlers.[i]) }`. An array of plain functions cannot
be cloned, because functions have no `Clone` instance.

For a call through an array element, the compiler considers every function that the
module puts into any array with the same element type, not only the functions in that
array. A closure that consumes a captured value can be called once, by its owner. When
some array holds such a closure, a call through a slot of another array of that element
type is rejected, even if that array holds only reusable functions:

```mml
fn stash(~s: String): Unit =
  let ys = [~{ x: Int -> (take s) + x }];   // can be called once
  println "stashed";
;

fn run(): Int =
  let xs = [plus1];                         // reusable
  xs.[0] 1;                                 // rejected because of ys
;
```

Call modes, a design option in the
[types, modes and effects discussion](brainstorming/mem/types-modes-effects-discussion.md),
could remove this restriction.

A function without captures has no environment, so `array_init` and `array_new` can
place the same one in every slot. A function with captures must be created for each slot.

### Clone operations

`^value` selects the declared Clone instance, borrows its input, and produces an independent
owned copy. Native instances forward to `clone_String`, `clone_Buffer` and `clone_Rng`.
Each helper explicitly names its `__clone_*` C symbol. Array cloning allocates new
storage and copies scalars or calls the element's Clone member in index order.
Generated struct instances and internal duplication use the same protocol member
lookup. Ownership-tracked instances cannot simply return their borrowed input.

The compiler still inserts implicit clones at these boundaries:

- Literal values passed to consuming parameters or owning struct fields.
- Heap literals captured by move closures, including the literal alternative of a mixed capture.
- Literal return alternatives when the function promises an owned result, including named
  mixed locals and aliases.

These insertions provide owned storage but conceal duplication in the source. They are
implementation exceptions to the model's source-visible clone operation.

### Global-backed aggregates

Global-backed values remain borrowed through local aliases, nested field projections,
conditional results, and statically proven helper returns. Consuming arguments, owning fields,
owning returns, move-capture payloads, and consuming partial-application payloads reject global
alternatives and require an explicit `^` copy. Ordinary borrowing and scalar copies remain valid.
A closure may reference a global directly without transferring it into its environment.
Unknown helper results remain conservative borrows; an unowned return contract alone does not
establish global provenance. Cloning establishes independent ownership for the result.

---

## Compile-time errors

| Error                         | Cause                                        |
|-------------------------------|----------------------------------------------|
| Use after move                | Using a binding after ownership transfer     |
| Consuming param not last use  | Value used after being consumed              |
| Borrow escape via return      | Returning a borrowed value as owned          |
| Borrowed to consuming param   | Passing a borrowed value to a `~` parameter  |
