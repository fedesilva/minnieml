# Parse each numeric literal as one token

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** BUG
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **planned** — Cover malformed Int, Float and Double tokens and valid adjacent punctuation.
2. [ ] **planned** — Scan the full token before classifying it or reporting a malformed literal.
3. [ ] **planned** — Verify recovery, source locations and the language reference.

## Tags

- parser
- diagnostics

## Problem

The [numeric parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/literals.scala)
checks the boundary after `D` only. When that check fails, the Float alternative can
still accept the decimal prefix. The error then points at a name or a later term.

| Input | Tokens the parser accepts |
|---|---|
| `1.5Dx` | Float `1.5`, name `Dx` |
| `1.5x` | Float `1.5`, name `x` |
| `1coco` | Int `1`, name `coco` |

## Outcome

Scan from the start of a number to whitespace, a valid delimiter or the end of input.
Classify the whole token as Int, Float or Double. An attached identifier is part of
the malformed token. Report one error spanning that token without retrying a shorter
numeric prefix.

Operators and punctuation can end a number. In `1.5D+2.0D`, the `+` separates two
Double literals. In `1.5Dcoco`, the whole token is invalid.

## Scope

Cover integers, decimals with and without a leading digit, and uppercase `D`.
Keep [valid literal syntax](../../docs/language-reference.md#literals), operator grouping
and integer range checks intact. Exponent syntax and
[floating-point overflow](floating-point-literal-overflow.md) are separate questions.

## Plan (Approval Gate)

Add regression tests for token boundaries, diagnostic spans and recovery. Apply the
same boundary rule to all three numeric types and document it in the language reference.

The boundary rule is settled. Implementation approval is pending.

## Verification

The [Double parser check](double-and-n-body.md#prelude-and-language-reference)
observed `Dx` as a separate name. Source inspection confirms the other two splits.
Require one diagnostic per malformed token for the three examples above, `1.5Dcoco`,
`.5D_` and `1.5D2`. Check that parsing resumes at the next declaration.
Accept `42`, `.5`, `1.5` and `1.5D` at end of input. Preserve the token boundaries
in `1+2`, `1.5D+2.0D`, `(1.5D)`, `1.5D;` and `1.5 Dx`.

## Risks / Notes

The Double, Float and Int alternatives share prefixes. A failed decimal must not
silently fall back to its integer prefix.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Start with parser tests that reject `1.5Dx` as a single malformed literal and
preserve both operands and the operator in `1.5D+2.0D`.
