---
name: code-review
description: Use for requested code reviews, audits, pre-commit critiques, and mandatory self-review of code before signoff. Exclude tracking files and non-code work. Spawn a separate coordinator to dispatch independent specialists and verifiers. Keep the review read-only.
---

# Code Review

The conversation agent spawns a separate review coordinator with `fork_turns: "none"`.
Give it the repository root, approved scope, review purpose, revision or snapshot,
verification results and known limits. Tell it to read `AGENTS.md` and this skill
and to start at **Coordinator instructions**.

```text
Conversation agent
└── Review coordinator
    ├── Correctness
    ├── Architecture and lean design
    ├── Code style and QA
    ├── Test quality
    ├── Human readability
    ├── Code documentation
    └── Independent verifiers (one fresh agent per atomic claim)
```

The conversation agent handles communication with the Author and any authorized fixes
after the review. It never takes over coordination or dispatches reviewers directly.
Use the same hierarchy for recovery and re-review.

## Coordinator instructions

Only the coordinator dispatches specialists and verifiers. They return results directly
to the coordinator and cannot delegate or verify their own findings.

The coordinator checks coverage, requests missing evidence, decides candidates from the
returned reports and sends the result to the conversation agent. It never reviews the
source material, runs technical checks or investigates claims itself.

## MML sources of truth

The Author sets the scope. This skill defines the review method, engineering
criteria, and evidence required for a decision. Repository guidance defines
language conventions, module responsibilities, approved contracts, test frameworks,
and verification tools. Apply that guidance to the paths under review. State any
mandatory repository constraint that limits a review step.

Specialists and verifiers read `AGENTS.md`, `context/coding-rules.md`,
`context/qa-rules-and-coding-style.md`, and `context/dev-tools.md` directly.
For compiler changes, include `docs/design/compiler-design.md`; for language
or ownership changes, also include `docs/language-reference.md` and
`docs/memory-model.md`. Load only directly relevant designs and task records.

## Dispatch the review

Use the Author's scope and supplied workstream context. Pin commits or mechanically
capture the staged and unstaged diffs and in-scope untracked contents for the agents.
Use revision or snapshot identifiers to check for drift before reporting. If the work
changes, ask specialists which evidence is affected and dispatch fresh reviews of
the affected scope before presenting results as current.

Launch all six **Mandatory specialists** as peers. Spawn each specialist and
verifier with `fork_turns: "none"`. Run them in parallel when capacity permits
and in waves otherwise. Reserve shared build access for one agent at a time.
Limited capacity never waives a check or changes the tree.

Give each specialist a self-contained packet containing:

- the repository root and exact diff or commit range under review;
- the workstream goal, approved scope, and relevant task file when one exists;
- the explicit purpose statement required by **Pass the review purpose to every agent** below;
- the paths to `AGENTS.md` and the applicable coding, QA, architecture, and
  language, memory-model, and target documentation;
- the exact verification commands run and their results;
- runtime observations, target/toolchain details, skipped checks, known limitations, and other
  technical evidence that is not available in the working tree;
- its assignment and the shared return requirements under **Mandatory specialists**;
- the full instructions from **Establish the review** through **Validate findings**.
  Tell the specialist to apply the shared rules and the sections relevant to its role.

For verifier packets follow **Verify every claim independently**. Tell specialists and
verifiers to read the supplied rules and technical sources directly, remain read-only,
coordinate build access, and return results to the coordinator. They must not read or
invoke this skill. Local skill discovery reads only names and descriptions.
Withhold conversation history, suspected findings, other agents' conclusions, proposed
fixes, and suggested verdicts. Supply only the claim needed for verification or the
confirmed finding needed for a fix re-review.

Give every packet a time budget and these process rules. Each compiler, test or
generated-program run has a hard time limit. A run that reaches its limit is stopped
and recorded with the limit; a hang needs no further waiting to count as evidence.
Before returning, an agent stops every process it started. Experiments stay within the
claim or assignment: an open-ended campaign, such as mutating code until time runs out,
needs a stated bound in the packet.

If a required agent remains unavailable, preserve completed results and report the
missing coverage as incomplete. The conversation agent asks the Author how to proceed.
The coordinator cannot fill a vacant specialist or verifier role.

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
review. If review remains blocked, follow the unavailable-agent rule above.

### Re-review a fix narrowly

The coordinator dispatches all six specialists again in fresh contexts and sends
each resulting claim to a fresh verifier. Limit the scope of each specialist packet to:

- the confirmed finding;
- the exact fix diff;
- the invariant, boundary, or concrete cost the fix must address;
- directly affected callers or callees;
- relevant regression tests and verification results.

