# Intrinsic arrays

Status: Draft
Ticket: `#202` (`https://github.com/fedesilva/minnieml/issues/202`)

---

## Goal

Give MML a single array type that works for any element type.

Today the language has four separate array types, one per element type, each with
its own set of functions. This design replaces them with one `Array` type and one set
of operations.

- Arrays are a language primitive, like structs.
- `Array` takes one invariant element type parameter.
- Arrays own their elements.
- Array operations are ordinary generic functions with compiler-provided bodies.
- Indexing, indexed assignment and length access are syntax for calls to those functions.
- A non-scalar element read borrows from the array just as a field read borrows from a struct.
- Initial backing storage is heap allocated. Storage placement optimization is a later subtask.

String unification is out of scope. `String` remains a distinct type; arrays may still
contain strings as elements.

---

## Scope

This proposal can be implemented with runtime bounds checks. Static bounds proofs,
refinement types, and validated index types are independent follow-on work, not
prerequisites for intrinsic arrays.

In scope:

- `Array` as a built-in type, written `Array Int`, `Array Float`, `Array String`, and
  so on.
- Array literals: `[1, 2, 3]`, and typed empty literals.
- Indexed reads and writes, plus explicit checked and unchecked calls.
- Use of the built-in `Array` constructor in [generic function signatures](#intrinsic-signatures).
- Sized construction, element access, and length.
- Type checking for array types and array literals.
- Code generation for all of the above.
- Ownership of storage and elements, destruction, and element-dependent cloning.
- Mutation effects and element-borrow tracking, including propagation through calls.

Not in scope:

- User-defined generic types and higher-kinded type variables.
- A general facility for returning borrows from user-defined functions.
- Storage placement optimization in the initial implementation. It has a
  [later subtask](../../../context/tasks/intrinsic-arrays.md#storage-placement-optimization).
- String unification and optimizer work beyond straightforward literal construction.

---

## What this replaces

The standard library provides `IntArray`, `StringArray`, `FloatArray`, and `DoubleArray`.
Each holds a length and a pointer to heap storage. The standard library
also provides a separate construction, element access, length, free, and clone
function for each, and the unchecked accessors exist only for some element types.

The compiler injects the array types through `injectBasicTypes` in
[`Types.scala`](../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/Types.scala)
and the accessors through `injectCommonFunctions` in
[`CommonFunctions.scala`](../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/CommonFunctions.scala).
`prelude.mml` is a reference listing; the compiler does not load it.

This design replaces:

- The four injected types with intrinsic `Array`.
- Their injected functions and matching `mml_runtime.c` implementations with
  compiler-generated operations.

One generic declaration per operation replaces the typed `ar_*` families. For example,
`array_get arr i` infers its result type from `arr`. The compiler specializes the
implementation for that element type and emits the access directly. A small runtime
allocation helper may remain. The compiler generates destruction helpers as needed
and clone helpers only for arrays with cloneable elements.

---

## The array type

### One type constructor

`Array` is a built-in type that takes exactly one type argument: the element type.

```mml
let xs: Array Int = [1, 2, 3];
let ys: Array Float = [1.0, 2.0, 3.0];
let zs: Array (Array Int) = [[1, 2], [3, 4]];
```

`Array` on its own is not a type; it must be applied to an element type. Applying it
to zero or more than one argument is an error.

### Element type matching

The element type parameter is invariant.

`Array A` and `Array B` are the same type only when `A` and `B` are the same type.
There is no widening between array types: an `Array Int` is never accepted where an
`Array Float` is expected, and the other way around.

### Arrays in other positions

An array type can be used anywhere a type can: variable bindings, function parameters
and results, and struct fields.

```mml
struct Grid { width: Int, height: Int, cells: Array Int };

fn row_sum(xs: Array Int): Int = ... ;
```

### Ownership and duplication

Following the [memory-evolution decisions](../mem/mem-evolution.md#decisions),
reads copy scalars and borrow non-scalar elements. Aggregates, including scalar-only
structs and arrays, retain ownership even when their drop operation is a no-op.
Duplicating a borrowed element requires an explicit `Clone` operation.

String literals follow MML's existing [ownership rules](../../memory-model.md#clone-operations).
The compiler supplies an owned copy when a literal initializes an owning slot or
passes to an eager consuming parameter. [Literal promotion](#6-string-literals-in-owning-slots)
applies equally to arrays and structs.

### Mutability

Arrays are mutable. `set` writes a slot in place. The length is fixed when the array
is created.

---

## Surface syntax

### Type syntax

An array type is written by juxtaposition, the element type following `Array`:

- `Array Int`
- `Array String`
- `Array (Array Int)` — parentheses group a nested array type.

### Literal syntax

An array literal is a comma-separated list of elements in square brackets:

- `[1, 2, 3]`
- `["a", "b"]`
- `[]`

All elements must have the same type. That type becomes the element type of the array.

### Empty literal

`[]` calls the [`array_empty` intrinsic](#intrinsic-signatures). It creates an owned
array of fixed length zero. The three bindings below each create an empty `Array Int`.

```mml
let xs: Array Int = [];
let ys: Array Int = array_empty ();
let zs = array_empty Int ();
```

The literal and the call without a type argument both need an expected array type.
Without one, the compiler cannot infer the element type and reports an error.

### Indexed access

```mml
let xs = [1, 2];
let z = xs.[1];
```

`xs.[i]` calls `array_get xs i` with bounds checking. The dot introduces a
projection, just as it does in `person.name`. Field and element projections
can be chained, as in `grid.rows.[i].cells.[j]`.

Indexing requires the dot. Both `f[x]` and `f [x]` apply `f` to the array literal
`[x]`. The parser can distinguish indexing from application without consulting
the receiver's type or the spacing before the brackets.

| Expression | Meaning |
|---|---|
| `f xs.[i]` | Pass the element at index `i` to `f`. |
| `f xs [i]` | Pass `xs` and the one-element array `[i]` to `f`. |
| `(f xs).[i]` | Index the array returned by `f xs`. |

### Indexed mutation

```mml
let xs = [0, 2];
xs.[0] = 1;
```

`xs.[i] = value` calls `array_set xs i value` with bounds checking. Both spellings
evaluate the array, index and replacement once each, in that order.

---

## Operations

### Intrinsic signatures

Each callable intrinsic has a generic declaration. These signatures show the proposed
names and parameter lists. The compiler supplies the bodies.

```text
fn array_get(xs: Array 'T, i: Int): 'T;
fn array_set(xs: Array 'T, i: Int, ~value: 'T): Unit;

fn array_unsafe_get(xs: Array 'T, i: Int): 'T;
fn array_unsafe_set(xs: Array 'T, i: Int, ~value: 'T): Unit;

fn array_length(xs: Array 'T): Int;
fn array_empty(): Array 'T;
fn array_init(size: Int, init: Int -> 'T): Array 'T;
```

The repeated `'T` ties the element type to the result of a read or the value of a
write. Both operations borrow `xs`. The `~` on `value` transfers ownership of the
replacement into the array. Neither operation requires `Clone`.

Use the existing [generic function rules](../../language-reference.md#generic-functions)
for inference, explicit type arguments, function values and partial application.
For `xs: Array String`, the following expressions illustrate the intended behavior.

```mml
let x = array_get xs 0;
let get_string = array_get String;
let get_from_xs = array_get xs;
```

The first call borrows a string. The second binding selects a concrete function of
type `Array String -> Int -> String`. The third binds the array and leaves an
`Int -> String` function. It borrows `xs` and reads a slot only when invoked.
All three forms must preserve the link between a read and its array. The function
type alone cannot express that dependency or the effect of a write.

### Construction

`array_init` is the only intrinsic for sized construction. An initializer that
ignores the index can fill every slot with the same scalar.

```mml
let zeros = array_init 100 { i -> 0 };
```

Every slot must contain a valid initialized value. For non-scalar elements,
including scalar-only aggregates, the initializer must supply a separate owned
value for each slot. Construction imposes no `Clone` constraint on the element type.

Array literals evaluate elements once, in source order. Each slot follows the
[ownership rules for struct fields](../../memory-model.md#struct-constructors).
For example, `["a", "b"]` gives each slot an owned string. An already owned
string moves into its slot. The `Sequence` AST node needs no initializer lambda.

#### Array initialization

Given `make_person: Int -> Person`, these calls use the same specialization of
`array_init`.

```mml
let people = array_init 10 make_person;
let people_explicit = array_init Person 10 make_person;
```

For `array_init n f`, the length determines whether the initializer runs.

- If `n` is negative or the allocation size overflows, panic before allocating
  backing storage or invoking `f`.
- If `n` is zero, return an empty array without invoking `f`.
  This lets `array_init args.length f` produce one result per command-line argument
  even when the program receives no arguments.
- For a valid positive length, invoke `f` exactly once per index in ascending
  order, from `0` through `n - 1`. If `f` prints its argument, `array_init 3 f`
  prints `0`, then `1`, then `2`.

The array takes ownership of each non-scalar result. The initializer and its
captures stay with the caller. A borrowing closure can read configuration to
construct a fresh owned result on each invocation. A reusable move closure
works too. A closure that transfers an owned capture on invocation is call-once
and cannot satisfy this contract.

The callback type `Int -> 'T` alone proves neither reusability nor result ownership.
Check both properties through generic wrappers as well as direct calls.

#### By-name helper

When the initializer ignores the index, an optional library function lets
callers write `array_new 100 0` for a hundred zeros. It uses an ordinary
[by-name parameter](../../language-reference.md#by-name-parameters).

```mml
fn array_new(size: Int, => ~value: 'T): Array 'T =
  array_init size { i -> value };
;
```

Suppose `fresh_person ()` creates a new `Person`. These two calls do the same work.

```mml
let team = array_new 3 (fresh_person ());
let team_explicit = array_init 3 { i -> fresh_person () };
```

`=>` defers `fresh_person ()` until the initializer reads `value`. The initializer
reads it once per slot, so three slots mean three calls. An empty array means
zero calls.

`~` requires [ownership of each result](../../memory-model.md#by-name-arguments).
If `let p = fresh_person ();` runs first, `array_new 3 p` is rejected. Reading
`p` three times still gives access to just one person. If `Person` supports
`Clone`, `array_new 3 (^p)` explicitly makes one copy per slot.

The same ownership check applies to a deferred string literal. Under the current
by-name rules, use `array_new 3 (^"hi")` to produce an owned string on each read.

#### Native array failures to avoid

Keep the backing pointer private. Callers can read [`xs.length`](#length), but
only array construction sets it.

- **Incorrect length.** If `a` has one element, `IntArray 100 a.data` claims it has
  room for 100. A bounds check would accept index 50. A raw pointer carries no
  element count. Count the elements in a literal. For sized construction, use the
  same validated count to allocate storage and set the length. Do not expose a
  constructor that accepts a pointer and an independent length.
- **Uninitialized elements.** `ar_int_new` allocates storage without filling it.
  Make an intrinsic array available to callers only after every slot is initialized.
- **Duplicate owners.** `FloatArray a.length a.data` gives two arrays responsibility
  for freeing one buffer. A move transfers ownership. A clone allocates its own buffer.
- **Dangling pointers.** Returning `a.data` from a function that destroys `a` leaves
  the caller with a pointer to freed storage. Any borrow of the buffer must end
  before the owner releases it.

### Element access

- `array_get arr i` reads the element at index `i`.
- Scalar elements are copied; non-scalar elements are borrowed, including scalar-only
  aggregates.
- Reading does not clone a non-scalar element or move it out of its slot.
- After evaluating `arr`, `i` and `v`, a successful `array_set arr i v` takes the
  old value out of the slot and installs `v`. The array now owns `v`.
- The write [invalidates existing element borrows](#mutation-effects-and-borrows).
  Only then does `array_set` run any required cleanup for the old value, exactly
  once. This order also covers [writes during cleanup](#5-a-destructor-can-write-the-same-slot-again).
- A borrowed non-scalar element cannot supply ownership to `set` without duplication
  through an explicit clone operation supported by its type.

Both check that `i` is within bounds. An out-of-bounds index stops the program with an
error. This matches what the current checked accessors do.

### Unchecked element access

- `array_unsafe_get arr i`
- `array_unsafe_set arr i v`

The same as the checked forms, with no bounds check. They exist for hot loops where
the index is already known to be valid; an out-of-bounds index here is undefined
behavior. The performance-sensitive sample programs depend on these, so they are
included from the start.

Checked and unchecked operations have identical ownership and mutation rules.

### Length

For an array, `xs.length` calls `array_length xs`. The result is a copy of the
fixed length. Reading it leaves element borrows valid.

```mml
let n = xs.length;
```

---

## How it is built

### Type AST

- A dedicated array type node carries the element type.
- Surface type application resolves `Array T` to that node.
- In `Array 'T`, the constructor is fixed and the element type can be a function's
  type variable. Inference and substitution must visit that element type.
- Concrete type keys must distinguish arrays by element type, including nested
  arrays. [Specialization](../../design/compiler-design.md#fnmonomorphizer-after-typechecker)
  and protocol lookup both need this identity.

### Intrinsic implementations

The compiler builds standard functions in
[`CommonFunctions.scala`](../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/CommonFunctions.scala).
A binding (`Bnd`) contains a `Lambda` with declared parameters and a result type.
Native functions have a [`NativeImpl` body](../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/ast/terms.scala).
Use the same declaration structure for intrinsics, with an `IntrinsicImpl` body
identifying the operation the compiler implements.

One possible representation is a closed set of operations carried by `IntrinsicImpl`.

```scala
enum Intrinsic:
  case ArrayGet
  case ArraySet
  case ArrayUnsafeGet
  case ArrayUnsafeSet
  case ArrayLength
  case ArrayEmpty
  case ArrayInit
```

The declaration supplies the signature for name resolution, type checking,
diagnostics and editor queries. The body distinguishes checked from unchecked
access and identifies the operation's ownership and mutation rules. Specialization
preserves that identity so the compiler can lower the operation for the concrete
element type. Recognizing a call by the spelling of its name would lose this
information through aliases and could mistake a shadowing binding for an intrinsic.

The compiler can inject these declarations directly. A possible future spelling
for the same declaration in the prelude is shown below. This syntax is provisional.

```text
fn array_get(xs: Array 'T, i: Int): 'T =
  @metal:intrinsic["array_get"];
;
```

The same body representation could serve other compiler-provided operations,
including [pointer operations](../mem/ptr.md). Arrays do not depend on that extension.

### Term AST

- Lower `xs.[i]`, `xs.[i] = v` and array `xs.length` to ordinary applications of
  the corresponding intrinsic declarations. Preserve source locations and evaluation
  order. Explicit calls and their shorthand share type checks, ownership analysis
  and code generation.
- A `Sequence` node contains an ordered list of expressions, with an empty list for `[]`.
  Every element is an expression: a literal, constructor call, function call, conditional,
  or any other expression whose result becomes an array element.
- Binding, scoping, and expression sequencing retain the lambda/application representation.
  `Sequence` represents collection literals, not statement sequencing.

For example, `let a = [1, 2, 3]` has a `Sequence` initializer with three literal
children. `[(Struct a b), (Struct c d)]` has two constructor-application children.
Type checking establishes their common element type and the resulting array type.

Keep `Sequence` directly in the AST initially. If reusing lambda type checking or
ownership analysis is useful, the compiler may lower it to a generated lambda that
calls array intrinsics. Generated construction code may receive uninitialized array
storage internally. It must initialize every slot exactly once before exposing the
finished array, and must not read or destroy uninitialized elements. This is an
internal lowering choice, not a user-facing initialization API or required desugaring.
Either representation preserves source evaluation order and ownership transfers.

The node also provides a place to support the broader [sequence notation](seq-notation.md)
proposal: retain the element expressions before choosing how to construct a container.
Only array construction is included here. Alternative containers, their desugaring
protocol, and sequence patterns remain separate work.

### Parser

- In type position, parse `Array <type>` as the applied type.
- In term position, parse `[ e1, e2, ... ]` into `Sequence`.
- Parse `.[i]` as a projection alongside `.field`. Projections bind more tightly
  than function application. Recognize indexed assignment after a final element
  projection. Keep ordinary struct field selection available for `xs.length`
  until the receiver type is known.
- Do not add sequence patterns or alternative-container desugaring in this step.

### Type checking

- An array type resolves through `Array` as a built-in constructor with exactly one
  argument.
- For a non-empty literal: infer each element's type, check they all agree, and give
  the literal the type `Array <element>`.
- For `[]`, use the expected array type to specialize `array_empty`. Report a
  dedicated error if the element type cannot be inferred.
- Report a clear error for mixed element types in a literal, and for `Array` applied
  to the wrong number of arguments.

### Code generation

- Element types determine slot size, alignment, and layout.
- Cache concrete element layout information and reuse generated destruction and clone
  helpers for the same element type within a compilation. Direct calls can emit the
  operation inline. A specialized intrinsic used as a function value also needs a
  callable entry that implements the same operation.
- Initial backing storage is heap allocated, matching the existing array families.
- A candidate heap-allocation interface takes the element count, slot size, and required
  alignment. The compiler supplies target-derived layout information; the runtime helper
  allocates backing storage without knowing the source element type.
- Arrays use a length/data-pointer representation; `getelementptr` addresses elements.
- A later storage optimization may use size, scope, and escape information to select
  stack storage. It requires lifetime proof and bounded stack use.
- Checked access emits a bounds check; unchecked access omits it.
- Reads and writes emit loads and stores, plus required element cleanup on replacement.
- Non-empty literals allocate storage and initialize each slot. Scalar constants
  may use a block copy. A block copy must not duplicate non-scalar elements implicitly.
- For a scalar constant literal, codegen may emit a constant data blob, allocate backing
  storage, and copy the blob with `memcpy`. Element widths, byte counts, and alignment come
  from the target layout, not fixed assumptions about `Int`. This remains the optional
  literal optimization listed under Open questions.
- Operation lowering is specialized to each concrete element type.

### Memory and ownership

- Arrays own their heap backing storage and elements.
- Existing ownership, borrowing, transfer, and escape rules apply.
- Storage placement does not change ownership semantics.
- Array destruction runs required element cleanup, then releases heap backing storage.
- Future stack placement must preserve element cleanup while letting backing storage
  expire automatically.
- `^xs` produces independently owned storage and elements. It visits slots in
  ascending index order, copying scalars and invoking `Clone` once per non-scalar
  element, including scalar-only aggregates. Each call borrows its element under
  the ordinary [invalidation rules](#mutation-effects-and-borrows).
- Non-scalar elements without `Clone` are allowed. Their arrays have no clone operation.

### Element borrows are projections

A projection selects part of a value while the enclosing value retains ownership.
For example, `let name = p.name` borrows the string owned by `p`. The type checker
resolves the field to a qualified `Ref`. The
[ownership analyzer](../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala)
records an `OwnershipPath` with the root binding ID and the resolved field IDs.
`fieldAliases` preserves the path through local aliases and `borrowedDependencies`
keeps track of the owners they need. Moving the owner prevents later use of the
borrow. The owner cleans up the field. The alias has no separate cleanup.

Apply the same rule to `let name = xs.[i]` when `xs` contains strings. A completed
`array_get` or `array_unsafe_get` call projects from its first argument. A local
borrow can be read or passed to a borrowing parameter while valid. It cannot
supply a consuming argument, initialize an owning field or escape by return.

```mml
fn first(xs: Array String): String =
  xs.[0];
;

fn first_copy(xs: Array String): String =
  ^(xs.[0]);
;
```

Reject `first` for the same reason as returning `p.name` from a borrowed `Person`
parameter. The caller still owns the array and its strings. `first_copy` returns
an independent string. Binding `xs.[0]` to a local before returning it does not
change either rule. A scalar read such as `xs.[0]` from `Array Int` is a copy and
can be returned directly.

The intrinsic establishes the projection at the call site. An ordinary function
that calls it still follows the [return rules](../../memory-model.md#return-values-and-borrow-escape).
The existing `ReturnContract.Unowned` alone cannot identify the owner of a borrow.
An indirect or partially applied read must retain the source array through the
callable's identity and bound arguments.

#### Draft ownership path

Generalize the field list in `OwnershipPath` to a sequence of projections.

```scala
enum Projection:
  case Field(id: String)
  case Element

case class OwnershipPath(ownerId: String, projections: List[Projection])
```

The examples use source names for the resolved binding and field IDs.

| Expression | Root | Projections in order |
|---|---|---|
| `p.name` | `p` | `Field(name)` |
| `xs.[i]` | `xs` | `Element` |
| `xs.[i].name` | `xs` | `Element`, `Field(name)` |
| `grid.rows.[i].cells.[j]` | `grid` | `Field(rows)`, `Element`, `Field(cells)`, `Element` |

`Element` omits the index because a write invalidates prior borrows at every index
of that array. Track each read separately so a fresh borrow after a write remains
valid even when its path matches an earlier borrow. A temporary array must stay
alive through the local use of its element, just as a
[temporary struct stays alive through a field borrow](../../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/FieldQualifierOwnershipTests.scala).

The analyzer's `isOwnedType` currently delegates to
[`requiresDestruction`](../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/ast/queries/TypeMemoryQueries.scala).
Separate the decision to track a borrow from the decision to emit cleanup. A struct
containing only integers still borrows from its array slot even though destroying
that struct requires no work.

### Mutation effects and borrows

- Element borrows depend on their owning array.
- Replacing an element can invalidate borrows even while the array remains alive.
- Struct field replacement has the same ownership and borrow-validity requirements.
- Mutation effects identify the affected aggregate or argument.
- Effects and borrow dependencies must survive aliases, captures, and function calls.
- Checking only direct writes in the caller is insufficient.

Initial invalidation rule:

1. Track the owning array of each non-scalar element borrow.
2. Any write to that array invalidates all existing element borrows from it.
3. Reject later uses of invalidated borrows; a fresh read is allowed. Reads alone do
   not invalidate borrows.
4. Copied scalar values remain valid.
5. Index-specific tracking is optional later precision.

```mml
let x = xs.[0];
array_set xs 0 replacement;
println x;                  // Rejected: x was invalidated by the write.
```

Enforcement follows calls, including transitive calls, aliases, and captured arrays.
A helper that writes an array invalidates its caller's existing element borrows from
that array. A callee must also be checked when it receives both an array and a borrow
of an element: writing the array and then using that borrow is invalid even if the
caller never uses the borrow again. The same requirement applies to captured borrows.
The analysis must carry the information needed to enforce this rule across call
boundaries; checking direct writes or only uses after a call is insufficient.

See [Backward liveness for borrow invalidation](../mem/backward-liveness.md) for a
candidate analysis using borrow provenance, mutation effects, and future uses.

The [replacement probe](../../../mml/samples/mem/array-element-replacement.mml)
demonstrates the existing runtime gap: overwriting leaks the original string.
Freeing it without a borrow rule would expose a use-after-free.

---

## Migration

1. Add `Array` and the array literal; keep the existing array types in place.
2. Move the sample programs and tests over to `Array`.
3. Remove `IntArray`, `StringArray`, `FloatArray`, `DoubleArray` and their functions from
   `injectBasicTypes` and `injectCommonFunctions` in `semantic.stdlib`.
4. Remove the corresponding registrations in `stdlib/Clones.scala` and `StorageOnlyDestruction`.
5. Remove the matching code from `mml_runtime.c`.
6. Update the reference listing in `prelude.mml`.

Intermediate breakage between these steps is fine.

---

## Implementation order

1. Represent array types, generic intrinsic declarations and bodies, literals and indexed syntax.
2. Check array types, generic calls, literal typing and the empty-literal error.
3. Code generation for an element type that does not own heap memory first
   (`Array Int`), then any element type.
4. Memory handling: destruction, conditional clone support, ownership integration.
5. Construction and access operations, replacement cleanup, and mutation/borrow checks.
6. Tests at each step; migrate the samples last.

---

## Related documents

- [Sequence notation](seq-notation.md) covers broader syntax and other container types.
  This design includes array literals, indexing and indexed assignment.
- [Struct field mutation](../../../context/tasks/struct-field-mutation.md): the shared
  replacement and borrow-invalidation problem.

---

## Appendix: Open questions

1. **Call-effect analysis.** How should the compiler preserve the source of a
   projection and the target of a write through aliases, partial applications,
   higher-order calls, recursion, native calls and captures? Account for borrows
   used inside a call as well as those used afterward. Trace both `array_get xs`
   and `array_set xs i` as function values. The latter must preserve the consuming
   parameter and invalidate borrows on invocation.

2. **Implementation order.** How should the work be split into small executable stages?
   Each stage needs its required ownership handling and cleanup. Aggregate replacement
   must arrive together with borrow invalidation. Refine the implementation outline above
   into stages with explicit dependencies and review points.

3. **Planning gate.** Which details can the execution plan propose? Candidates
   include operation names, [module qualification](#array-module), the concrete
   projection representation and whether to defer constant-literal block copies.

4. **Verification and signoff.** What are the acceptance checks for each stage? Separate
   initial heap-backed array signoff from later storage-optimization signoff. Include
   typing, evaluation order, initialization, bounds, ownership, replacement cleanup,
   calls and captures, and migration in the relevant stages.

### Array module

Nested modules offer a home for the operations. A file is a module, and the proposed
inner-module form is:

```text
module X =
  ...
;
```

The compiler could synthesize an `Array` module containing intrinsic operations, exposing
`Array.init` rather than a naked `array_init`. Names remain provisional. Name resolution
must support `Array` as the type constructor in `Array Person` and the module in
`Array.init`. Module qualification does not itself provide generic typing.

Nested-module implementation remains a separate scope decision.

---

## Design review appendix

The review checked the draft against the current compiler and
[MML's ownership principles](../../memory-model.md#design-principles).
The 16 topics below cover 20 findings. The examples describe proposed behavior
and can serve as test cases during implementation.

For the choices that affect how MML programs read or behave, see
[Decisions for the Author](#decisions-for-the-author).

### High priority

#### 1. An unnamed argument can borrow an element

Suppose `show` borrows a string and takes a second, eager `Unit` argument.

```mml
show (array_get xs 0) (array_set xs 0 replacement);
```

The first argument borrows a string. The second replaces it before `show` runs.
Reject this call, just as if the programmer had written `let x = xs.[0]` first.
An explicit clone in the first argument makes the call safe.

**No language decision is needed.** An application has no binding ID of its own,
and `OwnershipAnalyzer.analyzeArguments` can leave it unbound. Track the borrow
from the read through the call, separately from other reads of the same slot.
Check for writes in later arguments and in the callee itself, even if the
caller never uses the borrow again.

One implementation gives the read a temporary binding. Another tracks the read
directly and marks it invalid when a write occurs. A
[backward walk](../mem/backward-liveness.md#backward-walk) could start the
requirement at the call and discharge it at the read. Any approach must accept
a fresh read after the write and a borrow whose last use precedes the write.

#### 2. A global array can outlive its elements

Consider a module-level `xs: Array String`. Both of these let a borrow escape.

```mml
let saved = xs.[0];

fn first(): String = xs.[0];;
```

- The **module initializer** stores the string once. A write in `main` can free
  its bytes before anyone reads `saved`. Checking each function in isolation
  misses that dependency.
- The [static return rule](../../memory-model.md#mixed-return-branches) permits
  **function results** backed by globals. Once a path passes through `Element`,
  the global root alone cannot prove the result has static lifetime.

Reject both escapes, including through aliases and further field selections.
An owned clone or an independent scalar such as the string's length may escape.

#### 3. Copying a pointer can preserve a borrow

```mml
let p = xs.[0].data;
xs.[0] = replacement;
use_pointer p;
```

`String.data` is a `CharPtr` into the string's bytes. Copying the address leaves
it pointing at the same bytes. Replacing the string can free them. The integer
copied from `xs.[0].length` remains valid.

`StructCloneGenerator.scalarField` allows a non-owning native pointer to be
copied. That test cannot establish lifetime independence. Preserve the storage
dependency through aliases and enclosing values, or reject a use when the
compiler cannot prove it safe. The existing
[cleanup rules](../../memory-model.md#scope-end-cleanup) make this distinction.

#### 4. A write can change which function a slot holds

Two functions can have type `String -> Int` even though one borrows `s: String`
and the other consumes `~s: String`. Suppose `fs.[0]` starts with the borrowing
function and a conditional write can replace it with the consuming one.

```mml
let f = fs.[0];
let n = f s;
println s;
```

On one path `f` consumes `s`. Treating an unknown function as borrowing would
allow the last line to use a moved value. `TypeFn` records evaluation modes,
while `FnParam` carries the consuming flag. Following only the original
initializer in `CallableValues` would miss later writes.

Apply the [indirect call rules](../../memory-model.md#paps-in-struct-fields).
All possible targets must agree on argument consumption and result ownership.
Account for writes through aliases and helpers. Reject the call if agreement
cannot be established. Test both conflicting targets and compatible alternatives.

#### 5. A destructor can write the same slot again

**Decision A. Install the replacement before cleaning up the old value.**

A destructor is the cleanup function for a value. It receives only that value.
For example, string cleanup frees the string's bytes. The compiler generates
cleanup for ordinary structs. A native heap type can name a
[custom cleanup function](../../language-reference.md#custom-deallocation-functions)
with `free=`. It gets no reference to the containing array or the slot index.

The edge case requires an independent way to reach the array, such as a
module-level binding. Suppose a write replaces A with B. If A's cleanup writes
C to the same slot through that binding, it finds B there. The nested write
installs C and cleans up B. The outer write leaves C in place. Running cleanup
while A still occupied the slot could destroy A twice.

The ordinary [replacement rule](#element-access) handles this case. Both writes
obey the same borrow checks.

#### 6. String literals in owning slots

**B follows MML's existing literal promotion rule.**

`array_set xs 0 "a"` passes a string literal to `~value`. The compiler promotes
the literal to an owned string just as it does for any eager consuming parameter.
`xs.[0] = "a"` is the same call. In `["a", "b"]`, each literal follows the
same rule as an owning struct field.

The current compiler uses `Clone` for this promotion because literal bytes live
in constant storage. The array can safely free the owned copy. A borrowed
element still needs an explicit copy, as in `xs.[0] = ^(xs.[1])`.

Check literal aliases and mixed owned/literal branches against the corresponding
struct constructor and consuming call. Any change to the
[general promotion policy](../../../context/tasks/implicit-cloning.md) applies
across those uses.

#### 7. The compiler needs clone and destruction targets before code generation

Consider `struct Grid { cells: Array Int };`. The compiler prepares memory
functions and derives `Clone` for structs before it checks ordinary expressions.
Other array types first become concrete during inference or specialization.
A cache of LLVM helpers alone cannot serve these stages.

- Deriving **`Clone`** for `Grid` needs evidence for `Array Int`. So does
  `dup ([1])` when `dup` requires `'T: Clone`. Type checking needs the instance
  and specialization needs the member binding. Arrays of non-cloneable elements
  must still work without acquiring a `Clone` instance.
- `MemoryFunctions.free` looks up a **destructor** through a nominal
  declaration. An applied array needs a resolved target for struct cleanup and
  for code that discards an array after generic specialization. A missing target
  can leave the ownership analyzer with no cleanup call to insert.

One approach registers the semantic bindings as each concrete array type becomes
known. Key each array by its canonical element type, recursively for nested
arrays, so aliases and inference lead to the same bindings. Register them in the
[semantic pipeline](../../design/compiler-design.md#8-stages-and-semantic-pipeline)
before each consumer needs them. General parameterized protocol instances
remain outside this proposal.

#### 8. The program entry point still depends on `StringArray`

The compiler plans argument conversion and cleanup using `%struct.StringArray`
even when the user's `main` takes no arguments. Removing the old layout can
therefore break `main()`. The validator follows aliases, while the emitter
checks the written type name.

- Share one check for a borrowed `Array String` between `PreCodegenValidator`
  and `emitSynthesizedMain`. Skip argument conversion and its ABI planning for
  a nullary entry point.
- Replace `mml_args_to_array` and the matching cleanup together. Omit `argv[0]`,
  give the wrapper ownership of the converted strings and array, and release
  them once after the user function returns and output is flushed.
- Exercise no parameter, zero and multiple user arguments, and a type alias.
  Reject a consuming parameter or the wrong element type. Check the
  [native calling convention](../../design/compiler-design.md#native-aggregate-abi)
  on x86-64 and AArch64.

### Medium priority

#### 9. Unused generic intrinsics can hide unrelated errors

`GenericSyntax.exists` scans module bindings. Injecting generic array declarations
into every module can make it return true even in a program that uses no arrays
or generics. After a type error, `SemanticStage` can then skip ownership analysis
and lose a separate use-after-move diagnostic.

Distinguish unused injected templates from unresolved generic code that cannot
be lowered. Keep the regression in `PartialApplicationElaboratorTests` where an
invalid callee body reports both `TypeMismatch` and `UseAfterMove`.

#### 10. Writing a child leaves the parent usable

Start with `let row = rows.[0]` where `rows: Array (Array Int)`. Consider each
write separately.

| Write | Can the program then read `row.length`? | Reason |
|---|---|---|
| `row.[0] = 7` | Yes | The same row still owns its slots. |
| `rows.[0] = replacement` | No | The outer write invalidates the borrowed row. |

`OwnershipPath.overlaps` checks prefixes in both directions. For a write to an
array at path `p`, invalidate earlier borrows whose paths start with `p.Element`,
including fields below that step. Preserve the array itself and its ancestors.
The [index-independent rule](#mutation-effects-and-borrows) still applies.

#### 11. Brackets and assignment need parsing rules

**Decision C. Use the dot for indexed reads and writes.**

The [indexed access examples](#indexed-access) distinguish a projection from
an array literal passed as an argument. Check that inserting whitespace, a
newline or a line comment between `f` and `[x]` preserves the application.

In `xs.[i] = a + b; use xs;`, the replacement expression is `a + b` and
`use xs` runs afterward. The equivalent call is `array_set xs i (a + b)`.
Recognize the exact `=` token so `xs.[i] == y` remains a comparison.

Check the [expression rewriter](../../design/compiler-design.md#expression-parsing-strategy)
against explicit calls with grouped arguments. Preserve source locations and
evaluate the receiver, index and replacement once each in that order.

#### 12. `Array Unit` has a length even when its elements take no space

`[println "a", println "b"]` must print each line once in order and have length
two. `TargetLayout` gives `Unit` zero bytes and the emitter uses LLVM `void`.
The ordinary element addressing, load and store instructions cannot use `void`
as their element type.

The compiler can omit the payload or reserve dummy storage. Keep evaluation
effects and logical bounds in either case. Reading index 1 succeeds and returns
`()`. A checked read at index 2 fails.

#### 13. Element clones can have observable effects

**Decision D. Clone in ascending index order and apply ordinary borrow checks.**

An element's `Clone` implementation can run user code. If it logs each element's
name, cloning an array containing A then B must log A then B, once each.
Cloning an empty array makes no element calls.

Borrowing an array permits writes. Each element clone also borrows the element
it receives. A write to the source array through a global or alias invalidates
that borrow even if it targets a different slot. Check this effect just as for
any other call that borrows an element.

#### 14. Replacement needs a test that can run

The [replacement probe](../../../mml/samples/mem/array-element-replacement.mml)
uses an old borrow after a write. Its migrated version must fail at compile time.
That leaves the runtime cleanup path untested. The existing
[array memory test](../../../tests/mem/arrays-mem.mml) fills separate slots.

Add a valid one-slot case using two distinguishable owned values. With a
destructor that records each value, expect this sequence for an ordinary write.

1. Evaluate the replacement once.
2. Install the new value.
3. Destroy the old value once.
4. Read the new value through a fresh projection.
5. Destroy the new value once when the array dies.

To check that installation precedes cleanup, use a separate case where cleanup
can read the slot through a global binding. It must observe the new value.

Run checked and unchecked writes at `-O0` and `-O3` with address and leak
sanitizers. The trace checks cleanup order, which a leak check alone cannot prove.

### Low priority

#### 15. Preserve in-place fill during migration

[`ar_int_fill`](../../language-reference.md#array-operations) resets an existing
array. Allocating a new one would leave aliases pointing at the old contents.
An ordinary loop over `array_set` can preserve the behavior. Test an empty array
and repeated resets of the same storage, as in the
[field qualifier fixture](../../../tests/mem/field-qualifier-owners.mml).

#### 16. Two examples need small corrections

- Use MML's [typed hole](../../language-reference.md#typed-holes) in the
  `row_sum` example, as in `fn row_sum(xs: Array Int): Int = ???;;`.
  The parser can read `...` as an operator.
- Explain the invalidated borrow in the present tense, for example
  `// Rejected because array_set invalidates x before println.`

### Decisions for the Author

All six language decisions from this review are settled.

- **A** [Install the replacement](#element-access) before cleaning up the old value.
- **B** Apply [ordinary literal promotion](#6-string-literals-in-owning-slots) to owning slots.
- **C** Use [`xs.[i]`](#indexed-access) for indexed reads and writes.
- **D** [Clone elements](#13-element-clones-can-have-observable-effects) in ascending index order.
- **E** [Initialize elements](#array-initialization) once each in ascending index order.
- **F** Use `array_init` for sized construction. `array_new` is an optional [by-name helper](#by-name-helper).

The next [open question](#appendix-open-questions) is how the compiler tracks
borrows and writes across calls. [Finding 1](#1-an-unnamed-argument-can-borrow-an-element)
leaves the direction of analysis open.
