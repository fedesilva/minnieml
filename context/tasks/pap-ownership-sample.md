# Check the ownership claims in pap-ownership.mml

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Kind:** CORRECTNESS
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **planned** — Check the three examples and their comments against the ownership rules.
2. [ ] **planned** — Verify the output, rejected uses and cleanup claims against compiler behavior.
3. [ ] **planned** — Report any discrepancies with evidence and proposed corrections.

## Tags

- samples
- ownership
- partial-application

## Problem

The [sample](../../mml/samples/pap-ownership.mml) explains when a closure or partial
application (PAP) can be called twice. Some comments or expected results may be outdated.
The [memory model](../../docs/memory-model.md#partial-applications) links to this example.

## Outcome

Identify which claims hold and which need correction. For each discrepancy, show the
relevant line, the expected behavior and what the compiler actually does.

## Scope

Review the sample only. [Adapting the tutorial for the language reference](pap-ownership-reference.md)
is a separate task.

## Plan (Approval Gate)

Trace who owns the string at creation, invocation and cleanup for `owning`, `borrowing`
and `consuming`. Compare each case with the rules for
[closure ownership](../../docs/memory-model.md#closure-ownership) and
[consuming parameters](../../docs/language-reference.md#consuming-parameters).
Any changes to the sample or compiler need separate approval.

## Verification

Run `mmlc run mml/samples/pap-ownership.mml` and compare the output with the comments.
Test each commented-out use separately, including the second call to `consuming`.
Check the cleanup claims against ownership tests or generated code, including the
case where the PAP is dropped before invocation.

## Risks / Notes

No discrepancy is confirmed. Printed results alone cannot establish when a string is freed.

## Signoff

- Workstream signoff: pending
- Tracked item completion: pending
- Commit authorization: not granted

## Task Working Memory

Start with `let consuming = take_length consumed_text`. Check which value moves when
the PAP is created and which moves when `consuming 0` runs.
