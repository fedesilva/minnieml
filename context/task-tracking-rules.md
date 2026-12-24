# Task Tracking Rules

This file is the source of truth for task state, working memory, and lifecycle operations.
Repo-local lifecycle skills are thin wrappers around these rules. The Author may explicitly
override them. Raise an unresolved conflict before proceeding with dependent work.

## Terminology and files

Keep the `context/` top level limited to `tracker.md`, instruction files, and `changelog.md`.
Task definitions, working notes, designs, and supporting evidence belong under `context/tasks/`;
historical records for later review belong under `context/history/`.

- **Workstream**: the work being executed in the current session.
- **Errand**: a transient Workstream without a Tracked Item. It may use a short-lived
  Global note, but has no task file or tracked status.
- **Tracked Item**: a durable task definition in `context/tasks/` or
  `context/tasks/completed/`. Only Author-selected tasks have entries in `context/tracker.md`.
- `context/tracker.md` contains active and near-term work selected by the Author, not the backlog.
- `context/tasks/_template_task.md` is the template for new task files.
- `context/tasks/` holds pending and unarchived task definitions and per-task working memory.
- `context/tasks/completed/` holds archived completed task files.
- `context/changelog.md` holds durable product-change summaries.
- Task files hold their relevant designs and plans alongside scope and working memory.
- `context/history/` holds historical evidence, not active instructions or current task state.

## Focused context loading

Read these rules before task work. Start with `context/tracker.md`, tasks named by the Author,
and their directly relevant records. Read out-of-focus tasks only when the request needs
that information, such as listing the backlog or investigating an explicit dependency.
Read coding rules before code work. Avoid loading the backlog to steer an unrelated session.

## Writing for the reader

Reading is cognitive work. Every sentence must help the reader understand the task or act
on it. Write self-contained current facts: the problem, outcome, scope, dependencies,
decisions, verification, blockers, and next action.

- Do not refer to conversations, requests, sessions, tracking errands, or the act of recording
  a task. The reader must not need the conversation to understand the document.
- Do not narrate previous states or transitions with phrases such as "previously",
  "now", "selected by the Author on", or "implementation has not started" beside `planned`.
  State the current status once and describe the work itself.
- State technical decisions and their rationale directly. Record approval, signoff, and
  commit authorization as concise states with explicit scope, not stories about who said what.
- Describe dependencies by the required result and link the relevant task. Avoid references
  such as "the current repair", "the previous slice", or "this workstream" without a clear,
  self-contained referent.
- Keep dates in metadata or verification evidence when they identify something useful.
  Do not decorate task prose with selection, conversation, or bookkeeping dates.
- Keep task working memory as a compact current handoff, not an append-only session log.
  Replace stale notes instead of requiring the reader to reconstruct state from checkpoints.

Product history belongs in `context/changelog.md`; historical technical evidence belongs in
`context/history/`. Those records describe concrete changes and evidence, never conversation
or administrative narration. Do not move useless prose into another file to preserve it.

For example, write `- **Status:** planned.` rather than a paragraph about task selection,
permission to record it, and implementation not having started.

## Execution checklist

Every task must have one `## Execution Checklist` directly after Metadata. Keep it as the
single current overview of the task's sequential, top-level work: completed, active, and
pending steps together in delivery order. Add it when creating a task, and bring existing
tasks into this format when updating their plans or progress.

- Use a numbered checklist with an explicit status from the allowed task statuses on each
  item. Check an item only when it is `complete`; keep `ready_for_signoff` unchecked.
- Keep one concise row per top-level step, linking its detailed plan or evidence where useful.
  Detailed sections may retain their own internal checklists, but cannot replace this overview.
- Surface only the active subitem beneath its top-level step, with at most its immediate next
  action. Do not expand completed or future subitems into the overview.
- Update the overview at each meaningful checkpoint and before handoff. Reconcile it with
  internal checklists, status fields, signoff, commit evidence, and any tracker entry.
  Replace stale current-state prose; keep historical evidence clearly separate.
- Preserve the agreed scope and order. Listing pending work does not approve implementation;
  verification, signoff, commit, and push remain distinct states under the lifecycle rules.

## Tracker and working memory

Always retain **Global** and **Active Tasks**, even when empty.

Global holds concise cross-workstream observations, reminders, and future
candidates whose task creation is intentionally deferred. These notes are not tasks and
carry neither status nor permission to start work. Remove stale or completed notes. When a
candidate becomes a task, move its durable detail into that task file.

Active Tasks is the Author's selected working set. Add a task only when the Author asks to
put it in current or near-term focus. Listing a task does not authorize implementation.
Display tasks and open subitems in priority order: first listed means first priority.
The tracker order governs tasks; the displayed order within a task governs its open subitems.
Priority labels and scheduling notes in working memory do not override that order. Keep
deferrals reflected in the visible order rather than using them to silently skip earlier work.
Completed work and concrete dependency blockers may make an item non-actionable; report
those explicitly when selecting a later item.
Keep entries limited to the name, task-file link, status, and current focus. Synchronize
existing entries with task files; absence from the tracker is intentional. Remove completed
workstream notes instead of accumulating history there.