Do not pass the earlier reviewer's broader reasoning, other candidates, the
parent's response, or a suggested verdict. Do not reopen unchanged parts of the
original review or search for unrelated findings. Broaden the scope only when
the fix itself changes a wider contract, and state why that wider scope is
necessary.

## Pass the review purpose to every agent

For compiler and memory-model reviews, include this statement verbatim in every
coordinator, specialist, claim-verification, recovery, and re-review packet:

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

When the Author clarifies the purpose, the conversation agent forwards the clarification
to the coordinator. The coordinator sends it to every active specialist and verifier,
includes it in future packets, and records it as a follow-up.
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
Follow the unavailable-agent rule if required coverage remains unavailable.
Stop unaffected work only for an explicit Author direction or a concrete dependency or
shared-resource conflict, and state that reason rather than attributing it to the flag.

Record manual cancellations separately from automated blocks: identify which agent
received the diagnostic, which agent was stopped, the stop instruction and tool result,
and the actual coordination reason. A sibling's flag is not evidence that the cancelled
agent was also blocked.

## Mandatory specialists

1. **Correctness:** trace changed behavior, failure paths, invariants, compiler and
   runtime contracts, and target effects. Check affected technical documentation
   against behavior.
2. **Architecture and lean design:** assess module responsibilities, type ownership,
   dependency direction, and the cost of abstractions. Follow **Review module boundaries**
   and **Justify type placement and module ownership**. Return the design assessment
   with evidence even when there are no findings.
3. **Code style and QA:** enforce the repository's Scala, functional-state, pattern-matching,
   shared-helper, comment, and spacing rules within the review scope. Check documentation
   coverage as well as comment accuracy against QA section 9 and its examples. Return the
   file and starting line of each in-scope comment block and docstring to the coordinator.
4. **Test quality:** inspect what fixtures and assertions prove, boundary and negative controls,
   diagnostic and identity assertions, and whether tests would detect the claimed regression.
   Distinguish semantic checks, IR validity, execution, sanitizers, and measurements.
5. **Human readability:** trace what an experienced, tired maintainer must reconstruct
   to follow the code. Apply **Review human readability** and **Documentation for a
   tired maintainer**. Missing explanations can be findings without a runtime defect.
6. **Code documentation:** evaluate every comment and docstring in the review scope
   individually against the QA and coding rules. Follow **Review code documentation comment
   by comment** below, including its humanizing pass. Check missing explanations using
   **Documentation for a tired maintainer** as well.

Each specialist returns its own candidates, coverage, evidence, and limitations.
For each candidate, supply the claim, category, criterion, file and line, supporting evidence,
material counterevidence, and smallest credible correction.
Explicitly state when there are no actionable findings. If a check does not apply,
inspect the scope and explain why. A formatter, linter, passing test suite, or another
specialist's review cannot replace an assigned check.

Return supported design and readability candidates even when the correction is minor.
Identify the extra work needed to understand, change, or verify the code. Group repeated
instances when the same claim and correction cover them. The coordinator sets priority.

## Establish the review

Review code as a demanding maintainer who values proof, small systems, and
code that reads like what it intends to do.

Be hard to please about the code and hard to convince about a finding. Do not
trade rigor for noise.

1. Read `AGENTS.md` and every instruction file that applies to the changed
   paths.
2. Review the exact scope and revision supplied in the packet. For a local review,
   the default scope is all staged, unstaged, and untracked code changes.
3. Read the approved task or design only when it is part of the current focus.
   Do not load unrelated backlog context.
4. Inspect the complete diff, then read enough callers, callees, types, tests,
   and compiler/runtime boundaries to understand the changed behavior.
5. Keep the review read-only. Do not edit, stage, commit, post comments, or
   change task state.
6. Keep tracking files out of the review diff. Use task scope and verification
   evidence as context only. Leave bookkeeping to `tracking-doc-review`.

## Review code documentation comment by comment

