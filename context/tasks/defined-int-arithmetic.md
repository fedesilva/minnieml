# Define Int arithmetic at the limits and fix the overflow regression test

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Kind:** CORRECTNESS
- **Priority:** HIGH
- **Created:** 2026-12-23
- **Target Branch:** `dev/intrinsic-arrays`

## Execution Checklist

1. [x] **complete** — Settle the boundary behavior for signed 32-bit arithmetic.
2. [x] **complete** — Test the overflow check with a runtime operand at O0 and O3.
3. [x] **complete** — Fix the operator definitions, update the affected tests and language reference, and verify at O0 and O3.

## Problem

Addition and multiplication carried LLVM's `nsw` flag, which makes a signed overflow undefined.
At O3 a caller testing `(a + 1) < a` could lose that branch entirely. The regression test used
two literals, so it passed anyway. Division and remainder were undefined for a zero divisor and
for the minimum integer with −1.

## Outcome

| Operation or input                           | Behavior                                |
| -------------------------------------------- | --------------------------------------- |
| Addition, subtraction, multiply, unary minus | Wrap to a signed 32-bit result          |
| Division or remainder by zero                | Panic with a diagnostic                 |
| `-2147483648 / -1`                           | Panic because the quotient cannot fit   |
| `-2147483648 % -1`                           | Return the exact remainder, zero        |
| Shifts                                       | Use the low five bits of the count      |

For other inputs, division rounds toward zero and a nonzero remainder has the
dividend's sign.

## Implementation

Commit `208be8f9` implements the contract.

- The [compiler operators](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/Operators.scala)
  and the [prelude](../../modules/mmlc-lib/src/main/resources/prelude.mml) emit `add`, `sub` and
  `mul` without no-wrap flags.
- Division, remainder and shifts call checked functions in the
  [runtime](../../modules/mmlc-lib/src/main/resources/mml_runtime.c).
- The [language reference](../../docs/language-reference.md#basic-types) documents the rules.

## Verification

[IntArithmeticExecutionTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/stdlib/IntArithmeticExecutionTests.scala)
runs at O0 and O3 with operands from the command line. It covers `(a + 1) < a` for `2147483647`
and `41`, wrapping at both limits, both exceptional operand pairs for `/` and `%`, the panic
messages and exit codes, ordinary signed division and the shifts.

The suite is part of the
[recorded full run](intrinsic-arrays.md#checks-of-the-function-summaries) of 2026-12-29.

## Signoff

- Workstream signoff: granted, with the intrinsic arrays work
- Tracked item completion: granted
- Commit authorization: granted

## Task Working Memory

No work remains.
