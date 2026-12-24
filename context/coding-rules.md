# MML Tech Context

## General Rules

### Scala Language
- **Version**: Scala 3 with strict `-new-syntax` and significant indentation (no braces)
- **Max line length**: 100 characters
- **Control flow**: Use `if-then-else` syntax, not `if ()`
- **Functions**: Use top-level functions when possible; avoid unnecessary objects
- **Package objects**: Do not use deprecated package object syntax

### Reading code

* No approval needed to read code/docs, research, or prepare a plan.

### Discoveries during work

Report risks and bugs as you discover them, including those outside the task's scope.
Explain the evidence and impact, distinguishing confirmed bugs from suspected problems.
Leave out-of-scope repairs and follow-up task decisions to the Author.

### Testing
- **Framework**: Use `munit.CatsEffectSuite` with `BaseEffFunSuite` helpers
- **Test methods**: Use `*Failed` or `*notFailed` helper methods defined in `BaseEffFunSuite`
- **Test organization**: Follow existing patterns in the test suite
- **Always use existing tools** defined in the `BaseEffFunSuite` base class.


### Comments and Documentation
- **Purpose**: Comment complex logic, use doc-comments for public API
- **Content**: Comments should ONLY describe functionality, not implementation mechanics
- **Avoid**: Do not leave comments like "removed this, fixed that"

