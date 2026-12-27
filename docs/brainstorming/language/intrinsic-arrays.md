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

This proposal follows the [memory-evolution decisions](../mem/mem-evolution.md#decisions):
only scalars may be implicitly duplicated. Aggregates, including scalar-only structs
and arrays, retain ownership even when their drop operation is a no-op. Reads borrow
non-scalar elements; duplicating them requires an explicit `Clone` operation.
These are proposed array semantics, not a description of current compiler support.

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

`[]` has no elements to take a type from, so its element type must come from context —
an ascription, or the expected type at its use site:

```mml
let xs: Array Int = [];
```

An `[]` with no such context is a compile error. MML has no `Nothing` type; there is no
`Array Nothing` fallback.

### Indexed access

```mml
let xs = [1, 2];
let z = xs[1];
```

`xs[i]` calls `array_get xs i` with bounds checking.

### Indexed mutation

```mml
let xs = [0, 2];
xs[0] = 1;
```

`xs[i] = value` calls `array_set xs i value` with bounds checking. Both spellings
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

The proposed scalar shorthand `array_new n init` fills `n` slots with copies of
`init`. Its declaration must restrict the seed to scalars. An unconstrained
`'T` would also admit a single owned string as the seed for several slots.

```mml
let xs = array_new 100 0;     // Array Int, 100 zeros
let ys = array_new 100 0.0;   // Array Float
```

- Every slot must contain a valid initialized value.
- Scalars can be repeated across slots.
- Non-scalar elements require a separate owned value per slot, including scalar-only
  aggregates.
- Sized non-scalar construction uses [an initializer](#array-initialization) that
  supplies an owned value for each element.
- Construction does not clone elements or require `Clone`. Repeating one non-scalar
  seed value is not a construction operation.

Array literals evaluate elements once, in source order, and transfer non-scalar elements
into their slots. The existing ownership rules for aggregate construction apply.
The literal is represented directly by a `Sequence` AST node. It needs no initializer lambda.

#### Array initialization

Given `make_person: Int -> Person`, these calls use the same specialization of
`array_init`.

```mml
let people = array_init 10 make_person;
let people_explicit = array_init Person 10 make_person;
```

The initializer receives the index and supplies one value per slot. The array
takes ownership of each non-scalar result. The initializer and its captures stay
with the caller. A borrowing closure can read configuration to construct a fresh
owned result on each invocation. A reusable move closure works too. A closure
that transfers an owned capture on invocation is call-once and cannot satisfy
this contract.

The callback type `Int -> 'T` alone proves neither reusability nor result ownership.
Check both properties through generic wrappers as well as direct calls. Invocation
order, zero and negative lengths, and allocation-size overflow remain open.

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
- `array_set arr i v` takes ownership of `v` and replaces the slot's value.
- Replacement destroys the previous occupant when its type requires destruction.
- Evaluate the replacement value before destroying the previous occupant.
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

- Lower `xs[i]`, `xs[i] = v` and array `xs.length` to ordinary applications of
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
- Recognize indexed reads and assignments. Keep ordinary struct field selection
  available for `xs.length` until the receiver type is known.
- Do not add sequence patterns or alternative-container desugaring in this step.

### Type checking

- An array type resolves through `Array` as a built-in constructor with exactly one
  argument.
- For a non-empty literal: infer each element's type, check they all agree, and give
  the literal the type `Array <element>`.
- For `[]`: take the element type from the ascription or the expected type; with
  neither, report a dedicated error.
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
- Literals allocate storage and initialize each slot. Scalar constants may use a block
  copy. A block copy must not introduce implicit duplication of non-scalar elements.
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
- Cloning produces independently owned storage and elements.
- Cloning copies scalar elements and explicitly invokes the clone contract for each
  non-scalar element, including scalar-only aggregates.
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

Apply the same rule to `let name = xs[i]` when `xs` contains strings. A completed
`array_get` or `array_unsafe_get` call projects from its first argument. A local
borrow can be read or passed to a borrowing parameter while valid. It cannot
supply a consuming argument, initialize an owning field or escape by return.

```mml
fn first(xs: Array String): String =
  xs[0];
;

fn first_copy(xs: Array String): String =
  ^(xs[0]);
;
```

Reject `first` for the same reason as returning `p.name` from a borrowed `Person`
parameter. The caller still owns the array and its strings. `first_copy` returns
an independent string. Binding `xs[0]` to a local before returning it does not
change either rule. A scalar read such as `xs[0]` from `Array Int` is a copy and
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
| `xs[i]` | `xs` | `Element` |
| `xs[i].name` | `xs` | `Element`, `Field(name)` |
| `grid.rows[i].cells[j]` | `grid` | `Field(rows)`, `Element`, `Field(cells)`, `Element` |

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
let x = xs[0];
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

1. **Sized construction.** In what order does [the initializer](#array-initialization)
   receive indices? Specify zero and negative lengths and allocation-size overflow.
   How should the scalar fill declaration restrict its seed? Is a one-argument
   zero-initialization shorthand useful?

2. **Call-effect analysis.** How should the compiler preserve the source of a
   projection and the target of a write through aliases, partial applications,
   higher-order calls, recursion, native calls and captures? Account for borrows
   used inside a call as well as those used afterward. Trace both `array_get xs`
   and `array_set xs i` as function values. The latter must preserve the consuming
   parameter and invalidate borrows on invocation.

3. **Implementation order.** How should the work be split into small executable stages?
   Each stage needs its required ownership handling and cleanup. Aggregate replacement
   must arrive together with borrow invalidation. Refine the implementation outline above
   into stages with explicit dependencies and review points.

4. **Planning gate.** Which details can the execution plan propose? Candidates
   include operation names, [module qualification](#array-module), the concrete
   projection representation and whether to defer constant-literal block copies.

5. **Verification and signoff.** What are the acceptance checks for each stage? Separate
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
