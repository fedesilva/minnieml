# Panic on invalid Float and Double conversions to Int

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** CORRECTNESS
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Choose a runtime panic for nonfinite and out-of-range inputs.
2. [ ] **planned** — Guard both conversions and update the language reference.
3. [ ] **planned** — Verify boundary cases and runtime inputs at O0 and O3.

## Tags

- language
- codegen
- LLVM

## Problem

[`float_to_int` and `double_to_int`](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/NumericConverters.scala)
use LLVM's `fptosi`. NaN, infinity and values whose truncated result does not fit
in a signed 32-bit Int produce LLVM poison. Branching on a comparison of that
result has undefined behavior.

In the [Double experiment](double-and-n-body.md#risks--notes), converting the
square of `1000000000000.0D` and branching on the result printed `2147483647` at
O0. At O3, LLVM reduced `main` to `unreachable` and the program exited with status 133.

## Outcome

`float_to_int` and `double_to_int` truncate finite inputs toward zero. If the
truncated value fits in a signed 32-bit `Int`, return it. Otherwise panic with a
diagnostic naming the conversion and the range error. NaN and either infinity
also cause a runtime panic.

## Scope

Cover signed Int results from both source types. Floating-point arithmetic, overflow
in source literals and [Int arithmetic](defined-int-arithmetic.md) have separate contracts.

## Plan (Approval Gate)

Check that the input is finite and its truncated value fits before executing
`fptosi`. Document the panic in the [conversion reference](../../docs/language-reference.md#type-conversion).

The conversion policy is settled. Implementation approval is pending.

## Verification

Extend the [converter execution tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/stdlib/NumericConverterExecutionTests.scala)
with runtime inputs as well as constants. Cover both signs, values near each Int
limit, NaN and infinities. At O0 and O3, check valid results and verify that invalid
inputs produce the expected panic diagnostic and a failing exit status.

## Risks / Notes

Float and Double have different spacing near the limits. A Double such as
`-2147483648.5D` truncates to a valid Int. A range test on the untruncated
value can reject it incorrectly.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Next, specify the range checks for each precision and prepare boundary tests.
Include `-2147483648.5D`, which must yield `-2147483648`, and `-2147483649.0D`,
which must panic.
