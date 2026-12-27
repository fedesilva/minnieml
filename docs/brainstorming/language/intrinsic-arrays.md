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
Reject this call, just as if the programmer had written `let x = xs[0]` first.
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
let saved = xs[0];

fn first(): String = xs[0];;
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
let p = xs[0].data;
xs[0] = replacement;
use_pointer p;
```

`String.data` is a `CharPtr` into the string's bytes. Copying the address leaves
it pointing at the same bytes. Replacing the string can free them. The integer
copied from `xs[0].length` remains valid.

`StructCloneGenerator.scalarField` allows a non-owning native pointer to be
copied. That test cannot establish lifetime independence. Preserve the storage
dependency through aliases and enclosing values, or reject a use when the
compiler cannot prove it safe. The existing
[cleanup rules](../../memory-model.md#scope-end-cleanup) make this distinction.

#### 4. A write can change which function a slot holds

Two functions can have type `String -> Int` even though one borrows `s: String`
and the other consumes `~s: String`. Suppose `fs[0]` starts with the borrowing
function and a conditional write can replace it with the consuming one.

```mml
let f = fs[0];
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

Suppose a slot holds A and a write replaces it with B. A's
[custom destructor](../../language-reference.md#custom-deallocation-functions)
can reach the array through a global and write C into the same slot. If the
destructor runs while the slot still holds A, the inner write can destroy A twice.

Two possible rules have different observable consequences.

- If MML **allows the nested write**, evaluate B, take A out of the slot,
  install B, then destroy A. The inner write replaces B with C and destroys
  B. The outer write leaves C in place. Each write invalidates the affected
  borrows.
- If MML **forbids the nested write**, the compiler needs to detect overlapping
  writes during destruction, including through calls and native destructors.

Evaluating B before destroying A is necessary under either rule. It still leaves
open what a destructor can observe and change.

#### 6. String literals in owning slots

The [literal examples](#literal-syntax) include `["a", "b"]`.
`compileLiteralString` points into constant storage. The string destructor frees
owned bytes. Storing that descriptor directly would let the array free a constant.
The compiler currently [inserts clones](../../memory-model.md#clone-operations)
at some ownership boundaries, which conflicts with the draft's explicit
duplication rule.

The simplest rule consistent with [memory evolution](../mem/mem-evolution.md#decisions)
is to require `[^"a", ^"b"]`. Accepting bare literals needs a rule for producing
fresh owned storage at the literal site and explaining the cost. Cover literals,
aliases and conditionals that mix static and owned values in array literals,
assignments and initializer results.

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

Start with `let row = rows[0]` where `rows: Array (Array Int)`. Consider each
write separately.

| Write | Can the program then read `row.length`? | Reason |
|---|---|---|
| `row[0] = 7` | Yes | The same row still owns its slots. |
| `rows[0] = replacement` | No | The outer write invalidates the borrowed row. |

`OwnershipPath.overlaps` checks prefixes in both directions. For a write to an
array at path `p`, invalidate earlier borrows whose paths start with `p.Element`,
including fields below that step. Preserve the array itself and its ancestors.
The [index-independent rule](#mutation-effects-and-borrows) still applies.

#### 11. Brackets and assignment need parsing rules

- MML calls functions by juxtaposition. Should `f [x]` **pass an array literal**
  while `f[x]` **indexes** `f`? If adjacency matters,
  specify how comments and newlines separate the terms. Another option treats
  both as indexing and requires `f ([x])` to pass a literal.
- In `xs[i] = a + b; use xs;`, the **replacement expression** is
  `a + b` and `use xs` runs afterward. Expanding to `array_set xs i a + b`
  groups the call too early. Parsing the whole statement sequence as the
  replacement goes too far. Recognize the exact `=` token so `xs[i] == y`
  remains a comparison.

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

An element's `Clone` implementation can run user code. Suppose the source holds
A and B. While cloning A, the implementation replaces B with C through a global
after its last read of A. If this write is allowed, copying from left to right
yields copies of A and C. Copying from right to left yields copies of A and B.

Specify traversal order and whether an element clone may write to its source
array. Check indirect effects and the lifetime of the element being cloned.
Even if source writes are forbidden, logging each element's name reveals the
order.

#### 14. Replacement needs a test that can run

The [replacement probe](../../../mml/samples/mem/array-element-replacement.mml)
uses an old borrow after a write. Its migrated version must fail at compile time.
That leaves the runtime cleanup path untested. The existing
[array memory test](../../../tests/mem/arrays-mem.mml) fills separate slots.

Add a valid one-slot case using two distinguishable owned values. With a
destructor that records each value, expect this sequence for an ordinary write.

1. Evaluate the replacement once.
2. Destroy the old value once.
3. Read the new value through a fresh projection.
4. Destroy the new value once when the array dies.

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

The design still needs a way to track borrows and writes across calls.
[Finding 1](#1-an-unnamed-argument-can-borrow-an-element) leaves the direction
of analysis open. No choice of algorithm is needed here.

**From the review**

- **A** May a [destructor](#5-a-destructor-can-write-the-same-slot-again)
  write the same slot again? If so, should it see the new value?
- **B** Should [string literals](#6-string-literals-in-owning-slots) require
  `[^"a", ^"b"]`, or should `["a", "b"]` create owned strings directly?
- **C** Should the space in [`f [x]`](#11-brackets-and-assignment-need-parsing-rules)
  make it a call, or should passing a literal require `f ([x])`?
- **D** Should [cloning](#13-element-clones-can-have-observable-effects) visit
  elements from left to right? May an element clone mutate the source array?

**Already open in the draft**

- **E** Should [initialization](#array-initialization) visit indices in ascending
  order and skip the callback for zero length? Should a negative length give
  an empty array or an error? How should allocation-size overflow be reported?
- **F** Should the first release include [scalar fill](#construction) with
  `array_new n seed`, add a zero-filled form, or start with `array_init` alone?
