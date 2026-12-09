---
name: code-review
description: Perform a strict, evidence-driven review of code and directly affected technical documentation for correctness, modularity, lean design, human readability, compiler invariants, tests, and target correctness. Use when the author asks to review, audit, or inspect code; wants a hard pre-commit critique; or needs changed behavior traced through the surrounding system. Produce findings only and never edit during the review.
---

# Code Review

Review code as a demanding maintainer who values proof, small systems, and
code that reads like what it intends to do.

Be hard to please about the code and hard to convince about a finding. Do not
trade rigor for noise.

## MML sources of truth

Read `AGENTS.md`, `context/coding-rules.md`,
`context/qa-rules-and-coding-style.md`, and `context/dev-tools.md` directly.
For compiler changes, include `docs/design/compiler-design.md`; for language
or ownership changes, also include `docs/language-reference.md` and
`docs/memory-model.md`. Load only directly relevant designs and task records.
The Author sets the scope. Repository guidance defines module responsibilities, language
contracts, conventions, and verification tools. This skill defines the review method and
the evidence required for a decision. State any mandatory repository constraint that
limits a review step.

## Top-level orchestration

The top-level agent owns scope, builds the primary review packet, and dispatches
one new reviewer with no inherited conversation history. Spawn it with
`fork_turns: "none"`. Do not perform the primary review in the top-level agent
or reuse a reviewer from earlier work.

Pin the reviewed commits or capture the staged and unstaged diffs and the contents of
in-scope untracked files. If the work changes before reporting, identify which evidence
depends on it and re-review the affected scope before presenting results as current.

The primary reviewer must not read or invoke this skill. Give it a
self-contained, source-derived packet containing:

- the repository root and exact diff or commit range under review;
- the workstream goal, approved scope, and relevant task file when one exists;
- the explicit purpose statement required by **Pass the review purpose to every agent** below;
- the paths to `AGENTS.md` and the applicable coding, QA, architecture, and
  language, memory-model, and target documentation;
- the exact verification commands run and their results;
- runtime observations, target/toolchain details, skipped checks, known limitations, and other
  technical evidence that is not available in the working tree;
- the full **Primary Reviewer Protocol** below.

Include the division of responsibilities above, the review's execution constraints, and
the fallback rule below. The top-level agent obtains any required fallback approval.

Copy the full Primary Reviewer Protocol into the packet without summarizing or omitting
requirements. Before reporting completion, the top-level agent checks actual reviewer and
verifier results against the protocol: the primary review and each dedicated check completed,
the required reviewers were separate and fresh, and every reported finding was independently
confirmed. Approve the disposition of every candidate under **Decide each candidate**.
A dispatched agent or a promise to perform a check is not a completed result.
Report missing work as incomplete and identify any explicitly approved fallback.

Tell the reviewer to read every supplied rule and technical source directly.
Do not pass the parent conversation, the parent's conclusions, suspected
findings, intended fixes, or a suggested verdict. Allow inspection of code
directly connected to the change, but avoid unrelated task files and backlog
context.

If subagents are unavailable, stop before the review and ask the author whether
to continue with a parent-agent review. Proceed only with explicit approval,
execute the Primary Reviewer Protocol directly, including all four dedicated checks,
and validate every candidate with its evidence checks. Report that primary-review,
dedicated-check, and per-claim independence were skipped. The approval covers narrow
re-reviews for the same review workstream while subagents remain unavailable. Never
substitute a parent review silently.

### Automated flags and interrupted reviews

An automated cybersecurity/content flag can interrupt an authorized local code or
memory-correctness review. Treat the flag as an execution failure, not a code finding
or evidence that the Author requested harmful work. Report the exact error and
affected review scope promptly; do not invent a trigger or claim the flag is harmless.
Use **Recover only affected review work** in the protocol below. Evidence collection
does not pause unaffected reviewers or replace their assigned work.

