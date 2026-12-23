# Define Int arithmetic at the limits and fix the overflow regression test

## Metadata

- **Owner:** The Author
- **Status:** design
- **Kind:** CORRECTNESS
- **Priority:** HIGH
- **Created:** 2026-12-23
- **Target Branch:** unassigned

## Execution Checklist

1. [ ] **design** — Settle the boundary behavior for signed 32-bit arithmetic.
2. [ ] **planned** — Reproduce the lost overflow check with a runtime operand at O3.
3. [ ] **planned** — Fix the operator definitions, update the affected tests and language reference, and verify at O0 and O3.

## Problem

The runtime test expects `2147483647 + 1` to equal `-2147483648`.
Both operands are literals. At O3 the test passes, although the compiler emits
`add nsw`, which produces poison on signed overflow. A caller testing
`(a + 1) < a` can lose that branch entirely, even when it passes the same
maximum integer at runtime. Multiplication makes the same no-overflow promise.
Several code-generation tests explicitly require `add nsw`.
[Runtime assertion](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/RuntimeTests.scala#L483) ·
[IR assertion](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/FunctionSignatureTest.scala#L345)

Integer division and remainder emit unguarded `sdiv` and `srem`. Both have
undefined behavior when the divisor is zero or the operands are the minimum
integer and −1. [Compiler operators](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/StandardOperators.scala) ·
[Prelude operators](../../modules/mmlc-lib/src/main/resources/prelude.mml)

## Outcome

Proposed contract for the built-in `Int` operators:

| Operation or input                           | Proposed behavior                       |
| -------------------------------------------- | --------------------------------------- |
| Addition, subtraction, multiply, unary minus | Wrap to a signed 32-bit result          |
| Division or remainder by zero                | Panic with a diagnostic                 |
| `-2147483648 / -1`                           | Panic because the quotient cannot fit   |
| `-2147483648 % -1`                           | Return the exact remainder, zero        |

For other inputs, division rounds toward zero and a nonzero remainder has the
dividend's sign.

## Plan (Approval Gate)

Replace the constant-only overflow assertion with an execution test that
reads the operand from a process argument. Keep the fixture's existing
coverage for literal limits, widening and other runtime operations.

Lower wrapping addition and multiplication without unconditional `nsw`.
Handle exceptional division and remainder operands before executing the
LLVM operation. Keep the compiler's injected operators, the prelude and the
[language reference](../../docs/language-reference.md#basic-types) in sync.
Update IR assertions that hard-code `nsw` while retaining the call, capture
or loop property each test checks.

Approval: pending for the contract and implementation.

## Verification

The existing Int32 boundary test passed at O3. In an isolated LLVM check,
`opt -passes='default<O3>'` folded the fixture's constant comparison to
success and the runtime-operand comparison to `false`.

Run the new executable at O0 and O3. For input `2147483647`, require
`(a + 1) < a` to take the true branch. For input `41`, require the same
binary to take the false branch. Show that the maximum-input case fails on
the old O3 build and passes after the fix.

Also check that doubling `2147483647` gives −2, subtracting one from the
minimum wraps to the maximum, and negating the minimum gives the minimum.
Exercise both exceptional operand pairs for `/` and `%`, including the
diagnostic and failure exit for each panic. Check ordinary signed division
and remainder with `-7` and `3`.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

The first decision is the arithmetic contract, including the distinct results
for minimum divided by −1 and minimum modulo −1. The runtime-argument test
is the first implementation step once the contract is settled.
