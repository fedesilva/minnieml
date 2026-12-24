# Check the ownership claims in pap-ownership.mml

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Disposition:** Dismissed after checking the move at PAP creation.
- **Kind:** CORRECTNESS
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** main
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Identify when `consumed_text` moves into the partial application.
2. [x] **complete** — Dismiss the wider review of the three examples.

## Tags

- samples
- ownership
- partial-application

## Problem

The [sample](../../../mml/samples/pap-ownership.mml) explains when a closure or partial
application (PAP) can be called twice. Reading a string's length only requires a borrow.
What difference does the consuming parameter make to the caller?
The [memory model](../../../docs/memory-model.md#partial-applications) links to this example.

## Outcome

With `~text`, the binding `let consuming = take_length consumed_text` moves the string
into the PAP. Without `~`, the PAP borrows it and the caller retains ownership.

## Scope

The review covers the sample only. The [reference tutorial](pap-ownership-reference.md)
is a separate proposal.

## Verification

With `~text`, uncommenting `println consumed_text` immediately after PAP creation
produced a compile error before the first call to `consuming`. This agrees with the
[consuming parameter rules](../../../docs/language-reference.md#consuming-parameters).
Removing `~` alone also permits the original program to compile.

## Risks / Notes

The wider checks were dismissed without running them. They included printed output,
other rejected uses, repeated calls and cleanup with and without invocation.

## Signoff

- Workstream signoff: dismissal approved.
- Tracked item completion: complete by dismissal.
- Commit authorization: local tracking changes only.

## Task Working Memory

The use immediately after PAP creation isolates the ownership transfer from invocation.
No sample or compiler changes are required.
