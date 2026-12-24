# Reject overflowing Float and Double literals at compile time

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** CORRECTNESS
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Decide that a literal rounding to infinity is a compile-time error.
2. [ ] **planned** — Diagnose overflow at the literal and document the rule for both types.
3. [ ] **planned** — Check finite values and overflow on both sides of each rounding boundary.

## Tags

- language
- parser
- diagnostics

## Problem

The [literal parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/literals.scala)
converts decimal text directly with `toFloat` or `toDouble`. A sufficiently large
decimal becomes infinity without a diagnostic. Out-of-range Int literals receive
a diagnostic. See the [Double findings](double-and-n-body.md#risks--notes).

## Outcome

Reject a decimal literal at compile time if it rounds to infinity at its own
precision. Report the error at the literal and identify the affected type.

## Scope

Only decimal source literals are in scope. Arithmetic overflow, explicit conversions,
malformed suffixes and new literal syntax are separate.

## Plan (Approval Gate)

Round the decimal text directly to Float or, for a `D` suffix, to Double.
Check the rounded value for infinity and document the rule in the
[language reference](../../docs/language-reference.md#literals).

The overflow policy is settled. Implementation approval is pending.

## Verification

Use legal MML decimal spellings. For an overflowing Float, append 38 zeroes and
`.0` to `4`. For an overflowing Double, append 308 zeroes and `.0D` to `2`.
Check each diagnostic and its source span, including under unary negation.
Accept the overflowing Float example with a `D` suffix and verify that finite
decimals near each type's limit still compile.

## Risks / Notes

An approximate decimal threshold can reject values that still round to a finite
number. The decision concerns the rounded value at the target precision.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Next, prepare literal tests for both precisions and the expected diagnostic spans.
