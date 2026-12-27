# Intrinsic arrays

## Metadata

- **Owner:** The Author
- **Status:** design
- **Kind:** feature
- **Priority:** HIGH
- **Created:** 2026-11-07
- **Target Branch:** `dev/intrinsic-arrays`

## Execution Checklist

1. [ ] **design** — Specify how the compiler [tracks borrows and writes across calls](../../docs/brainstorming/language/intrinsic-arrays.md#appendix-open-questions).
2. [ ] **planned** — Approve a bounded implementation and migration plan.
3. [ ] **planned** — Implement intrinsic arrays and migrate existing array uses.
4. [ ] **planned** — Verify compiler behavior and ownership, review, and obtain signoff.
5. [ ] **design** — [Optimize storage placement](#storage-placement-optimization) after the heap-backed implementation.

## Problem

Separate monomorphic array types and operation families duplicate array behavior.
The language needs one intrinsic array type with an element type parameter, literals
and indexed access. Its operations can use the existing generic function system.

## Outcome

`Array T` provides element-aware construction, access, replacement, length, destruction,
and conditional cloning, with explicit ownership and borrow-validity rules.

## Scope

Follow the [intrinsic-array draft](../../docs/brainstorming/language/intrinsic-arrays.md).
Cover array types, literals, indexing, checked and unchecked operations,
element ownership, and migration from the existing array families.
User-defined generic types, general borrowed returns and static bounds proofs are separate work.
The initial implementation uses heap-backed storage. String unification is out of scope.
Storage placement optimization is a later subtask.

## Plan (Approval Gate)

Use [generic signatures](../../docs/brainstorming/language/intrinsic-arrays.md#intrinsic-signatures)
with [compiler-provided bodies](../../docs/brainstorming/language/intrinsic-arrays.md#intrinsic-implementations).
The forms `xs.[i]`, `xs.[i] = value` and `xs.length` use the same declarations as
explicit calls. [Indexing requires the dot](../../docs/brainstorming/language/intrinsic-arrays.md#indexed-access).
Both `f[x]` and `f [x]` pass an array literal to `f`. Literals use `Sequence`,
with optional internal lambda lowering. [Empty literals](../../docs/brainstorming/language/intrinsic-arrays.md#empty-literal)
call `array_empty ()` with the expected element type.

String literals follow [ordinary ownership promotion](../../docs/brainstorming/language/intrinsic-arrays.md#6-string-literals-in-owning-slots)
in array literals and calls with eager consuming parameters.

[`array_init`](../../docs/brainstorming/language/intrinsic-arrays.md#array-initialization)
is the only intrinsic for sized construction. It calls the reusable initializer
exactly once per index in ascending order and takes ownership of each non-scalar
result. Length zero returns an empty array without invoking the initializer.
A negative length or allocation-size overflow triggers a panic before allocation
or invocation.
The optional [by-name helper](../../docs/brainstorming/language/intrinsic-arrays.md#by-name-helper)
`array_new` delegates to `array_init` and evaluates its second argument once per slot.

Treat [element reads as projections](../../docs/brainstorming/language/intrinsic-arrays.md#element-borrows-are-projections).
Copy scalars and borrow all other elements, including scalar-only structs. Ordinary
functions cannot return a borrowed element. Checked and unchecked writes invalidate
all existing non-scalar element borrows from the affected array, regardless of index.
Reads leave borrows valid. A fresh read after a write is valid.

Specify how to track borrows and writes across calls before preparing small
implementation stages with review between stages.

Approval: pending for implementation.

### Storage placement optimization

- **Status:** design; follows the initial heap-backed implementation.
- Determine when array backing storage can safely use the stack using size, lifetime,
  and escape information. Bound stack use and retain heap allocation when proof is absent.
- Preserve element ownership, destruction, and borrow semantics across storage choices.
- Verify local and escaping arrays, target-derived size and alignment, and element cleanup.
- Prepare a bounded implementation plan before starting this optimization.

## Verification

Define executable checks with the implementation plan. Cover type and syntax diagnostics,
bounds, initialization, replacement, cleanup and migration. Compare explicit and sugared
calls, inferred and explicit type arguments, partial applications and indirect calls.
Reject returning a borrowed string element directly or through an alias. Accept an
explicit clone or a copied scalar. Check that a write invalidates older borrows
through aliases and calls while allowing fresh reads.

## Risks / Notes

Replacement cleanup and element borrows must be designed together. Coordinate with
[struct field mutation](struct-field-mutation.md) and the candidate
[backward-liveness analysis](../../docs/brainstorming/mem/backward-liveness.md).

The [draft projection path](../../docs/brainstorming/language/intrinsic-arrays.md#draft-ownership-path)
extends field paths with an index-independent `Element` step. A path identifies
storage, but distinct reads of that storage can have different lifetimes.
The analyzer currently uses destruction requirements to decide which values need
ownership checks. That criterion misses scalar-only aggregates that must still borrow.

### Native array ownership failures

Both `FloatArray` and the
[proposed layout for `Array T`](../../docs/brainstorming/language/intrinsic-arrays.md#code-generation)
pair a length with a data pointer. The
[DoubleArray investigation](double-and-n-body.md#native-array-ownership) found two
ways that exposing those fields breaks ownership in `FloatArray`.

- **Duplicate owners.** Constructing `FloatArray values.length values.data` gives two
  arrays ownership of one buffer. The generated LLVM IR releases it twice. Check that
  constructing an `Array T` cannot create a second owner of the same buffer and that
  an explicit clone has independent storage.
- **Escaping data pointers.** A function returning `FloatPtr` can bind a local
  `values` to `ar_float_new 1` and return `values.data`. The generated LLVM IR frees
  the buffer before returning the pointer. Check that no operation on `Array T` lets
  a pointer to its backing storage outlive the allocation.

Two designs address these failures.

- [Pointer ownership](pointer-ownership.md) makes `Ptr 'T` unique and tracks moves
  and borrows of the backing pointer.
- [Field access qualifiers](field-access-qualifiers.md) depend on [Modules](modules.md).
  Struct members can be public, private or protected. Protected members make the
  type opaque outside its parent scope. Callers can use the type, but only code
  within the parent scope can access those members.

## Signoff

- Workstream signoff: pending.
- Tracked item completion: pending.
- Commit authorization: not granted.

## Task Working Memory

The [language decisions](../../docs/brainstorming/language/intrinsic-arrays.md#decisions-for-the-author)
and initializer contract are settled. The operation names, source annotation and
Scala representation are provisional. Next, work out how to preserve projection
sources and write effects through aliases, captures and transitive calls,
including uses within a call and after it returns.