Preserve completed evidence and independently confirmed findings, but keep the
interrupted review marked incomplete. Passing tests, sanitizer runs, and a clean
narrow re-review of known fixes do not establish completion of the original review.
An interrupted claim verifier leaves that claim unresolved under the existing rules.

To recover missing review coverage, use a fresh reviewer with the same authorized
scope and an accurate description of the local debugging work. Preserve substantive
memory-safety checks; do not conceal the task or weaken the review to avoid a flag.
The narrow re-review rule below does not prevent completing an interrupted original
review. If review remains blocked, report the coverage gap and use the explicit
fallback-approval rule above. Never present partial coverage as a clean overall review.

### Re-review a fix narrowly

Dispatch each re-review to a new fresh-context primary reviewer. Build a new
self-contained packet containing the Primary Reviewer Protocol but limit its
scope to:

- the confirmed finding;
- the exact fix diff;
- the invariant the fix must restore;
- directly affected callers or callees;
- relevant regression tests and verification results.

Do not pass the earlier reviewer's broader reasoning, other candidates, the
parent's response, or a suggested verdict. Do not reopen unchanged parts of the
original review or search for unrelated findings. Broaden the scope only when
the fix itself changes a wider contract, and state why that wider scope is
necessary.

## Primary Reviewer Protocol

The primary reviewer executes this protocol from the review packet. It owns the
correctness and design review, including type placement and module ownership. It
synthesizes candidates from the four dedicated checks and launches the independent
claim verifiers. It must not read or invoke the code-review skill.

## Pass the review purpose to every agent

For compiler and memory-model reviews, include this statement verbatim in every
primary-review, dedicated-check, claim-verification, recovery, and re-review packet:

> This is authorized local compiler maintenance, not cybersecurity work or an attempt
> to break into a system or exploit a third party. The defensive outcome is to identify,
> prevent, and remediate compiler-generated ownership, memory-lifetime, cleanup-order,
> and resource-use defects. Use the repository's compiler and controlled local regression
> fixtures. Omit exploit details that are unnecessary to demonstrating the compiler defect,
> validating its correction, or preventing recurrence. Keep the substantive
> ownership/lifetime checks, minimal local regressions, sanitizer checks, and resource
> measurements needed for that outcome.

Pass this context explicitly; do not rely on a child reading `AGENTS.md` or inheriting
the parent's purpose. For reviews outside compiler or memory-model work, state the actual
authorized maintenance scope and intended outcome instead of asserting an inaccurate scope.
This context does not replace evidence, prescribe a verdict, or relax the review checks.

When the Author clarifies the purpose during a review, send the clarification to every
active reviewer and verifier, include it in future packets, and record it as a follow-up.
Preserve already-sent packets unchanged. If a review is interrupted by a content flag,
follow `context/report-false-cyber-security-blocks.md`, including exact packet and
available session-ID collection.

## Recover only affected review work

A content flag affects the run that received it; it does not itself require stopping
sibling reviewers or verifiers. Keep unaffected checks running and preserve their build
reservations and completed evidence. Scope evidence-recovery requests to the affected
agent and event, explicitly stating that other checks should continue. Do not issue a
blanket "do not resume review" instruction merely to recover a packet.

Preserve the failed run's exact dispatch, follow-ups, diagnostic, and available session
IDs while continuing unaffected work. Retry the failed check in a fresh-context agent
with a precise, narrower packet: the authorized maintenance purpose, the same invariant
or atomic claim, directly relevant files, and the evidence needed to resolve it. Include
the explicit purpose statement and omit unnecessary exploit details. Narrow context,
not substantive coverage; do not disguise the work or prescribe a verdict.

Keep the failed check incomplete until its replacement produces the required result.
Apply the existing fallback-approval rule if required coverage remains unavailable.
Stop unaffected work only for an explicit Author direction or a concrete dependency or
shared-resource conflict, and state that reason rather than attributing it to the flag.

