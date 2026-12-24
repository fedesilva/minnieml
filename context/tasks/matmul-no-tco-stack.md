# Remove the no-TCO benchmark variants

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Kind:** CRASH
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** dev/matmul-no-tco-stack
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Remove the 12 no-TCO builds and their timing commands.
2. [x] **complete** — Use one sieve workload in the runner and update the guide.
3. [x] **complete** — [Verify the collection and O0–O3 comparisons](#verification).

## Tags

- benchmark
- matmul
- sieve

## Problem

The matrix programs initialize 500 × 500 matrices by making one recursive call per
element. With self-tail-call optimization disabled at O0, the calls can exhaust
the stack before multiplication starts. Reducing the sieve limit from 10,000,000
to 100,000 for builds without that optimization also makes their timings
incomparable with the standard workload.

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

Implementation approved for the benchmark tooling and guide.

## Verification

The [macOS arm64 baseline](double-and-n-body.md#risks--notes) shows
`matmul-mml-O0-no-tco` and `matmul-opt-mml-O0-no-tco` exiting with SIGSEGV at
an 8,176 KiB stack limit. At 65,520 KiB both printed `Trace Checksum: -286176`.
The ordinary initializer used 64 bytes per call on that host.

**macOS arm64, 8,176 KiB stack, 2026-12-24**

- `./tests/smoke/run.sh all` passed all eight checks.
- Make dry runs for `mml`, `bench-mml`, `bench`, `bench-time` and the six individual
  timing targets matched the commands at `99ad6648` for the 27 retained MML binaries.
  This held with default settings and with export and build overrides.
- `make -C benchmark -j3 mml` built 27 binaries in fresh, separate build directories.
  `make -C benchmark bench-mml` passed all 270 measured executions with Hyperfine 1.20.0
  and GNU timeout 9.13. The CI statistics reader accepted all 27 results.
- All six sieve binaries ran with 10,000,000 and counted 664,579 primes. All 14 matrix
  binaries printed `Trace Checksum: -286176`. Both n-body programs printed
  `-0.169075164` and `-0.169059907` at 50,000,000 steps.
- O0 LLVM IR shows a loop back edge and no self-call in `init_sieve` and both
  `fill_matrix_loop` functions.
- The three `bench-self-*` comparisons passed all 2,400 measured executions at
  20 warmups and 200 runs per binary. With `BENCH_RUNS=2 LOG_BENCH_RESULTS=1`,
  all 24 measurements passed and the nine JSON, CSV and Markdown exports matched
  the expected commands.
- The sandbox blocked the `kern.clockrate` query from `/usr/bin/time -l`.
  All 12 `-time` runs passed outside the sandbox.
- For all three programs, both timing modes ran O0 alone, O3 then O1, and
  O3 then O1 then O3 in the specified order. The repeated selection also passed
  with `BINDIR=.` and `./` in every command. Both modes stopped on a deliberate
  failure in the first command.
- Dry runs covered all 340 sequences of one to four optimization levels, including
  repeats. The collection and both timing modes agreed for all three programs with
  `BINDIR=.` and `BINDIR=builds/nested-bin` (2,040 comparisons).

## Risks / Notes

Make ignores old no-TCO binaries in the output directory. A dry run with all 12
obsolete filenames present selected only the 27 standard binaries. In an empty
directory none of the 12 obsolete targets had a build rule.

The timing commands use each build list directly. Independent command lists could
schedule binaries excluded from the build. Make's `$^` also drops repeated entries
and strips `./`, which can cause `time` to search `PATH` for a different executable
with `BINDIR=.`.

## Signoff

- Workstream signoff: granted
- Tracked item completion: granted
- Local commit authorization: granted

## Task Working Memory

The Makefile and runner select 27 binaries. All [local checks](#verification)
passed at the default stack limit. Six specialists reviewed the code and repeated
the review on each fix. Independent verifiers confirmed the list, documentation,
path and repeated-entry findings. The final review was clean.
