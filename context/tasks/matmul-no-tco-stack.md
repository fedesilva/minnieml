# Remove the no-TCO benchmark variants

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** CRASH
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **planned** — Remove the 12 no-TCO builds and their local timing commands.
2. [ ] **planned** — Remove the reduced sieve workload from the collection runner and update the guide.
3. [ ] **planned** — Verify the O0–O3 comparisons and the MML collection at the default stack limit.

## Tags

- benchmark
- matmul
- sieve

## Problem

The [MML benchmark collection](../../benchmark/Readme.md#mml-collection) includes
`matmul-mml-O0-no-tco` and `matmul-opt-mml-O0-no-tco`. Both initialize 500 × 500
matrices by making one recursive call per element. With self-tail-call optimization
disabled at O0, the calls can exhaust the stack before multiplication starts.
The no-TCO sieve runs use a limit of 100,000 to avoid a similar failure. The
regular runs use 10,000,000, so their timings measure different workloads.

## Outcome

Compare O0 through O3 with self-tail-call optimization enabled for sieve and both
matrix multiplication programs. Use the same input at every optimization level.

## Scope

Update the [Makefile](../../benchmark/Makefile), [collection runner](../../scripts/ci/benchmark.py)
and [benchmark guide](../../benchmark/Readme.md#mml-collection). Preserve the benchmark
sources, the 500 × 500 matrices, the normal sieve limit and historical results.

## Plan (Approval Gate)

Remove the no-TCO entries from the three self-comparisons, their build rules,
Hyperfine commands, result exports and `-time` targets. Use 10,000,000 for all
sieve runs in the MML collection.

The benchmark selection is settled. Implementation approval is pending.

## Verification

The [macOS arm64 measurements](double-and-n-body.md#risks--notes) show both
executables exiting with SIGSEGV at an 8,176 KiB stack limit. At 65,520 KiB both
printed `Trace Checksum: -286176`. The ordinary initializer used 64 bytes per call
on that host.

The `make -C benchmark -nB bench-mml` dry run selects 39 binaries, including four
no-TCO variants each for sieve, matmul and matmul-opt. After removal, expect 27
binaries with this set of programs. Verify that all three self-comparisons still
cover O0–O3. Check the matrix checksums, sieve inputs and collection exit statuses.

## Risks / Notes

Old binaries can survive a Makefile change. Check the commands selected by Make
and the runner's recorded inputs when verifying the collection.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Start with the sieve, matmul and matmul-opt binary lists in the Makefile.
Check the corresponding local timing commands and the shared collection runner.
