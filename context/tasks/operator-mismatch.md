# Show types in operator mismatch diagnostics

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** improvement
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **planned** — Specify the evidence and wording for operand and result mismatches.
2. [ ] **planned** — Preserve that evidence and verify compiler and editor diagnostics.

## Tags

- diagnostics
- protocols
- operators

## Problem

The message `No signature of '*' matches the arguments and expected type` omits
the operand types, the expected result and the available signatures.
[ProtocolError.IncompatibleArguments](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ProtocolError.scala#L37)
carries only the reference. The
[message formatter](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/util/error/print/ProtocolMessage.scala#L114)
has no explicit record of the failed comparison.

## Outcome

Show the actual operand types, the expected result when known, and relevant
candidate signatures with parameter and return types. Make it clear whether
the operands or the result prevented a match.

## Scope

Cover genuine operator mismatches in the CLI and editor. Preserve overload
selection and source ranges. Handle [cascading errors](grouping-diagnostics.md)
separately.

## Plan (Approval Gate)

Inspect the evidence available at
[selection failure](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/TypeChecker.scala#L1662).
Propose diagnostic examples and a bounded change to the error and formatter for approval.

## Verification

[ProtocolDiagnosticTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/ProtocolDiagnosticTests.scala#L27)
asserts the generic message for `let result = 1 + true;`. Use this case to check
operand reporting without an explicit result constraint. Add a well-grouped
multiplication of two Doubles in a context requiring a different result type.
Check for one diagnostic at the operator in each case.

## Risks / Notes

An expected result may be absent. Avoid inventing a type or presenting signatures
of unrelated arities as viable choices.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Start with the existing mixed-operand test and contrast it with a result-only
mismatch. Agree on the displayed evidence before implementation.
