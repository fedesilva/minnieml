# Let LLVM fold array bounds checks against known lengths

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Kind:** improvement
- **Priority:** LOW
- **Created:** 2026-11-25
- **Target Branch:** `dev/intrinsic-arrays`
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Reproduce the surviving checks on the Author's toolchain and record the LLVM version.
2. [x] **complete** — Check that every construction path guarantees storage for positive lengths.
3. [x] **complete** — Remove the null test from the bounds check.
4. [x] **complete** — Verify the optimized IR, the safe benchmarks, and the bounds-failure behavior.

## Tags

- codegen
- runtime
- performance

## Problem

The checked accessors of the native array types tested `!data || idx < 0 || idx >= length`.
Checking the data pointer kept LLVM from removing bounds checks that a known array length already
proves. In [mat-mul-safe.mml](../../benchmark/mat-mul-safe.mml) every length is the constant
250000, but it reached the loops through a frozen aggregate:

```llvm
%.fr = freeze %struct.IntArray { i32 250000, ptr poison }
```

The checks stayed, and checked matrix multiplication took about twice as long as the unchecked
version.

## Outcome

`Array T` replaces the native array types. Its bounds check, `__mml_array_check` in
[mml_runtime.c](../../modules/mmlc-lib/src/main/resources/mml_runtime.c), receives only the length
and the index and makes one unsigned comparison. LLVM removes it when the length and the loop
bound are known. Commit `208be8f9` implements it.

The null test is not needed. `__mml_array_allocate` returns no storage only for length zero or for
elements without a size, such as `Unit`, and stops the program when an allocation fails. Programs
cannot build an array from a data pointer.

## Verification

- **Before:** the [December 23 IR](../../benchmark/results/2026-12-23/ir/MatMulSafe_opt.ll) keeps two
  bounds tests in each multiply-add iteration, with Clang 23.1.1 on Apple M5.
- **After:** the [December 28 report](../../benchmark/results/report-2026-12-28-aarch.md) finds no
  bounds branches in the checked matrix loops.

  | Program | December 23 | December 28 |
  |---|---|---|
  | `matmul-safe-mml` | 44.95 ms | 23.84 ms |
  | `matmul-nested-mml`, unchecked | 23.72 ms | 23.88 ms |
  | `quicksort-safe-mml` | 48.18 ms | 42.28 ms |

  These times include the effect of the other changes made between the two dates.
- **Structure:** on 2026-12-29, optimized `mat-mul-safe.mml` and `mat-mul-nested.mml` each have 55
  branches and 66 labeled blocks. Neither has a bounds-failure path.
- **Failures:**
  [ArrayBoundsExecutionTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/ArrayBoundsExecutionTests.scala)
  covers negative and excessive indexes and empty arrays, for reads and writes.

## Risks / Notes

Quicksort keeps its bounds-failure paths, because LLVM cannot prove its calculated indexes.
[Static array bounds](static-array-bounds.md) covers checks at compile time.

## Signoff

- Workstream signoff: granted, with the intrinsic arrays work
- Tracked item completion: granted
- Commit authorization: granted

## Task Working Memory

No work remains.