Update the relevant task's **Task Working Memory** at meaningful checkpoints before,
during, and after approved work: current implementation, evidence, decisions, blockers, and the next
action. Keep detail there or in linked evidence records, not duplicated in the tracker.
Do not rewrite historical evidence or treat another branch's completed checklist as current.

Record risks and bugs in the task's **Risks / Notes**, including those outside its scope.
Describe the impact and evidence, distinguishing confirmed behavior from suspected problems.
When asked to list findings for tracking, present the list first. Wait for the Author to
select the findings before drafting, creating or updating follow-up tasks.

## Authority and planning

- Create or edit Tracked Items only when asked or within an approved task plan that includes
  that bookkeeping. Do not rewrite task meaning, selected focus, or top-level completion
  without the Author's instruction.
- Research and preparing a plan need no approval. Code, documentation, and structural
  changes require plan approval, per `AGENTS.md`. Once approved, execute work and steering
  within that scope without repeating the gate. Material scope changes need fresh approval.
- Direct, unambiguous non-code orders authorize their specified writes. Do not repeat an
  already settled decision as an approval question.
- Split large work into bounded stages. Obtain review and signoff before advancing to the
  next stage. Keep evidence and relevant task records current for handoff and commits.
- Creating, moving, or archiving a task file is bookkeeping, not evidence of product progress.
- When task intent or evidence is ambiguous, ask instead of inventing scope or completion.

## Branching

Before implementing each approved task, create a `dev/<task-name>` branch unless the
Author directs otherwise. Establish the working branch before making task changes.

If already on a feature or theme branch, inspect its name and recent history for a
thematic connection to the task. Consider the change's size and risk as well: a large or
risky change may warrant isolation even when its theme matches. Continue on the existing
branch when the work clearly belongs there and is reasonably bounded. Otherwise, ask
whether to create a new `dev/<task-name>` branch before proceeding. Do not assume that
any existing feature branch is suitable, or create a new branch mechanically when the
existing theme branch is a sensible fit.

Use Git Town as specified in `context/coding-rules.md`. Record the actual working branch
in the task's **Target Branch** metadata. Leave it unassigned until known. Never infer a
Git Town parent from a branch name or historical checklist.

## Status and completion

Use `design`, `planned`, `in_progress`, `needs_work`, `blocked`, `ready_for_signoff`, and
`complete`.

`design` means the task's semantics or approach need to be settled before implementation
planning. It does not authorize implementation.

`needs_work` means review or verification identified revisions required before signoff.
It does not expand the approved scope.

Use `ready_for_signoff` only after the applicable checks pass. For code changes,
including checkpoints and subtasks, complete local `post-chores` and record the scope,
verification results and clean `code-review` outcome in Task Working Memory first.
Keep active work `in_progress` while review is pending. If code changes, withdraw
readiness until those changes pass review.

Record deferral and missing approvals in task working memory; do not turn them into a
claim that implementation ran. Migrating an old task does not approve its implementation.

### Resolve the workstream before closing

Lifecycle closure requires `close task`, `close subtask`, or `close errand`. Before acting,
identify the unfinished work actually in flight from the current interaction and its relevant tracker
and task working-memory records. A task listed in the tracker is not automatically in flight.

Ask the Author to confirm the intended workstream and wait if the command names the wrong
kind of work, both a task and an errand are in flight, or the target is unclear. Do not infer
that a task command means an errand, or the reverse. Resolve this before changing completion
state, recording signoff, or committing. Confirmation selects the scope; do not repeat a
settled approval once that scope is clear.

### Risks and bugs before closure

Before closing a task, subtask or errand, check **Risks / Notes** where available and
the findings from implementation, verification and review. Include outstanding problems
discovered during the work even if they fall outside its scope or already have a task.

**If any outstanding risk or bug lacks explicit Author acknowledgment, stop.**

1. Give the Author a numbered list of the unacknowledged findings. For each, describe
   the evidence, impact, whether it is confirmed or suspected, and any existing tracking.
2. Ask which to fix, track, defer or ignore. **End the turn with the work open.**
   Wait for the Author's reply. Do not record closure signoff, mark completion, remove
   tracker entries, log closure, commit, push or ship under the pending request.
3. Apply the Author's decisions only to the findings they cover. An explicit decision
   covering the whole list counts. A partial reply leaves the other findings open.
   Record decisions in **Risks / Notes** for tracked work. Only create or change
   follow-up tasks the Author selects.

Honor earlier explicit acknowledgments. A progress report, a task status, silence, general
signoff or a request to close, commit or ship cannot substitute for acknowledgment.
Recheck new or materially changed findings before proceeding. Once all outstanding
findings are acknowledged, resume only the work still authorized. Acknowledgment alone
does not authorize repairs or waive required checks.

