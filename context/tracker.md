# Tracker

Read [task-tracking-rules.md](task-tracking-rules.md) before changing task state.
This is the Author's active and near-term focus. The backlog lives in [tasks/](tasks/).
Tasks and their open subitems are listed in priority order: first listed means first priority.

## Global

### Maxim

As a general rule, we want to FIX things not PATCH bugs;
  we are building a compiler from scratch, we have no clients or users 
  and we want to deliver a clean, easy to understand high quality code base.

Narrow fixes that do not address the underlying problem are to be shunned.

### Future task candidates

- Accept a value that is an array element in one branch and new in the other, as in
  `let y = if b then xs.[0]; else int_to_str 1;;`. It needs a record of what the value owns in
  each branch. Do it after the function summaries of the borrow analysis. See open finding 19
  of [Intrinsic arrays](tasks/intrinsic-arrays.md#open-findings).

## Active Tasks

### Intrinsic arrays

- **Tracker:** [Intrinsic arrays](tasks/intrinsic-arrays.md)
- **Status:** in_progress
- **Current focus:** Verification and signoff of the remaining steps. The function summaries of the
  borrow analysis are finished. Storage placement follows separately.


### Library output

Not tracked. Needs a spec and task.

Revisit removing native library output from the compiler. Supporting native libraries
requires a way to describe export tables, including ownership contracts for callbacks.
Keep this separate from linking native dependencies into executables. The planned MML
library format stores a serialized typed AST and metadata. Linking merges the library
tree into the program.

So in a nutshell, lib should not exist anymore until modules land.
We should also invent a new mechanism to export members for native libraries.

### Module naming

- **Tracker:** [Prevent module symbol and output-name collisions](tasks/module-name-collisions.md)
- **Status:** planned
- **Current focus:** Define module identity and naming rules that prevent symbol and output collisions.

### Modules, package root, and source inclusion

- **Tracker:** [Modules, package root, and source inclusion](tasks/modules.md)
- **Status:** design
- **Current focus:** Settle remaining module and inclusion semantics and prepare a bounded
  plan for Package and nested modules in one source file, followed by source inclusion.


### Allow globals at owning boundaries without cloning

- **Tracker:** [Allow globals at owning boundaries without cloning](tasks/global-owning-boundaries.md)
- **Status:** design
- **Current focus:** Preserve global modes through owning boundaries and infer ownership
  requirements from explicit drops; replace mandatory global cloning with mode-aware acceptance.

### Struct capture ownership

- **Tracker:** [Struct capture ownership](tasks/struct-capture-ownership.md)
- **Status:** design
- **Current focus:** Revisit borrowing construction and explicit all-field move construction,
  following the lambda capture model.


### Protocol derivation

- **Tracker:** [Protocol derivation](tasks/protocol-derivation.md)
- **Status:** design
- **Current focus:** General derivation after the initial protocol task; targeted Clone
  generation belongs to [explicit Clone](tasks/completed/explicit-clone.md).

### Implicit cloning

- **Tracker:** [Revisit implicit cloning](tasks/implicit-cloning.md)
- **Status:** design
- **Current focus:** Revisit implicit cloning and ownership promotion after the initial
  protocol work, preserving explicit Clone and `^`.
  note: this refers to promotion not cloning 

### Operator partial application

- **Tracker:** [Decide what to do with operator partial application](tasks/decide-operator-partial-application.md)
- **Status:** design
- **Current focus:** Deferred discussion after Protocols: unary/binary selection, annotation
  burden, rewriter changes, and whether to keep both operator application and placeholders.



### Compiler stack safety and traversal cost

- **Tracker:** [Make long local sequences stack-safe and bound traversal cost](tasks/compiler-stack-safety-and-traversal-cost.md)
- **Status:** deferred
- **Current focus:** Draft staged repair using shared functional traversal tools across compiler
  phases, including availability queries and LLVM emission.

### Prelude source representation parity

- **Tracker:** [Make synthetic prelude definitions expressible in MML](tasks/prelude-source-representation-parity.md)
- **Status:** planned
- **Current focus:** Low priority. Support native void and pointers to MML types such as
  `*String`; survey and reconcile other transcription gaps, including destructor names.

### Negative arguments in calls

- **Tracker:** [Decide how calls group negative arguments](tasks/negative-arguments.md)
- **Status:** design
- **Current focus:** Compare keeping parentheses with allowing a bare negative argument in a call.

### Cascading diagnostics after grouping failures

- **Tracker:** [Prevent cascading diagnostics after expression grouping fails](tasks/grouping-diagnostics.md)
- **Status:** planned
- **Current focus:** Trace misleading operator errors after a failed call and preserve independent errors.

### Operator mismatch diagnostics

- **Tracker:** [Show types in operator mismatch diagnostics](tasks/operator-mismatch.md)
- **Status:** planned
- **Current focus:** Show operand types, any expected result type and relevant signatures for genuine mismatches.