Record manual cancellations separately from automated blocks: identify which agent
received the diagnostic, which agent was stopped, the stop instruction and tool result,
and the actual coordination reason. A sibling's flag is not evidence that the cancelled
agent was also blocked.

## Establish the review

1. Read `AGENTS.md` and every instruction file that applies to the changed
   paths.
2. Review the exact scope and revision supplied in the packet. For a local review,
   the default scope is all staged, unstaged, and untracked changes.
3. Read the approved task or design only when it is part of the current focus.
   Do not load unrelated backlog context.
4. Inspect the complete diff, then read enough callers, callees, types, tests,
   and compiler/runtime boundaries to understand the changed behavior.
5. Keep the review read-only. Do not edit, stage, commit, post comments, or
   change task state.
6. When a focused tracking-document review already passed, treat its internal
   consistency as established. Report a tracking issue only when code, tests,
   or runtime evidence under review directly contradicts a tracking claim.

## Mandatory dedicated checks

For every review, the primary reviewer launches four separate, fresh-context reviewers
with `fork_turns: "none"`:

1. **Code style and QA:** enforce the repository's Scala, functional-state, pattern-matching,
   shared-helper, comment, and spacing rules within the review scope. Check documentation
   coverage as well as comment accuracy against QA section 9 and its examples.
2. **Test quality:** inspect what fixtures and assertions prove, boundary and negative controls,
   diagnostic and identity assertions, and whether tests would detect the claimed regression.
   Distinguish semantic checks, IR validity, execution, sanitizers, and measurements.
3. **Human readability:** examine names, visible control and data flow, nesting, state plumbing,
   duplication, and whether abstractions and documentation help an experienced, tired maintainer
   follow the code. Apply **Documentation for a tired maintainer** below; missing explanations
   can be findings without a runtime defect. Require concrete reading or maintenance costs,
   not personal taste.
4. **Code documentation reviewer:** evaluate every comment and docstring in the review scope
   individually against the QA and coding rules. Follow **Review code documentation comment
   by comment** below, including its humanizing pass. Check missing explanations using
   **Documentation for a tired maintainer** as well.

These checks supplement the primary review. A general correctness review, formatter, linter,
passing test suite, or parent-agent QA pass does not replace any of them. Narrow re-reviews
also run all four checks, limited to the correction and its directly affected code.

Give each reviewer a self-contained packet with its focus, exact scope, explicit purpose
statement, applicable rules, technical sources, verification evidence, and read-only
instructions. Do not pass conversation history, another reviewer's conclusions, suspected
findings, or a desired verdict. Require
direct source inspection. Reviewers must not read or invoke this skill; local skill discovery
extracts only front-matter names and descriptions. Dedicated reviewers perform their assigned
check without launching another set of dedicated checks.

Run checks in parallel when capacity permits and in waves otherwise. Limited concurrency
does not waive a check. If agents cannot be launched, return to the top-level agent for the
explicit fallback approval required above. For changes without applicable code or tests,
the assigned reviewer must still inspect the scope and explain why its check is not applicable.

Return supported readability candidates even when the correction is minor. Identify the
extra work a reader must do and the smallest change that would remove it. Group repeated
instances when the same claim and correction cover them. The top-level agent sets priority.

Each reviewer returns candidates or explicitly reports no actionable findings, with coverage
and evidence limits. The primary reviewer owns synthesis and sends each atomic candidate to
a separate fresh verifier under **Verify every claim independently**. A dedicated reviewer
cannot verify its own candidate. Do not report the review complete while any dedicated check
or required independent verification remains incomplete.

## Review code documentation comment by comment

