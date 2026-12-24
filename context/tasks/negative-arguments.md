# Decide how calls group negative arguments

## Metadata

- **Owner:** The Author
- **Status:** design
- **Kind:** improvement
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **design** — Compare the interpretations of an unparenthesized minus in a call.
2. [ ] **design** — Decide the rule and document its consequences for partial calls and subtraction.

## Tags

- language
- operators
- function application

## Problem

In the Uranus call in [nbody-safe.mml](../../benchmark/nbody-safe.mml), `set_body`
takes nine arguments. The fourth argument is `(-15.1111514016986312D)`. Removing
its parentheses leaves six parameters unsupplied when the rewriter reaches `-`.

[ExpressionRewriter.buildAppChain](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ExpressionRewriter.scala#L365)
ends the call at an operator. The compiler tries to subtract `15.1111514016986312D`
from the partial call and rejects the following group `(-0.223307578892655734D)`.

## Outcome

Choose a predictable reading for `f x -2`. Keeping the current rule and requiring
`f x (-2)` for a negative argument is a valid outcome.

## Scope

Decide how prefix negation and infix subtraction interact with function application.
[Operator partial application](decide-operator-partial-application.md) covers using
operators as values. [Recovery diagnostics](grouping-diagnostics.md) are separate.

## Plan (Approval Gate)

Compare the current rule with using remaining parameters to recognize an argument.
Try `f x -2`, `f x - 2`, `f x (-2)` and `(f x) - 2` with one- and two-parameter
functions, function values and partially applied functions. Discuss whether spaces
or line breaks should matter. Any implementation requires a separate approved plan.

## Verification

With only the fourth argument unparenthesized, `mmlc ast benchmark/nbody-safe.mml`
reported a dangling group on the fifth argument. The checked-in example groups both
negative arguments. No regression in earlier compiler versions is established.

## Risks / Notes

A rule based on parameter count could change the meaning of an expression when a
callee's signature changes or is unknown during grouping.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Start with the one- and two-parameter examples. The language decision is open.
