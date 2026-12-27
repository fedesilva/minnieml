# Check array bounds at compile time

## Metadata

- **Owner:** The Author
- **Status:** design
- **Kind:** feature
- **Priority:** MID
- **Created:** 2026-12-27
- **Target Branch:** unassigned

## Execution Checklist

1. [ ] **design** — Settle which accesses require a compile-time diagnostic.
2. [ ] **planned** — Diagnose invalid constant indexes on reads and writes.
3. [ ] **planned** — Omit redundant runtime checks for proven valid accesses.
4. [ ] **planned** — Extend the analysis to guarded accesses and loops.

## Tags

- arrays, diagnostics, optimization

## Problem

An array's length is fixed at construction, but the compiler may only know it
for some values. In the following program fragment, the literal has one slot
and the second read can never succeed.

```mml
let names = ["Fe" ++ "de"];
let x = names.[0];
let xx = names.[1];
```

The compiler can diagnose the second index without evaluating the string
concatenation. An array built with `array_init n make` may instead have a length
that depends on runtime input.

## Outcome

Report a provably invalid access at the written index, including the index and
length when known. Omit a checked access's runtime guard only when every path
reaching it establishes `0 <= i` and `i < length xs`. Keep the guard when the
proof is inconclusive. Unchecked access retains its existing runtime behavior.

## Scope

Cover reads, replacements and their explicit intrinsic calls. Track lengths as
facts about values. Keep `Array T`, storage placement and borrow invalidation
unchanged. The [intrinsic arrays task](intrinsic-arrays.md) defines the array
operations. The [LLVM investigation](array-bounds-check-freeze.md) concerns
optimization of the native runtime guard.

## Plan (Approval Gate)

1. Start with literal counts, empty arrays, constant sizes and immutable local
   bindings. Decide whether to reject provably invalid unchecked accesses
   (`xs.![i]`) as well as checked ones. The proposed rule rejects both.
2. Separate source diagnostics from optimization so the same source receives
   the same diagnostics at every optimization level. Preserve operand evaluation
   order, side effects and element cleanup when removing a guard.
3. Propagate ranges through comparisons, branches and loop iterations. Keep
   only facts valid on every incoming path. Bound analysis cost and fall back
   to unknown when arithmetic overflow or a changing value defeats the proof.

Approval: pending

## Verification

- Check negative indexes, zero, the last valid index, the exact length and
  empty arrays. Compare diagnostics and source spans across access forms.
- Verify that the example reports index 1 and length 1. Add a second element
  as a positive control. Exercise reads and writes independently.
- Inspect generated LLVM IR for a proven valid access and an unknown index.
  Run the latter with valid and invalid inputs to verify the runtime guard.
- Compare a loop bounded by `i < length xs` with one allowing equality.
  Include a missing lower bound, branches with different lengths and
  side-effecting operands. Verify each operand runs exactly once.

## Risks / Notes

Replacing a slot preserves the outer array's length. Replacing a nested array
can change the length seen through that slot or an alias. Discard stale facts
before using them to remove a check.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Settle the diagnostic policy for unchecked access and unreachable branches.
Define the constant expressions supported in the first stage before implementation.
