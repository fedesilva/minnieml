# Parse each numeric literal as one token

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Kind:** BUG
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** dev/numeric-literal-boundaries
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Cover malformed numbers and valid adjacent punctuation.
2. [x] **complete** — Scan the full token before classifying it as Int, Float or Double.
3. [x] **complete** — Verify recovery, source locations and the language reference.

## Tags

- parser
- diagnostics

## Problem

At `fc200d20`, only the Double alternative checks the end of a word. The Float
and Int alternatives accept shorter prefixes, so the error points at a name or
a later term.

| Input | Tokens at `fc200d20` |
|---|---|
| `1.5Dx` | Float `1.5`, name `Dx` |
| `1.5x` | Float `1.5`, name `x` |
| `1coco` | Int `1`, name `coco` |

## Outcome

The [numeric parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/literals.scala)
reads up to whitespace, a valid delimiter or the end of input before classifying a
number as Int, Float or Double. An attached identifier makes the entire token
invalid. One diagnostic spans that token.

Symbolic operators and punctuation can end a number. In `1.5D+2.0D`, the `+` separates two
Double literals. In `1.5Dcoco`, the whole token is invalid.

## Scope

Cover integers, decimals with and without a leading digit, and uppercase `D`.
Keep [valid literal syntax](../../docs/language-reference.md#literals), operator grouping
and integer range checks intact. Exponent syntax and
[floating-point overflow](floating-point-literal-overflow.md) are separate questions.

## Plan (Approval Gate)

Add regression tests for token boundaries, diagnostic spans and recovery. Apply the
same boundary rule to all three numeric types and document it in the language reference.

Implementation approved for the parser, regression tests and language reference.

## Verification

The [Double parser check](double-and-n-body.md#prelude-and-language-reference)
observed `Dx` as a separate name. At `fc200d20`, the initial regression run
failed all eight malformed cases and passed all four valid cases.

[NumericLiteralTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/parser/NumericLiteralTests.scala)
checks one diagnostic with the exact spelling and span for each example above,
`1.5Dcoco`, `.5D_`, `1.5D2`, `3D`, `1.5d` and `2147483649x`. Each case checks the next
declaration and its `1.5D;` initializer. Valid cases cover `42`, `.5`, `1.5` and `1.5D` at end of
input, adjacent operators in `1+2`, `1.+2` and `1.5D+2.0D`, parentheses in `(1.5D)` and
whitespace in `1.5 Dx`.

Three regression tests reproduced the recovery failures found in review. All 18
numeric boundary tests passed with the fixes, including those three. The editor
checks cover `1x+2` and `1x+1x`, with separate ranges for each malformed operand and `+`.
`scalafmtAll`, `scalafixAll` and all 286 focused parser and semantic tests passed.

Replaying either editor test exposed an exhausted iterator of expected ranges.
With the ranges stored in an immutable list, each test passed twice on the same
Cats Effect `IO`, once on a fresh `IO` and twice through MUnit.

On macOS arm64, `./tests/smoke/run.sh all` passed all eight checks.
`sbtn testFull` passed 3,102 library tests and nine CLI tests with none skipped.
After `sbtn mmlcPublishLocal`, the language server returned the expected diagnostic
messages and ranges for 19 in-memory documents, including both signed Int limits.

A clean `make -C benchmark mml` built all 27 binaries in isolated output directories.
Checked and unchecked MML n-body both printed `-0.169075164` initially,
`-0.169087605` after 1,000 iterations and `-0.169059907` after 50,000,000 iterations.

## Risks / Notes

**Type annotations.** A recovered number keeps its type annotation on the enclosing
expression. In `1x:;` and `1x: Missing`, the compiler reports both the literal error
and the missing or undefined type.

**Integer range.** In `2147483649+1x`, the range error covers just the integer.
Recovery stops before `+`, so the compiler also reports `1x`. The parser accepts
the magnitude `2147483648` to allow the minimum signed Int.

**Accepted diagnostic behavior.** In `1x+1x`, the editor highlights each `1x` as
an invalid numeric literal. It also reports insufficient type information at `+`.
The operator has its own source location, so the
[diagnostic visibility rules](../../docs/design/compiler-design.md#error-accumulation-model)
keep that message visible. No suppression change is planned.

**Minimum Int in a failed expression.** The extra range diagnostic in
`1x+ -2147483648` is accepted as-is. The language server flags `2147483648`
as out of range because the
[expression rewriter](../../docs/design/compiler-design.md#semantic-phase-9-expressionrewriter)
leaves the failed expression ungrouped. The type checker cannot select built-in
negation. The extra range error disappears in `1x+(-2147483648)`. The valid
expressions `1+ -2147483648` and `-2147483648` both pass.

## Signoff

- The parser, regression tests and language reference have signoff.
- Both diagnostic behaviors in [Risks / Notes](#risks--notes) are accepted.
- Task closure and delivery are authorized.

## Task Working Memory

The parser, diagnostic messages, regression tests and language reference cover
the full numeric token. All 3,111 tests and eight smoke checks passed. Both MML
n-body programs matched the reference energies at both workloads.

All three `code-review` rounds included six specialists. Independent verifiers
confirmed 14 of 16 claims. All 14 have fixes, and the final review was clean.
