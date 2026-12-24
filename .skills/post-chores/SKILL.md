---
name: post-chores
description: Verify work and block closure on unacknowledged risks or bugs. Require clean self-review through local code-review before every code handoff, including intermediate checkpoints. Use tracking-doc-review for tracking files.
---

# Post Chores

Apply before handing off code, marking it `ready_for_signoff`, or closing a task,
subtask, or errand. For non-code work, skip code review. The closure check applies
to all work. Report progress or blockers without requesting signoff while code review
is pending.

Read `AGENTS.md`, `context/coding-rules.md`, `context/qa-rules-and-coding-style.md`,
and `context/dev-tools.md` directly. When tracking is involved, also read tracking rules,
the tracker, and the relevant task. Derive completion requirements from those sources.

## Ordinary checks

1. Inspect status and the complete workstream diff, including untracked files. Preserve
   unrelated work. Remove temporary artifacts and diagnostics introduced in this scope.
2. Check comments, documentation, and TODOs against the current behavior and evidence.
   Repair authorized inconsistencies; raise decisions that need broader authority.
3. For compiler changes, execute every applicable formatting, lint, smoke, full-suite,
   publishing, benchmark, and memory gate in `context/coding-rules.md`. Coordinate shared
   build access: never run concurrent `sbtn` sessions. Run local `qa-enforcer` for compliance.
4. For context-only or documentation-only changes, check consistency, local links, and
   `git diff --check`; do not run compiler gates. For samples or tooling, use checks that
   establish their changed behavior, following applicable repository rules.
5. Record actual results, including failures, ignores, and explicit waivers. Never infer
   workstream signoff, task completion, or commit authority from passing checks.

## Focused tracking review

For tracked work, invoke local `tracking-doc-review` directly in the current agent even
if no tracking file appears in the diff. Also invoke it for tracking changes in errands.
Give it the affected task, its parent when closing a subtask, existing tracker entry,
task-local Author instructions, and factual evidence. Require its whole-record current-state
check; reviewing only changed lines or the execution checklist is insufficient.

Iterate authorized tracking-only fixes and focused rechecks. Repeat the current-state check
after the final review corrections and authorized status, signoff, or completion edits,
before handoff or commit. An earlier passing review does not cover later bookkeeping.
Do not report tracking clean while a completed step is still presented as next, remaining,
or blocked work anywhere in the affected current records. Report unresolved ambiguity
explicitly rather than passing it to the next task-pick as routine cleanup.

Keep tracking files out of the code review diff, even when they accompany code.

## Self-review for code changes

Self-review means running the local `code-review` skill. Inspecting the diff, running
tests or checking tracking consistency cannot satisfy this requirement. Include code
at every checkpoint, including tooling, editor grammars, samples and tests. Require
all six specialists and a fresh verifier for each atomic claim.

1. After verification and any focused tracking review, follow `code-review` to spawn
   a separate coordinator for the complete code diff, including generated and
   untracked code. Supply the approved goal, scope, source paths, current
   verification evidence, skipped gates, and limitations.
   The coordinator dispatches the specialists and verifiers and returns their findings.
2. If the review returns confirmed findings, end the read-only review and fix all
   findings within the approved scope, each with the smallest edit; do not rewrite
   surrounding comments or prose. Rerun affected checks and refresh the focused
   tracking review when applicable.
3. Invoke `code-review` again for a narrow re-review of each fix with fresh agents
   and updated evidence. Repeat steps 2 and 3 for any remaining or new findings
   until the review comes back clean. Include wording and comment fixes.

A clean result requires complete coverage of the original scope and all subsequent
changes, completed independent verification, and no actionable findings. Recover
missing coverage through `code-review`. If a decision, unavailable evidence, or
a failing required check blocks completion, report the blocker and withhold handoff.

## Before any closure

After the applicable checks and reviews, follow the
[risk and bug acknowledgment rule](../../context/task-tracking-rules.md#risks-and-bugs-before-closure).
Compare outstanding findings from the work and **Risks / Notes** with the Author's
explicit decisions. Include out-of-scope findings and anything uncovered during review.

If any risk or bug lacks acknowledgment, give the Author a numbered list with evidence,
impact, uncertainty and existing tracking. Ask which to fix, track, defer or ignore.
**End the turn and wait.** Keep the work open. Do not act on signoff, draft or update
follow-up tasks, commit, push or ship in the same turn.

Honor decisions already made. A general signoff or close command cannot clear this check.
Recheck after a reply or a change in findings. Resume only when every outstanding item
has explicit acknowledgment and the other required checks pass.

## Code handoff

Keep task working memory current. Recheck status and confirm the final code diff matches
the reviewed scope. If it changed, rerun affected checks and repeat the review loop
for the changed scope. Reuse completed review evidence for unchanged work.
Check again after any closure edits and before committing.
For tracking-only edits, repeat `tracking-doc-review` without restarting code review.

Before asking for signoff, report the scope, checks, `code-review` coverage, findings,
fixes, verifier outcomes, outstanding risks and bugs, and limitations. Distinguish semantic
checks, LLVM validation, execution, sanitizers, and performance measurements.
Commit only when authorized, including by a close command under the tracking rules.
