# Integrate the PAP ownership tutorial into the language reference

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Disposition:** Dismissed without adapting the tutorial.
- **Kind:** improvement
- **Priority:** LOW
- **Tags:** `component:language-reference`, `concern:documentation`
- **Created:** 2026-10-21
- **Target Branch:** main

## Execution Checklist

1. [x] **complete** — Check the reported conflict in the consuming-PAP rules.
2. [x] **complete** — Dismiss the proposed tutorial adaptation.

## Problem

The proposal combined a step-by-step version of the
[PAP ownership tutorial](../../../mml/samples/pap-ownership.mml) with a reported conflict
between the consuming-parameter rules and the list of ownership errors.

## Outcome

The tutorial stays in the sample. The language reference already distinguishes creating
a consuming PAP from calling it again after it transfers its stored payload.

## Scope

The proposal covered ownership at creation, invocation and cleanup for an owning
closure, a borrowing PAP and a consuming PAP. See the [sample review](pap-ownership-sample.md).

## Verification

The [parameter rules](../../../docs/language-reference.md#consuming-parameters) allow
partial application with consuming arguments. The
[ownership rules](../../../docs/language-reference.md#ownership-errors) prohibit calling
a PAP again after it transfers a stored payload. The two rules agree.
This check covered the reference text only.

## Signoff

- Workstream signoff: dismissal approved.
- Tracked item completion: complete by dismissal.
- Commit authorization: local tracking changes only.

## Task Working Memory

No language reference edits or tutorial tests are required under this dismissal.