### Code Quality
- **Formatting**: Follow `.scalafmt.conf` settings; run `sbtn scalafmtAll` before finishing
- **Spacing**: Use deliberate blank lines at block boundaries and between logical steps;
  follow [Vertical Spacing](qa-rules-and-coding-style.md#10-vertical-spacing).
- **Linting**: Run `sbtn "scalafixAll"` and manually fix all issues that scalafix can't fix, see next.
- **Warnings**: Do not tolerate compiler warnings; fix them all.
- **Exhaustivity**: Fix exhaustivity errors; the compiler knows better than you.
- **QA Rules**: Follow the guidelines in `context/qa-rules-and-coding-style.md`, no excuses.
  - do not handoff code for review BEFORE you go through them, and enforce them.

### Do not use sbt, use sbtn

  * sbtn has a faster startup time, since it keeps a hot instance in the background.
  * non negotiable
  * do not run multiple `sbtn` commands in parallel. The thin client/server socket is
    single-session in practice, and concurrent invocations collide or fail with connection
    errors.
  * if multiple sbt tasks are needed, batch them into one `sbtn "clean;compile;test"` command
    or run separate `sbtn` commands sequentially.
  * if sbtn gets stuck `sbtn shutdown`

### Running the Compiler

- **Prefer running via sbtn while developing**
- **Compile and run**: `sbtn "run run <file>"` compiles AND runs the program in one step.
- **Compile only**: `sbtn "run <file>"` (or `mmlc <file>` after publishing).
- **Never deploy** the compiler (mmlcPublishLocal) without testing it works via sbtn.

### Publishing the Compiler Artifact

The compiler needs to be installed before it's used if changes were made.

- **Publish fat jar**: `sbtn mmlcPublishLocal`
- **After publishing**: `mmlc run <file>` or `mmlc <file>` from anywhere.
- Publish at every intermediate compiler stage before handing it over for review. Run the
  required smoke checks first, then verify the stage's sample with installed `mmlc`.

### Before closing - Post Task Chores

Run these checks for compiler changes without waiting for confirmation. The
[handoff requirements](#workstream-handoff) describe which checks apply to other work.

- Enforce QA rules and style guidelines.
  - Non negotiable.

- **Fast sanity check first (mandatory)**:
  - Before publishing the compiler or running expensive verification (benchmarks, full memory harness),
    run `./tests/smoke/run.sh all` from the repository root.
  - The harness uses `sbtn` sequentially on the copies in `tests/smoke/`.
    It compiles and runs `hola`, `quicksort`, `astar2`, `partial-fac1`, and `nested-tco`;
    `style-guide`, `lambda-factorial`, and `raytracer3_p6` are compile-only checks.
    Do not run another `sbtn` command concurrently with the harness.

- **Validate**: Run the *full* test suite

- **ABI changes require Linux container verification**:
  - Run the affected ABI and C interoperability tests in both `mml-linux-arm64` and
    `mml-linux-amd64`, in addition to host verification. Execute fixtures inside each
    container; cross-compilation alone does not satisfy this gate.
  - Use the existing compiler APIs and toolchain command runner for fixtures. Do not add
    separate subprocess machinery for Clang.
  - Run the container checks sequentially, with no concurrent host or container `sbtn`
    commands. See [Linux builder instructions](../packaging/docker/Readme.md) for setup.
  - Record each container's architecture, toolchain, commands, and results. Distinguish
    native execution, emulated execution, and cross-compilation. Report an unavailable or
    failing container check as an unmet gate; do not silently omit it or claim it passed.

- **Publish the compiler** with `sbtn mmlcPublishLocal` before running benchmarks or the memory
    harness, since both use `mmlc`.

- **Run benchmarks**:
  - after publishing the compiler:
  - run `make -C benchmark clean`
  - run `make -C benchmark mml`

- **Run memory tests** (when changes touch memory management / ownership / lambdas):
  - `./tests/mem/run.sh all`
  - All tests must pass ASan+LSan checks

- **If a command session stalls during post-task verification**:
  - Kill the stalled session/process and rerun the same verification command once.
  - If the retry also fails or stalls, explicitly report it as a verification failure and ask the Author
    to run it locally.
  - Prefer killing and retrying over waiting indefinitely on a stuck shell interaction.

- Do a QA enforcement pass before handing over the task.
  Use local `post-chores`, which routes to `qa-enforcer` and the independent `code-review`.

## Workstream handoff

Run local `post-chores` without waiting for confirmation before every code handoff,
including intermediate checkpoints, and before closing any workstream.
Include outstanding risks and bugs in the handoff. Before closure, follow the
[acknowledgment rule](task-tracking-rules.md#risks-and-bugs-before-closure).
If any finding lacks the Author's acknowledgment, list it and end the turn with the work open.
For self-review, run the local `code-review` skill on the complete code change and require
a clean result. Passing checks and a focused `tracking-doc-review` cannot replace it.

Keep tracking files out of code review. Use local `tracking-doc-review` for them.
Non-code changes require only the relevant checks.
Match verification to the change. Run the compiler gates above for compiler changes,
check consistency, links and diffs for documentation and context, and exercise changed
behavior for samples and tooling. Use local `code-review` for requested independent reviews.
Do not claim a required check passed if it failed, was ignored, or could not run.

### Required code tour

For a code handoff, include a code tour before requesting approval. Cover source and test
code only. Its purpose is to explain the changes so the Author can understand and assess
them without reconstructing the explanation from the linked files.

- Do not include documentation, task files, working memory, changelogs, signoff records,
  instructions, or commit bookkeeping in the code tour.
- Do not repeat a code tour already delivered for the same changes. A subsequent
  close or commit request needs only a concise report of completion, the commit hash,
  verification status, working-tree status, push status, and any remaining work.
- If code changes follow the tour, explain only those new code changes.
- Non-code changes need a brief description of the result, not a file-by-file tour or
  copyable path blocks, unless the Author explicitly requests a walkthrough.

When a tour is required:

- Start with the problem being addressed and what the changes accomplish.
- Explain the old behavior, the new behavior, why the change is needed, and how the code
  produces the new behavior. Describe how the changed pieces work together and what the
  tests establish. Include relevant tradeoffs or limitations.
- Build the explanation in a logical order, with each part supplying context for the next.
  Give a matching code reading order, but do not substitute "look here, then here" for
  explaining the changes.
- Link to the relevant files with current line numbers as evidence for the explanation.
  Cover code changes, including moves and deletions; a file list or diff summary alone
  is not a tour.
- Alongside each clickable link, provide the repository-relative `path:line` in a fenced
  plain-text code block, with only the reference inside. It must copy directly without
  list numbers, bold markers, link markup, or explanatory text that the Author must remove.
- Write in plain language. Define technical terms, abbreviations, and referenced components
  within the tour before relying on them. Do not assume knowledge of the implementation,
  prior conversations, or unexplained references. Links supplement the explanation; they
  do not replace it.

When a tour is required, approval is denied if it is missing, too jargon-heavy, assumes
unstated knowledge, or introduces references that it does not explain within the tour itself.

## Git usage

- **Read Only** Freely use git to read history or fetching previous versions. No approval needed.
- **Commits** are authorized by an explicit commit request or by `close task`,
  `close subtask`, or `close errand`. Follow
  `context/task-tracking-rules.md`.
  Push only when requested; closing does not authorize remote publication.
- Feature or long lived *branches to be named* `dev/<task-name>`.
- Use Git Town for the branch lifecycle: `git town hack <name>` creates a feature branch
  and `git town sync` syncs/publishes. Do not use raw branch-creation or merge commands
  instead. Verify the intended parent before changing branch configuration.
- **Ship means ship the entire current branch.** Include all commits regardless of who
  wrote them or which task they belong to. If there is a genuine concern about scope,
  ask the Author and wait for an explicit answer before proceeding. Silence is never
  approval. Do not select a subset of commits or create a separate delivery branch
  unless the Author explicitly requests it.
- Default to squash merges for authorized branch delivery, including stacked feature branches
  and branches developed in worktrees. Keep the receiving branch's history linear, with one
  squash commit per shipped branch.
- Sync feature branches by rebasing with Git Town's `rebase` feature sync strategy.
  Do not merge parent branches into feature branches.
- Use `git town ship --strategy squash-merge` for authorized delivery; add `--to-parent`
  when delivering into a feature parent. Do not use `git town combine` or preserve the
  branch's individual commits unless the Author explicitly requests it. Closing a task
  does not authorize shipping or pushing.
- Worktrees follow the same squash workflow. Before shipping, check whether the destination
  branch is checked out in another worktree and resolve that checkout conflict without
  disturbing unrelated work. Do not use an ordinary merge to bypass a worktree restriction.
- For authorized `ship` operations in agent sessions, use
  `git town ship --strategy squash-merge --non-interactive` with
  `--message "<ship commit message>"` to avoid an editor wait.
  `--message-file <path>` is also available for a prepared message.
- Branch creation can also sync or publish with this repo's configuration. Check the intended
  parent and remote effects before running it. Task approval alone does not authorize a push,
  merge, or publication. Use the installed command's help to select appropriate options.
- **Never revert changes** without explicit approval.
- **Outside changes** If changes appear that you did not make, it was probably the Author, so ask before reverting.

## General rules and recommendations

- Always read relevant code and documentation before starting a new task or answering questions.
- Prefer running the full test suite, since it runs reasonably fast.
  - Use targeted testing only when working on a specific test
