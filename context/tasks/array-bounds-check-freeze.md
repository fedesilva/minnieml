# Let LLVM fold array bounds checks against known lengths

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** improvement
- **Priority:** LOW
- **Created:** 2026-11-25
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **planned** — Reproduce the surviving checks on the Author's toolchain and record the LLVM version.
2. [ ] **planned** — Check that every construction path guarantees storage for positive lengths.
3. [ ] **planned** — Remove the null test in `check_array_index` once proven redundant.
4. [ ] **planned** — Verify the optimized IR, the safe benchmarks, and the bounds-failure behavior.

## Tags

- codegen
- runtime
- performance

## Problem

The checked getters and setters for `IntArray`, `StringArray`, `FloatArray` and `DoubleArray`
call `check_array_index` in
[mml_runtime.c](../../modules/mmlc-lib/src/main/resources/mml_runtime.c). It tests
`!data || idx < 0 || idx >= length`.

The LLVM 18 experiment below found that checking the data pointer prevented LLVM from
removing bounds checks that a known array length already proves. In optimized `main` for
[mat-mul-safe.mml](../../benchmark/mat-mul-safe.mml), the length of every array is the constant
250000. Instead of folding, the length reaches the loops through a frozen aggregate:

```llvm
%.fr = freeze %struct.IntArray { i32 250000, ptr poison }
```

Every check then compares against an opaque extracted length, so none of them fold. The
inner loops are split into a check-free portion, a checked scalar tail, and per-row
trip-count arithmetic (`smax`, `udiv`, `umin`).

Benchmark evidence on Apple M5, `-O3 --cpu native`, 2026-11-15:

| Binary                | Time    | Instructions retired |
|-----------------------|---------|----------------------|
| `matmul-safe-mml`     | 45.4 ms | 1.40 B               |
| `matmul-nested-mml`   | 23.7 ms | 583 M                |
| `matmul-safe-c`       | 24.4 ms | 594 M                |
| `quicksort-safe-mml`  | 49.2 ms | —                    |
| `quicksort-safe-c`    | 44.2 ms | —                    |

`matmul-opt-safe-mml` runs within 3% of `matmul-opt-c`, so the loss shows up in the naive
loop shape.

`matmul-safe.c` avoids the problem because its `main` checks `!A.data` right after
`malloc` and returns early, which makes `!arr.data` known false inside the loops.
`ar_int_new` calls `mml_sys_oom_abort` on allocation failure. The optimizer does not learn
that a successful positive-size allocation returns non-null storage. The pointer field
appears as `ptr poison` in the frozen aggregate.

The four runtime allocation functions produce `NULL` data only with length 0. The index
comparisons reject every index of an empty array. However, the `IntArray` field constructor
accepts `IntArray 1 empty.data` when `empty` comes from `ar_int_new 0`.
[ArrayBoundsExecutionTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/ArrayBoundsExecutionTests.scala)
confirms that the null check rejects index zero in this case. Keep the guard until all
supported construction paths guarantee storage for positive lengths.

The index arithmetic already carries `nsw`, so missing no-wrap flags are not the cause.

## Outcome

The checked accessors test only `idx < 0 || idx >= length`. When array lengths are
compile-time constants, LLVM removes the checks, and optimized `mat-mul-safe.mml` has the
same loop structure as [mat-mul-nested.mml](../../benchmark/mat-mul-nested.mml).

## Scope

- In scope: the shared check used by the eight checked accessors, evidence that the change is safe,
  IR and benchmark verification.
- Out of scope: general bounds-check elimination for arrays whose lengths are not
  constants; changes to the mmlc optimization pipeline; the `[2 x i64]` ABI conversion that
  loses the non-null fact for the data pointer.

## Plan (Approval Gate)

- [ ] Run the safe benchmarks and inspect optimized IR on the Author's toolchain. Count
  `exit` paths left in optimized `main` for `mat-mul-safe.mml`.
- [ ] Audit array construction for any path that yields `NULL` data with a positive length,
  including FFI-declared constructors and generated struct constructors.
- [ ] Once that audit rules out missing storage, remove `!data ||` from `check_array_index`.
  Keep the guards for zero-length arrays in the free and clone helpers.
- [ ] Re-run the IR inspection and the matmul and quicksort benchmarks; run the full test
  suite and the sanitizer tests; confirm that out-of-bounds access on an empty array still
  reports the error and exits.

Approval: pending

## Implementation Checklist

- [ ] Edit `check_array_index` in `mml_runtime.c` and verify all four families with
  [ArrayBoundsExecutionTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/ArrayBoundsExecutionTests.scala).

## Verification

Evidence from LLVM 18.1.3 (`opt -O3`, `target-cpu`=`apple-m1`, AArch64 Linux triple). The
emitted IR for `mat-mul-safe.mml` and `mat-mul-nested.mml` was linked with the runtime array
functions compiled for AArch64:

- `mat-mul-safe.mml`: 6 `exit` paths remain in optimized `main`, with the frozen
  `IntArray` aggregate shown above.
- `mat-mul-safe.mml` with `!arr.data ||` removed from `ar_int_get` and `ar_int_set`: no
  `freeze`, zero `exit` paths, and optimized `main` matches `mat-mul-nested.mml` apart from
  block and value names.
- Before optimization, the emitted IR for the two programs differs only in calling the
  checked or unchecked accessors.

The [n-body experiment](double-and-n-body.md#risks--notes) also showed a frozen
length in a checked build with literal dimensions. With [early internalization](double-and-n-body.md#executable-internalization-before-optimization)
and named dimensions, LLVM 23.1.1 eliminated the step-loop bounds checks on Apple M5.
Reproduction and timing for matrix multiplication on that toolchain are pending.

## Risks / Notes

- With LLVM 18, the checked `mat-mul-safe.mml` loop still runs most iterations in its
  check-free portion. That build does not reproduce the 2× slowdown, which depends on
  the LLVM version and target used by mmlc. Verification must use the Author's toolchain.
- The pass that inserts the `freeze` has not been identified. The `!arr.data` test is
  confirmed as the trigger; the experiment does not explain the mechanism.
- Benchmark sizes are compile-time constants. With runtime sizes, the checks stay in both C
  and MML; this task does not change that.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

The shared check retains the null test. Reproduce the LLVM 18 result with the current
runtime and toolchain. Build `mat-mul-safe.mml` and count `exit` paths in optimized `main`
before considering a change. Keep the null check while the
[native field constructor](double-and-n-body.md#native-array-ownership) can pair a
positive length with missing storage. Audit all construction paths before removing it.
