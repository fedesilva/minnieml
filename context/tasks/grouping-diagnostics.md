# Prevent cascading diagnostics after expression grouping fails

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** BUG
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **planned** — Isolate the primary grouping failure and trace the dependent diagnostics.
2. [ ] **planned** — Correct recovery and verify that independent errors remain visible.

## Tags

- diagnostics
- expression rewriting
- type checking

## Problem

In the Uranus call in [nbody-safe.mml](../../benchmark/nbody-safe.mml), replace
`(-15.1111514016986312D)` with `-15.1111514016986312D` and leave the rest unchanged.
The rewriter stops collecting arguments at `-` and rejects the next parenthesized
argument. The type checker also asks for an annotation on `-` and reports a signature
mismatch on the final `* solar_mass`. Neither message explains the grouping failure.

A wrong argument has the same effect on an operator, although the call is grouped correctly:

```mml
fn read(x: Int): Int = x;;
pub fn main(): Unit = println (int_to_str (read true + 1));;
```

```
Type mismatch: expected Int, got Bool (expected by read)
No signature of '+' matches the arguments and expected type
```

The first error is right. The second is noise, because `read` returns an `Int` for every argument.
An array read with a wrong index, `xs.[true] + 1` with `xs: Array Int`, gives the same two
errors. `read true` alone gives only the first.

An unknown type in an argument annotation, `read 1: NoSuch`, also gives two errors:
"Undefined type: 'NoSuch'" and "Cannot resolve type for argument".

## Outcome

Report the actionable problem once. Preserve independent errors in the
same expression and elsewhere in the program.

## Scope

Cover diagnostic recovery in the compiler and editor. The
[negative argument rule](negative-arguments.md) and
[details for genuine mismatches](operator-mismatch.md) are separate decisions.

## Plan (Approval Gate)

Trace the failed expression from
[ExpressionRewriter](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ExpressionRewriter.scala#L157)
through [TypeChecker](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/TypeChecker.scala#L793).
Identify which constraints depend on the lost call structure. Trace the wrong argument
separately, because its cause can differ. Propose a bounded repair and regression tests
for approval.

## Verification

`mmlc ast benchmark/nbody-safe.mml` with the edit above reported all three errors.
`mmlc ast` reported both errors for `read true + 1` and for `xs.[true] + 1`.
Add a minimal failing case, its parenthesized control and a case with a separate
type error. Add both wrong-argument cases, each with one expected error. Check messages
and source locations in the CLI and editor.

## Risks / Notes

The final product may inherit the statement's expected `Unit` type during recovery.
Confirm that path before relying on it. Suppressing every error inside a failed
expression could hide independent mistakes.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Reduce the Uranus call and trace the expected type reaching the final multiplication.
Keep a failing grouping example even if the language later accepts bare negative arguments.