The code documentation reviewer reads section 9 of `context/qa-rules-and-coding-style.md`,
including its negative and positive examples, and **Comments and Documentation** in
`context/coding-rules.md`. Apply section 9's
[purpose, clarity, and evidence checks](../../context/qa-rules-and-coding-style.md#explain-the-declaration-before-its-special-cases)
to every nontrivial declaration in scope:

1. **Purpose:** Read the implementation first. Identify what the function does or the type
   represents. Then read the comment alongside its declaration. Can a reader understand
   that purpose from the declaration and comment alone?
2. **Clarity:** Identify nouns and actions whose meaning requires guessing. Ask concrete
   questions where relevant: "Which definitions?", "Removed from what?", "By which operation?",
   "What does this state enable?"
3. **Evidence:** Check each claim against the implementation and relevant callers. Flag
   wording that requires the reader to supply an explanation you learned from the code.

Flag descriptions of how other code uses a function, a type, or a function's result.
Allow caller context only for a specialized helper. To pass it, state which part of the
helper's behavior the reader could not understand without that context.

For each sentence, ask what the reader would lose by deleting it. If it implies that
something changes, survives, or could happen, identify the operation that makes that
possibility relevant here. Flag sentences that add no useful information or imply an
unsupported alternative, even when the literal claim is true.

Treat a failure of any check as a documentation finding candidate. Apply the same checks
to proposed replacements. Return candidates to the coordinator for independent verification.

Read each comment and docstring at the declaration or statement it documents. Apply the
[comment rules and examples](../../context/qa-rules-and-coding-style.md#9-comments) there.
Use the `humanizer` skill when available for the wording pass.

Return one compact entry to the coordinator for **every in-scope comment block and
docstring, including passes**. Give its file and starting line, the declaration or statement
it documents, what it explains, and a verdict (`pass`, `candidate`, or `incomplete`).
For each claim, cite the supporting code and explain why the reader needs that information
here. A count or a bare verdict cannot establish coverage.

For candidates, describe the reading problem and suggest a rewrite, relocation, or deletion.
For incomplete checks, identify the missing evidence. If there are no comments in scope,
say so explicitly. Always check for missing explanations under **Documentation for a tired
maintainer**. Keep the review read-only and limit wording suggestions to comments and docstrings.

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

### Correctness first

Find bugs that compile. Look for wrong state, wrong ordering, partial updates,
lost work, stale data, invalid assumptions, mismatched units, off-by-one
boundaries, and failures that appear successful.

Do not excuse a correctness problem because the code is attractive. Do not
invent a bug because the code is unfamiliar.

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

## Review module boundaries

Apply the [design criteria](../../context/qa-rules-and-coding-style.md#design-and-review-expectations).
For each changed boundary, identify the responsibility, invariant, dependency,
shared operation, or test that justifies it. Explain what would become harder to
change or verify if the boundary disappeared.

Look in both directions. A module may mix independently changing rules or expose
representation details to its callers. A pass-through interface, speculative
extension point, or module split may add navigation while leaving callers just
as coupled. Trace a concrete change through the affected modules to show the cost.
Propose the smallest boundary that addresses it.

Check each affected compiler phase's inputs, outputs, and invariants. Identify
where a phase has to know how another phase implements its work. Before proposing
an extraction, establish which uses should change together and verify that it
preserves evaluation order and error behavior.

### Justify type placement and module ownership

Apply [Names and Placement](../../context/qa-rules-and-coding-style.md#11-names-and-placement)
to every type introduced, moved, or changed in scope, including private types. The
architecture and lean design specialist identifies each type, its contract owner,
and the source evidence that justifies or challenges its file and module. Types
with the same owner and contract may share a rationale.

For each new or extended cross-module or cross-phase dependency, trace the relevant imports,
signatures, stored fields, or build dependencies. Identify which consumers would have to
change if the representation changed. For a challenged placement, show the cost introduced
or extended by the diff and the smallest correction that restores the boundary.

## Review human readability

Trace a changed operation from its call site. Can a reader see the transformation,
the order of effects, and where errors go? Apply the repository's
[vertical spacing rules](../../context/qa-rules-and-coding-style.md#10-vertical-spacing)
to the steps a reader needs to distinguish.

Look for a small, fluent vocabulary that moves boilerplate behind one honest name
while leaving the call site readable. Check for redundant branches, unnecessary
error forwarding, repeated state plumbing, dense combinator chains, and type
machinery that obscures a simple operation. Check whether names reveal what
intermediate values mean and which decisions belong together.

For each proposed simplification, identify what the reader must remember,
decode, or look up and how the change removes that work. A shorter expression
can demand more reasoning. Similar-looking code can express independent rules.
Neither line count nor personal preference establishes a finding.

### Documentation for a tired maintainer

Apply [section 9 and its examples](../../context/qa-rules-and-coding-style.md#9-comments)
across the approved scope. A whole-file review includes undocumented declarations and
private helpers. Identify any contract or decision a reader has to reconstruct from bodies
and callers. State what the missing explanation would let the reader understand at the
declaration. Verifiers assess that reading burden even when the implementation is correct.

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

The coordinator collects candidates from all six specialists and dispatches verification:

1. Split compound candidates into atomic claims that can each be confirmed or
   rejected on their own.
2. Spawn one new subagent for each claim with no inherited conversation
   history. Use `fork_turns: "none"`. Never give one verifier several claims.
3. Run verifiers in parallel when capacity permits and in waves otherwise.
   Preserve the one-agent-per-claim rule.
4. Give each verifier the repository root, exact review scope, the single
   claim, its category and criterion (the invariant, ownership boundary, or concrete
   cost at issue), changed lines, explicit purpose statement, and paths to the applicable
   rules and technical sources. Require it to read those sources directly.
5. Include **Disprove the actual claim** and all applicable execution constraints
   in the packet. For documentation and readability claims include section 9's
   purpose, clarity, and evidence checks.
6. Do not pass other findings, the reviewer's reasoning process, a confidence
   score, a desired verdict, or a proposed fix. Ask the verifier to try to
   disprove the claim before accepting it.
7. Keep verification read-only. Allow focused commands, tests, disassembly, or
   minimal experiments when they can settle the claim without changing the
   reviewed work.
8. Require the verifier's verdict and supporting evidence before deciding the claim.

### Disprove the actual claim

The verifier restates the exact claim and its criterion, attempts to disprove it,
and cites direct source or execution evidence. Explain how the evidence supports
a verdict of `confirmed`, `rejected`, or `unresolved`.

- For a behavioral claim, trace the relevant path and check whether the alleged
  outcome can occur under the stated conditions.
- For an architectural claim, trace ownership, dependency direction, and the cost
  of changing the representation. To reject a placement or coupling claim, show
  why the module owns the contract or why the alleged cost does not arise.
  Passing tests and nearby precedent alone cannot settle that question.
- For readability or documentation, assess the work required to understand the
  code at the point in question. Understanding it after tracing several callers
  may itself demonstrate the cost. A runtime failure is unnecessary.

### Check documentation coverage

The documentation reviewer judges accuracy, clarity and relevance. Even when there are
no findings, the coordinator matches the QA specialist's locations against the entries
and checks that each includes a verdict, supporting evidence and a reason for relevance.
If locations disagree, evidence is missing, or a check is incomplete, ask the relevant
specialist to resolve the gap. The review remains incomplete until all gaps are resolved.
Keep individual passing entries internal.

### Decide each candidate

The coordinator assembles a compact record from the specialist and verifier results
for every candidate, including proposed rejections. Include the exact claim and criterion,
reported source excerpts or execution evidence, material counterevidence, the verifier's
verdict, and the disposition with its reason. Check each record for relevance,
sufficiency, and consistency.

Approve a rejection only when the returned record establishes all three points:

1. The verifier evaluated the original claim against its stated criterion.
2. The evidence refutes the specific violation or cost. Correct execution alone
   cannot refute a design, readability, or maintenance concern.
3. The reasoning distinguishes pre-existing conditions from costs the change
   introduces, extends, or makes harder to remove.

An unsupported verdict, including an inadequate rejection, leaves the claim
unresolved. The coordinator asks the specialist or verifier for the specific
missing evidence. If needed, the coordinator dispatches a fresh verifier with
the exact claim, criterion, and sources. Withhold prior verdicts. Retry only
to resolve an evidence gap.

Report only independently confirmed findings whose disposition the coordinator
approves. Drop approved rejections. Withhold unresolved claims from the findings
and mark the affected check incomplete. A dispatch or a promise to investigate
does not count as a result.

## Report

Put findings first, ordered by severity. For each finding include:

- severity and confidence;
- a navigable link to the reviewed file and line;
- the violated invariant, concrete failure, or exact source of unnecessary
  cognitive or machine cost;
- the execution trace or evidence that establishes it;
- a concise correction direction.

State that each reported finding was independently verified. Base confidence on
the verifier's evidence.

Label proven bugs separately from design, readability, performance, and test
findings. Do not dilute material issues with taste-only nitpicks.

Include confirmed in-scope design and readability findings even when correction is low priority.
If several instances appear under one finding, identify the record that covers them.
Distinguish confidence from priority.

Report the correctness specialist's assessment of behavior and invariants separately
from the architecture and lean design specialist's assessment of type placement,
boundaries, abstractions, and dependencies. Ground each in the evidence returned.
For each of the six specialists, report completion, result, coverage, and evidence
limits. Identify missing specialist or verification results explicitly. Never
present partial coverage as a clean review.

If coverage is complete and no actionable findings remain, say so explicitly. State residual risks,
verification gaps, and which conclusions still depend on target execution or
measurement.
