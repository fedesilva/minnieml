# Track ownership of `Ptr 'T`

## Metadata

- **Owner:** The Author
- **Status:** design
- **Kind:** CORRECTNESS
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **design** — Specify how `Ptr 'T` acquires, borrows, transfers and releases storage.
2. [ ] **planned** — Agree on a migration plan for the native pointer types.
3. [ ] **planned** — Implement ownership checks and cleanup for the approved cases.
4. [ ] **planned** — Verify transfers, borrow lifetimes and destruction.

## Tags

- ownership
- native-types

## Problem

The [FloatArray examples](double-and-n-body.md#native-array-ownership) show two ways
to misuse `a.data`. Passing it to a second array constructor causes two releases of
the same allocation. Returning it from a function that owns `a` leaves the caller
with a pointer to freed storage.

## Outcome

Follow the [owned pointer proposal](../../docs/brainstorming/mem/mem-evolution.md#owned-pointers).
The compiler tracks `Ptr 'T` as a unique resource. Moving an owned pointer transfers
responsibility for releasing its allocation. The final owner releases it once through
`Unique.drop`. Reading `a.data` borrows the pointer for at most the lifetime of `a`.

## Scope

Cover pointer fields, aliases, consuming parameters, constructors and returns.
Distinguish owned storage from borrowed native pointers at the FFI boundary.
[Field access qualifiers](field-access-qualifiers.md) govern who can read a field.
Ownership checks apply wherever that read is legal.

## Plan (Approval Gate)

For each [native pointer type](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/Types.scala),
identify who owns the allocation and how to release it. Specify how `Ptr 'T` replaces
element-specific pointers such as `FloatPtr` and `DoublePtr` before planning migration.

Implementation approval is pending.

## Verification

- Reject `FloatArray a.length a.data` because a borrow cannot supply an owned pointer.
  Check direct calls and constructors passed as values.
- Reject returning a local array's data pointer, including through an alias.
- Accept a borrow within the owner's lifetime. After a move, reject use by the
  former owner and verify that the final owner releases the allocation exactly once.

## Risks / Notes

An array destructor and its pointer field must agree on which one releases the buffer.
Use the [intrinsic array ownership cases](intrinsic-arrays.md#native-array-ownership-failures)
to check that agreement during migration.

## Signoff

- Workstream signoff: pending.
- Tracked item completion: pending.
- Commit authorization: not granted.

## Task Working Memory

Start with the `FloatArray.data` projection and the consuming constructor parameter.
Specify where the borrow ends and how the compiler identifies the owner on each path.