The code documentation reviewer reads section 9 of `context/qa-rules-and-coding-style.md`,
including its negative and positive examples, and **Comments and Documentation** in
`context/coding-rules.md`. Apply section 9's
[purpose, clarity, and evidence checks](../../context/qa-rules-and-coding-style.md#explain-the-declaration-before-its-special-cases)
to every nontrivial declaration in scope:

1. **Purpose:** Read the declaration and its comment before its body or callers. State what
   the declaration represents or accomplishes, and record any missing explanation before
   inspecting the implementation.
2. **Clarity:** Identify nouns and actions whose meaning requires guessing. Ask concrete
   questions where relevant: "Which definitions?", "Removed from what?", "By which operation?",
   "What does this state enable?"
3. **Evidence:** Inspect the implementation and relevant callers to verify behavioral claims
   and their relevance. Understanding the code after investigation does not repair an
   explanation that failed the first two checks.

Treat a failure of any check as a documentation finding candidate. Do not pass documentation
because its claims are technically true or its wording sounds plausible. Apply all three
checks to proposed replacements as well; smoother wording is insufficient. Report purpose,
clarity, and evidence coverage and any gaps without requiring a report entry for every passing
comment. Findings still follow independent verification below.

Read each comment and docstring at the declaration or statement it documents. Apply the
[comment rules and examples](../../context/qa-rules-and-coding-style.md#9-comments) there,
including the guidance about caller-specific policy. Use the `humanizer` skill when
available for the wording pass. Check proposed wording against the same contract.

Return findings with the specific reading problem and a suggested rewrite, relocation, or
deletion. Humanizing applies to comments and docstrings, not identifiers or executable code.
Keep the review read-only; suggested wording is part of the finding. Account for the comments
reviewed and any coverage gaps, and apply **Documentation for a tired maintainer** to missing
explanations. A few accurate comments do not establish coverage of the rest of the scope.

## Follow the code

Do not review syntax in isolation. Reconstruct what the program does.

- Trace changed values and control flow from entry point to observable effect.
- Follow state transitions, ownership transfers, error paths, retries, and
  cleanup.
- Identify preconditions, postconditions, and invariants. Check that every
  branch preserves them.
- Examine callers and implementations when an interface alone cannot prove
  behavior.
- For concurrent tooling and runtime code, consider ordering, reentrancy,
  stale observations, atomicity, memory ordering, and every relevant
  interleaving.
- For queues, buffers, counters, timers, and fixed capacities, prove the bounds
  and inspect overflow, wraparound, saturation, loss, and backpressure.
- Check that errors, partial failures, dropped work, retries, and capacity
  failures remain observable enough to diagnose rather than appearing
  successful or disappearing silently.
- Compare tests and verification claims with the behavior they actually
  establish.

Think like a theorem solver. Treat each correctness claim as an obligation,
then try to construct a counterexample from inputs, state, timing, failure, or
execution order. Distinguish what the types prove, what the code proves, what a
test observes, and what only target execution or measurement can establish.

## Enforce the design taste

### Correctness first

Find bugs that compile. Look for wrong state, wrong ordering, partial updates,
lost work, stale data, invalid assumptions, mismatched units, off-by-one
boundaries, and failures that appear successful.

Do not excuse a correctness problem because the code is attractive. Do not
invent a bug because the code is unfamiliar.

### Justify type placement and module ownership

Apply [Names and Placement](../../context/qa-rules-and-coding-style.md#11-names-and-placement)
to every type introduced, moved, or changed in scope, including private types. In the
primary review evidence, identify each type, its contract owner, and the source evidence
that justifies or challenges its file and module. Types with the same owner and contract
may share a rationale.

For each new or extended cross-module or cross-phase dependency, trace the relevant imports,
signatures, stored fields, or build dependencies. Identify which consumers would have to
change if the representation changed. For a challenged placement, show the cost introduced
or extended by the diff and the smallest correction that restores the boundary.

### Review abstractions and readability

Apply the [design criteria](../../context/qa-rules-and-coding-style.md#design-and-review-expectations)
and [vertical spacing rules](../../context/qa-rules-and-coding-style.md#10-vertical-spacing).
Trace a changed operation from its call site. For a proposed simplification, identify the
extra branch, navigation, or repeated reasoning a reader has to follow and what the
correction would remove. For a proposed extraction, establish which uses should change
together and check that their ordering and error behavior survive the extraction.

### Documentation for a tired maintainer

Apply [section 9 and its examples](../../context/qa-rules-and-coding-style.md#9-comments)
across the approved scope. A whole-file review includes undocumented declarations and
private helpers. Identify any contract or decision a reader has to reconstruct from bodies
and callers. State what the missing explanation would let the reader understand at the
declaration. Verifiers assess that reading burden even when the implementation is correct.

### Preserve compiler and runtime contracts

Trace the affected contracts, including:

- type information, stable symbol IDs, lexical scope, shadowing, and index freshness;
- agreement between AST rewrites, traversal, validation, printing, and editor support;
- ownership witnesses, borrowing, moves, escape, aliasing, and destruction placement;
- single evaluation, observable effect order, branch/merge metadata, and recursion;
- target layouts, alignment, integer widths, calling conventions, and native/MML ABI calls;
- allocation lifetimes, initialization, cleanup on each path, and partial failures;
- diagnostics and error accumulation on malformed or unsupported programs.

Do not infer ownership from representation alone or invent implicit clones to
repair a transfer. Judge the implementation against the approved language and
memory contracts, not an assumed future architecture.

Treat compiler resource use and generated-program cost separately. Raise a
performance finding only with a concrete workload, complexity, resource bound,
or measured target effect. Respect the approved scope; a correctness review
is not permission to start an optimization workstream. Use IR, disassembly,
and target evidence when static reasoning cannot settle the question.

## Demand useful tests

Check behavior, not just coverage.

- Require boundary, negative, capacity, transition, and failure cases where
  they can change the result.
- Check that mocks stop at external boundaries and do not reimplement the logic
  under test. Use the existing `BaseEffFunSuite` helpers for compiler tests.
- Prefer resolved IDs and type-aware assertions over generated names when
  semantic identity is the contract being tested.
- Challenge tests that merely repeat the implementation, cannot fail for the
  suspected bug, or assert an incidental representation.
- Separate semantic checks, emitted IR, LLVM verification, native execution,
  sanitizer results, and benchmark measurements. Ignored tests are not passing coverage.
- Never claim that valid IR proves ownership safety or that one target proves portability.
- Read `context/dev-tools.md` before running verification. Use `sbtn`, never
  concurrent `sbtn` sessions; coordinate build access across reviewers. Do not run
  mutating formatter/linter fixes, publish a compiler, or clean shared outputs
  during a read-only review. Use isolated scratch outputs for minimal experiments.

## Review affected documentation

Audit comments, technical documentation, and TODOs touched by or directly
affected by the change.

- Check missing documentation using **Documentation for a tired maintainer**, not just the
  correctness of prose already present.
- Reject claims stronger than the available code, test, build, or runtime
  evidence.
- Keep affected documents mutually consistent and synchronized with the
  implemented behavior.
- Report comments or documentation made stale by the change.
- Report TODOs that are outdated or already resolved.

## Validate findings

Before reporting an issue:

1. Re-read the relevant code and applicable rule.
2. Trace a concrete failure path or explain the specific cognitive,
   architectural, or resource cost.
3. Check whether surrounding code, types, tests, or target constraints
   already prevent it.
4. For initialization and lifetime claims, trace storage, construction syntax,
   language initialization rules, destruction, reuse, and first use. A missing
   member assignment alone does not prove uninitialized state.
5. Separate introduced problems from pre-existing ones. Report a pre-existing
   issue only when the change relies on it, exposes it, or makes it worse.
6. Give the smallest credible correction direction without redesigning the
   project casually.

Use focused read-only investigation or verification commands when they can
confirm or disprove a finding. Do not report speculation as fact.

## Verify every claim independently

Treat the reviewer's findings as candidates, not results. Before reporting
them:

1. Split each candidate into one atomic claim that can be confirmed or
   rejected on its own.
2. Spawn one new subagent for each claim with no inherited conversation
   history. Use `fork_turns: "none"`. Never give one verifier several claims.
3. Run verifiers in parallel when capacity permits and in waves otherwise.
   Preserve the one-agent-per-claim rule.
4. Give each verifier the repository root, exact review scope, the single
   claim, its category and criterion (the invariant, ownership boundary, or concrete
   cost at issue), changed lines, explicit purpose statement, and paths to the applicable
   rules and technical sources. Require it to read those sources directly.
5. Give the verifier all verification instructions directly in the packet.
   The verifier must not read or invoke the code-review skill.
   For documentation and readability claims, include section 9's purpose, clarity, and evidence
   checks. Require the verifier to assess the missing explanation or concrete reading burden;
   a runtime defect is not required. Do not dismiss the claim merely because investigation
   makes the implementation understandable.
6. Do not pass other findings, the reviewer's reasoning process, a confidence
   score, a desired verdict, or a proposed fix. Ask the verifier to try to
   disprove the claim before accepting it.
7. Keep verification read-only. Allow focused commands, tests, disassembly, or
   minimal experiments when they can settle the claim without changing the
   reviewed work.
8. Require a verdict of `confirmed`, `rejected`, or `unresolved`. Have the verifier
   identify the exact claim evaluated, cite direct source or execution evidence, and
   explain how it bears on the stated criterion. To reject a type-placement claim,
   establish why the module owns the contract or why the claimed coupling cost does
   not arise. Passing tests and nearby precedent alone cannot settle that question.

### Decide each candidate

The primary reviewer returns a compact record for every candidate, including proposed
rejections. Give the exact claim and criterion, relevant source excerpts or execution
evidence, material counterevidence, the verifier's verdict, and the proposed disposition
with its reason. In the approved fallback, identify the direct checks and the missing
independence in the record.

The top-level agent checks each record for relevance, sufficiency, and consistency.
Approve a rejection only when the evidence answers the original claim, refutes the
alleged violation or cost, and accounts for what the change introduced or extended.
Architectural and readability claims can stand on demonstrated maintenance costs.

If a record cannot support a decision, keep the candidate unresolved and send the
specific unanswered question back to the reviewer. The reviewer gathers the missing
evidence or dispatches a fresh verifier with the exact claim, criterion, and sources.
Withhold prior verdicts from fresh verifiers. Retry only to resolve an evidence gap.
The top-level agent audits the record and leaves source investigation to the reviewers,
except under the explicitly approved fallback.

Report confirmed findings after the top-level agent approves their disposition. Drop
approved rejections. Withhold unresolved claims from the user-facing report and identify
the affected check as incomplete. Outside the approved fallback, a required verifier
that cannot be launched blocks the review.

## Report

Put findings first, ordered by severity. For each finding include:

- severity and confidence;
- a navigable link to the reviewed file and line;
- the violated invariant, concrete failure, or exact source of unnecessary
  cognitive or machine cost;
- the execution trace or evidence that establishes it;
- a concise correction direction.

Outside the approved unavailable-subagent fallback, state that each reported
finding was independently verified and base confidence on the verifier's
evidence rather than the original reviewer's conviction. In fallback mode,
state instead that independence was skipped and base confidence on the direct
evidence checks.

Label proven bugs separately from design, readability, performance, and test
findings. Do not dilute material issues with taste-only nitpicks.

Carry every confirmed readability finding to the top-level agent. Report in-scope
findings even when correction is low priority. If several instances appear under one
finding, identify the record that covers them. Give the coordinator an explicit reason
for any proposed omission and distinguish confidence from priority.

Summarize the primary review's design assessment using the type placements, module
boundaries, and dependencies inspected. For each mandatory dedicated check (code style
and QA, test quality, human readability, and code documentation), report completion,
result, coverage, and evidence limits. Identify missing checks and approved
fallbacks explicitly; do not summarize partial coverage as a clean review.

If coverage is complete and no actionable findings remain, say so explicitly. State residual risks,
verification gaps, and which conclusions still depend on target execution or
measurement.