### Close the confirmed workstream

`close task` means verify, log, mark complete, and commit. The command supplies workstream
signoff and local commit authorization for that task; do not ask for them again.
`close subtask` supplies signoff and local commit authorization for the named subtask:
verify it, log its product change, mark it complete, and commit only its changes and bookkeeping.
Keep the parent task open and preserve unfinished siblings. Do not request commit approval again.
`close errand` authorizes verification, logging, and a local commit without tracked-task
completion. Explicit limits such as "do not commit" override these defaults. Push only when the Author requests it.
All logging instructions in this lifecycle are conditional on the [Changelog](#changelog)
rules below. Closing or committing work does not by itself require a changelog entry.

1. Complete local `post-chores` for the confirmed task, subtask, or errand before
   recording signoff, marking completion, or committing under a close command.
   Record failures, ignores, and explicit waivers accurately. A close command does not
   waive required checks or authorize unrelated implementation.
2. Enforce [Author acknowledgment of risks and bugs](#risks-and-bugs-before-closure)
   before acting on the close command's signoff or commit authority.
   For a task, verify that no open subtasks or unchecked plan items remain.
   For a subtask, verify only its scoped checklist and leave unfinished sibling items and
   the parent open. Record the signoff supplied by the close command. Report unfinished
   scoped work or failing checks instead of claiming completion; scope reductions require
   Author direction.
3. Reconcile the task, tracker, and changelog using the operations below.
4. Use local `draft-commit` to inspect the exact scope and prepare a plain commit message,
   then commit the completed work and its bookkeeping under the existing authorization.
   Preserve unrelated changes. If the commit fails, report the failure and leave a clear
   task or errand note that the commit remains pending; do not report closure as complete.

Check off a subtask within approved work only after applicable checks and required signoff. Passing checks
alone and automatic checklist updates do not authorize whole-task completion or a commit.
An explicit `close subtask` command authorizes the scoped commit.
Task creation and archive operations do not authorize commits. Never delete task history
except under explicit archive-cleanup authorization.

## Lifecycle operations

All close operations require the [closure checks](#close-the-confirmed-workstream) above.

- **`task add`**: create a task from the template. Add it to the tracker only if selected by the
  Author. Do not log administrative creation to the changelog or automatically commit.
- **`close subtask`**: verify the named checklist item's evidence,
  record its signoff, mark that item complete, update any existing tracker reference, log
  the completed product change, and commit the scoped changes and bookkeeping. Leave
  the parent task and unfinished siblings open. This command supplies local commit
  authorization; do not ask for another approval. Push only when requested.
- **`close task`**: verify the task, record signoff, mark it `complete`,
  remove its tracker entry, log the completed work, and commit the scoped changes.
  Keep its file in `context/tasks/` until archival is requested.
- **`archive task` / `archive tasks`**: move only complete tasks with durably recorded
  outcomes to `context/tasks/completed/`. Remove tracker references and repair
  links to the moved files and links inside them. Preserve historical task contents.
- **`archive cleanup`**: apply only to already completed archived task history. Present
  the exact deletion set and get confirmation before deleting. Repair affected links.
- **`errand`**: begin or continue untracked work, observing ordinary plan approval.
- **`close errand`**: verify untracked work, log it, remove any completed Global
  reminder, and commit the scoped changes. Do not create or close a tracked task.

Avoid duplicate changelog entries when a subtask's changes are already recorded. Closing
never pushes by default. An explicit request such as `close task and push` authorizes that
additional step, using the repository's Git Town guidance and the intended remote branch.

## Changelog

The changelog records completed product changes, including implemented compiler behavior
and changes to product documentation. It does not record administrative work.

**Do not add changelog entries for:**

- Creating, editing, planning, prioritizing, completing, or archiving tasks.
- Recording discussions, proposed architecture, design options, or future implementation plans
  in task files or working notes. Summarizing a proposal as "define the architecture" does
  not make task creation a product change.
- Updating tracking state, memory, author notes, agent instructions, skills, or task workflows.
- Verification transcripts, signoff, commits, or synchronization operations.

For an administrative-only task or errand, leave the changelog unchanged, including when
the Author says `close task` or `close errand`. For mixed work, log only the completed
product change. Do not log corrections to these administrative rules themselves.

Keep verification details in task files or linked evidence. Historical imported entries are
preserved as evidence even if they do not follow today's logging conventions.

## Local administration

Task tracking is local. No lifecycle operation creates, edits, closes, or synchronizes
GitHub issues or project items. Existing external references remain optional historical
links. External actions require an explicit request; do not recreate a sync obligation.

## Review routing

Use local `tracking-doc-review` in the current agent for tracking files. When code
and tracking change together, run local `code-review` on the code only. Updating
tracking records alone never triggers or restarts code review.
QA rules and verification commands remain owned by their repository files.
