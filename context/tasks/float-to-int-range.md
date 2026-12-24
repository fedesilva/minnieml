# Panic on invalid Float and Double conversions to Int

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Kind:** CORRECTNESS
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** `dev/float-to-int-range`
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Choose a runtime panic for nonfinite and out-of-range inputs.
2. [x] **complete** — Guard both conversions and update the language reference.
3. [x] **complete** — Verify boundary cases and runtime inputs at O0 and O3.

## Tags

- language
- codegen
- LLVM

## Problem

LLVM's `fptosi` produces poison for NaN, infinity and values whose truncated
result does not fit in the destination integer type. Branching on a comparison
of that result has undefined behavior.

In the [Double experiment](double-and-n-body.md#risks--notes), converting the
square of `1000000000000.0D` and branching on the result printed `2147483647` at
O0. At O3, LLVM reduced `main` to `unreachable` and the program exited with status 133.

## Outcome

`float_to_int` and `double_to_int` truncate finite inputs toward zero. Both panic
on NaN, either infinity or a truncated result outside the signed 32-bit range.
The diagnostic names the conversion and the range error.

## Scope

Cover signed Int results from both source types. Floating-point arithmetic, overflow
in source literals and [Int arithmetic](defined-int-arithmetic.md) have separate contracts.

## Plan (Approval Gate)

Approved scope covers the checked conversions, [conversion reference](../../docs/language-reference.md#type-conversion),
compiler design, reference prelude, and execution tests at O0 and O3.

## Verification

The [converter execution tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/stdlib/NumericConverterExecutionTests.scala)
cover constants and command-line inputs at O0 and O3. Valid cases check exact output.
Out-of-range values, NaN and both infinities must exit with status 134 and report
`panic: float_to_int: integer out of range` or the corresponding Double diagnostic.

On macOS arm64 with Clang 23.1.1, `sbtn scalafmtAll`, `sbtn scalafixAll`,
`./tests/smoke/run.sh all` (8/8), `sbtn testFull` (3,108 library and 9 CLI tests),
and `sbtn mmlcPublishLocal` passed. The installed compiler produced the expected
Double panic before branching in the [square experiment](#problem) at O0 and O3.
`make -C benchmark clean` and `make -C benchmark mml` rebuilt 27 binaries.

Both Linux builders ran
`sbtn "testOnly *NumericConverterExecutionTests *RuntimeTests *AggregateAbiTests"`
with Clang and LLVM 20.1.8 and JDK 25.0.4.1.1. All 32 tests passed inside each
container, including native fixture execution on `mml-linux-arm64` (aarch64) and
emulated execution on `mml-linux-amd64` (x86_64).

## Risks / Notes

The range tests cover the difference in precision at the limits. `-2147483648.5D`
truncates to a valid Int, while converting `2147483647` to Float rounds up to
`2147483648.0`, which must panic on conversion back to Int.

## Signoff

- Workstream signoff: approved for the checked conversions, documentation and tests.
- Tracked item completion: approved.
- Commit authorization: granted for the implementation and task records.

## Task Working Memory

The [converter declarations](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/NumericConverters.scala)
bind to the C functions `float_to_int` and `double_to_int`. Both call the private
[runtime helper](../../modules/mmlc-lib/src/main/resources/mml_runtime.c#L636)
`checked_truncate_to_int`. Widening Float to Double preserves its value, so the helper
can check `-2147483649 < value < 2147483648` for both precisions before casting.

[Host and Linux verification](#verification) passed. Two independently verified review
findings concerned test callback indentation and the explanation of the largest valid Float.
Both fixes passed formatting, lint and all eight converter tests. All six specialists
completed the initial review and the narrow re-review. No findings remain.
