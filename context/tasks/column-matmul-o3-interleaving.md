# Investigate why LLVM O3 slows down unchecked column-wise matmul on Apple M5

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** improvement
- **Priority:** LOW
- **Created:** 2026-12-23
- **Target Branch:** unassigned

## Execution Checklist

1. [ ] **planned** — Identify the LLVM passes that produce the O1 and O3 inner loops.
2. [ ] **planned** — Measure how much of the speedup a hint on the inner loop alone recovers.
3. [ ] **planned** — Recommend keeping LLVM's defaults, reporting the case upstream, or changing MML.

## Tags

- codegen
- LLVM
- performance

## Problem

On Apple M5, the unchecked 500×500 matrix multiply walks down a column of B
with a 2,000-byte stride. Default O3 keeps two independent partial sums in
the inner loop. O1 keeps four. In a comparison with tail-call optimization
enabled, O3 took 23.43 ms and O1 took 18.67 ms by median.
[Benchmark source](../../benchmark/mat-mul.mml) · [December analysis](../../benchmark/results/report-2026-12-23-aarch.md#why-o1-beat-o3-in-the-column-loop)

LLVM's **interleave count** controls how many copies of the loop body its
vectorizer schedules together. Forcing count 1 disables interleaving in that
pass. At O3 this produced the same inner-loop instructions as O1 and took
18.71 ms. Count 8 produced two four-lane multiply-adds and took 16.32 ms,
30.3% less time than default O3. Both settings applied to every loop in the
module. Those timings leave the contribution of the column loop unresolved.
[O3 loop IR](../../benchmark/results/2026-12-23/ir/MatMul_opt.ll#L84) · [Disassembled loops](../../benchmark/results/2026-12-23/verification/loop-disassembly.txt)

## Outcome

A reproducible LLVM example, timings for a change confined to the inner
loop, and a recommendation supported by that evidence. A reduced example
that also reproduces outside MML would support an upstream LLVM report.
A frontend change would need a way to recognize other loops that benefit.

## Scope

Investigate unchecked strided integer reductions. Use row-wise matmul as
the control for contiguous access. Checked array access has its own
[bounds-check freeze ticket](array-bounds-check-freeze.md).

## Plan (Approval Gate)

Compare pass output at O1 and default O3 to find where the accumulator counts
diverge. Reduce the kernel to a strided dot product while preserving the
observed difference.

At O3, vary the interleave count on the inner loop alone. Compare the
resulting instructions and elapsed medians with default O3 in the same run.
Time row-wise matmul alongside it. Include the IR, compiler flags, toolchain
version and timing samples with the result.

Approval: pending for execution.

## Verification

The baseline experiment used 20 warmups and 60 measured runs per build.
Every build returned the matrix trace −286,176. Check this trace for both
matrix loop orders in the loop-local experiment.

## Risks / Notes

Forcing a count changes more than accumulator count at higher settings.
At count 8 the compiler also gathers strided loads into vector lanes.
An earlier benchmark removed forced interleave settings from the row-wise
MML recipes. [Earlier matmul measurements](completed/link-directive.md#L280)

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

The measured binaries establish the two- and four-accumulator loops. The
next step is to capture pass output for the unchecked column loop at both
optimization levels and identify the first transformation that accounts for
the split.
