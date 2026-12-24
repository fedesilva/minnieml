# QA Rules and Coding Style

This document defines coding and QA rules for compiler and test changes.
These rules are mandatory unless the Author explicitly overrides them.
If a rule is unclear or conflicts with the task, raise it and wait for direction.

## 1) Functional Default

- Prefer a strict functional style.
- `var` is discouraged and should be treated as a code smell.
- Model state as immutable data and return updated copies.
- Pass context/state explicitly through function parameters and return values; do not keep hidden mutable context.
- Prefer `copy(...)`-based updates on case classes over in-place mutation.

Examples in current codebase:
- Immutable state threading: `modules/mmlc-lib/src/main/scala/mml/mmlclib/compiler/CompilerState.scala`
- Pipeline-style composition: `modules/mmlc-lib/src/main/scala/mml/mmlclib/compiler/SemanticStage.scala`

## 2) Mutation and Loops: Allowed Only at Explicit Boundaries

- Avoid `while` and mutable counters in normal compiler logic.
- Prefer `foldLeft`, recursion, or `@tailrec` helpers.
- Use mutation only when the API/protocol forces it (I/O streams, parser instrumentation, protocol handlers, tight decode loops).
- Any mutable boundary should include a short comment explaining why mutation is required.

Current boundary examples (allowed, but not style targets):
- LSP/JSON-RPC stream parsing and protocol state:
  - `modules/mmlc-lib/src/main/scala/mml/mmlclib/lsp/JsonRpc.scala`
  - `modules/mmlc-lib/src/main/scala/mml/mmlclib/lsp/LspHandler.scala`
  - `modules/mmlc-lib/src/main/scala/mml/mmlclib/lsp/SemanticTokens.scala`
- FastParse instrumentation callbacks:
  - `modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/ParserMetricsCollector.scala`

## 3) Prefer Tail Recursion and Folds

- Prefer tail-recursive helpers over manual index/counter loops.
- Prefer `foldLeft`/`foldRight` for accumulation and structural transforms.
- Use `@tailrec` on recursive functions where applicable.

Examples:
- `modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/MmlWhitespace.scala`
- `modules/mmlc-lib/src/test/scala/mml/mmlclib/test/TestExtractors.scala`

## 4) Cats Extensions and Option/Either Style

- Prefer Cats syntax extensions and combinators:
  - `.asRight`, `.asLeft`
  - `.some`, `.none`
- Prefer expression-oriented `Either`/`Option` flows over ad-hoc branching and sentinels.
- Keep error accumulation and propagation explicit and typed.

Examples:
- Parser/semantic/codegen modules consistently use Cats syntax imports and extension methods.

## 5) Pattern Matching and Extractors

- Avoid brittle deep wildcard matches such as long `case (..., _, _, _, _, ...)` structures.
- If the same AST-shape logic appears more than once, introduce small extractors/helpers.
- Prefer named intermediate values over unreadable tuple destructuring.
- In tests, use test-local extractors to encode intent and reduce shape-coupling.

Examples:
- Good direction: `modules/mmlc-lib/src/test/scala/mml/mmlclib/test/TestExtractors.scala`
- Good non-test extractor usage: `modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ExpressionRewriter.scala`
- Areas to improve: noisy deep matches in semantic tests, especially ownership helpers.

## 6) QA Assertion Rules (Tests Only)

- Assertions should target semantic intent, not fragile representation details.
- Avoid hardcoded symbol-name checks as primary test oracle when stable semantic identity exists.
- Prefer resolved-id/type-aware assertions over raw string-name matching.
- Centralize repeated test traversal logic into shared helper functions or extractors.

Current QA debt reference:
- Individual `context/tasks/qa-*.md` task files.

## 7) Practical Review Checklist

Before considering a change ready, verify:

- No avoidable `var`/`while` introduced in compiler core paths.
- Context/state is threaded explicitly and immutably.
- Cats syntax style is used consistently (`.asRight`, `.some`, etc.).
- Deep wildcard patterns were replaced with extractors/helpers when repeated or brittle.
- Tests assert semantics (resolved/type-aware) rather than brittle naming where possible.
- Names express precise domain concepts and make distinct responsibilities clear.
- Declarations belong to the files and modules that own their concepts; placement preserves
  coherent responsibilities and dependency direction.

## 8) No Exceptions, without exceptions.

  - This codebase does not use exceptions. 
  - The compiler should accumulate errors.

## 9) Comments

Comments describe the current code, in the present tense, grounded in what the reader
sees on the page.

Describe the function or type itself. Leave out how other code uses it or its result.
For a specialized helper, include only the caller context essential to understanding
the helper's behavior.

- Do not reference prior state of the code: no "no longer", "was", "used to",
  "previously", "this used to do X". The reader has the file, not the diff or the
  git history. Temporal hedging rots fast and reads as noise to anyone who did not
  live through the change.
- Do not leave breadcrumbs like "removed X" or "fixed Y" in code. Reach for `git blame`
  for that.
- Describe what the code *does* and *why*, not what it stopped doing.
  - Bad: "TypeFn is no longer owned by type alone — function-value ownership now
    depends on the lambda."
  - Good: "Ownership by type identity: heap types only. Function-value ownership is
    decided by the lambda producing the value (see `isOwnedLambdaValue`)."
- Forward-looking pointers are fine when they describe *what this code is waiting
  for*: pending slices, planned follow-ups, or known gaps that will close later.
  Pin them to plan/tracking docs so the reader has somewhere to go. Examples:
  - OK: "Pinned regression: leaks env malloc until the `isDirect` lowering rule
    in S6 stops materializing an env. See `context/tasks/completed/unify-lambdas.md`."
  - OK: "Ignored until the IR test fixture is updated at S6 — see
    `context/tasks/completed/unify-lambdas.md`."
  - The rule against *backward*-looking hedging still stands: "no longer", "was",
    "previously" still rot fast and add no value.

### Explain the declaration before its special cases

A nontrivial declaration's documentation must establish what it represents or accomplishes
before discussing an invariant, exception, lifecycle detail, or implementation constraint.
Apply three checks:

- **Purpose:** Read the implementation first, then the comment. Can a reader identify
  the declaration's role from the declaration and comment alone? If understanding it requires
  reconstructing that role from the implementation, the explanation is incomplete, even when
  every sentence is technically true.
- **Clarity:** Name the objects and actions behind abstract wording. Statements such as
  "history survives", "evidence is preserved", or "definitions are removed" need enough
  context to explain what happens and why it matters here.
- **Evidence:** When writing or rewriting a comment, verify its premises independently.
  Existing comments and design prose do not by themselves establish implemented behavior.
  Do not preserve an unexplained scenario merely because the original comment mentioned it.
  Establish its relevance from the implementation and callers, or omit it from the explanation.
  A supported general invariant need not imply that a particular scenario actually occurs.

Prefer a short, sufficient explanation. Do not invent a rationale or expand a comment into a
design essay. Trivial declarations whose names and types already explain their role need no
additional comment. A replacement comment must pass the same checks as the original.

Apply this to private types and helpers too. For a type, explain what its fields represent
together and how it differs from similar types. For a transformation, identify the input,
the result, what it preserves, and its failure or recovery behavior.
Explain ordering constraints where the decision is made. Use concrete nouns and direct verbs.
Remove filler, inflated claims, and conversational asides. Preserve the conditions and
uncertainty that affect the contract.

For example, this comment introduces a special property without explaining the type's purpose:

```scala
/** Allocation history survives phase iterations and removal of generated definitions. */
final case class BindingIdSupply(
  allocated: Set[String] = Set.empty,
  next: Long = 0L,
  scopes: Map[String, Int] = Map.empty
)
```

"History" does not explain what the state enables. "Removal" introduces a scenario without
identifying the operation or its relevance. Making that sentence smoother would leave both
problems intact. A sufficient explanation is:

```scala
/** Immutable state for allocating distinct binding IDs and lexical scopes. */
```

### Negative example: assuming the reader came from a caller

```scala
/** Lowered bodies are module bindings, but their source declarations are instance members. */
def loweredMemberIds(module: Module): Set[String] =
  module.members.collect { case instance: ProtocolInstance => instance.memberIds }.flatten.toSet
```

The comment fails for two reasons:

- It is not useful as a standalone description of this method. It contrasts lowered bodies
  with source declarations, but does not explain what the method returns.
- It assumes the reader arrived from a caller and already knows why that distinction matters.
  Someone reading this declaration directly has to find its callers to understand the comment.

The method collects the implementation-binding IDs recorded by protocol instances. Callers use
that set to exclude those bindings from ordinary name lookup, entry-point selection, and duplicate
processing when checking a module again.

A direct comment would be:

```scala
/** Returns the binding IDs of protocol instance implementations in this module. */
```

The reasons for excluding those bindings belong at the respective callers. A method's comment
should explain its own contract without requiring the reader to inspect a caller or know
the implementation plan or change history. Avoid restating an obvious name or body.

### Positive example: explaining a helper type

This comment explains what the type represents and makes the distinction between the source
signature and its concrete types visible through a complete example.
Copied from [ProtocolChecker.scala](../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ProtocolChecker.scala):

```scala
  /** The source protocol signature paired with its parameter and return types after substituting
    * the instance's concrete type for the protocol's type parameter.
    *
    * In this example, `render` has parameter types `String` and `Int`, and return type `Unit`:
    *
    * {{{
    * protocol Render 'T =
    *   fn render(label: String, value: 'T): Unit;
    * ;
    *
    * instance Render Int =
    *   fn render(label, value) =
    *     print label;
    *     println (int_to_str value);
    *   ;
    * ;
    * }}}
    */
  private case class ConcreteSignature(
    signature:  ProtocolSignature,
    paramTypes: List[Type],
    returnType: Type
  )
```

### Positive example: a concise helper-type comment

A short comment is sufficient when it makes the type's role clear. The comment on
`ProtocolCheckState` names its owner, purpose, and immutability in one sentence:

```scala
  /** Immutable working state of ProtocolChecker */
```

### Positive example: explaining an operation in context

This comment explains what lowering means in this phase, how it specializes member types,
and what happens to invalid declarations. The doc comment and signature are copied from
[ProtocolChecker.scala](../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ProtocolChecker.scala);
the function body is omitted.

```scala
  /** Resolves an instance's protocol and reserves its concrete type before checking its members.
    * Lowering turns those members into ordinary functions: for Render Int, a member using 'T
    * receives Int parameter and return types wherever 'T occurs. The instance retains references to
    * its implementations. Invalid declarations remain in the module with their diagnostics.
    */
  private def lowerInstance(
    instance:  ProtocolInstance,
    ordinal:   Int,
    protocols: List[Protocol],
    current:   ProtocolCheckState
  ): ProtocolCheckState =
```

## 10) Vertical Spacing

Use paragraphs, as when writing prose: keep one coherent thought together and separate it
from the next with a blank line. Spacing should help a tired reader follow the code.

- Give object bodies and multiline method bodies breathing room after their opening line.
- In nested or substantial matches, leave space before the first case and between cases so
  each alternative is visually distinct, especially when a case contains another match.
- Separate local helper definitions from the expression that uses them, and separate distinct
  stages within a method.
- Keep closely related statements together. Use single blank lines deliberately; concise
  one-line definitions and very small sequences of simple cases can stay compact.

These are readability guidelines, not a demand for a blank line at every syntactic boundary.
Let the grouping of ideas guide the spacing.

The `canonical` method in
[TypeQueries.scala](../modules/mmlc-lib/src/main/scala/mml/mmlclib/ast/queries/TypeQueries.scala)
illustrates the intended spacing. Formatter compliance alone does not establish readability.

## 11) Names and Placement

Naming and placement are design requirements. Review them explicitly alongside behavior;
passing tests and formatting checks do not establish a coherent design.

- Name types, functions, fields, files, and modules for the concepts and responsibilities
  they represent. Use established domain terminology consistently.
- Distinct abstractions need clear, distinct roles, reflected in their names. When names
  appear interchangeable, check whether the model needs a clearer distinction or simplification.
- Place each declaration with the domain concept that owns it. When introducing, moving,
  or changing a type, including a private type, identify the concept it represents and
  the module responsible for its contract. Justify the choice of file and module by tracing
  who constructs the value, who enforces its invariants, and who consumes it. The first
  caller alone cannot establish ownership.
- Keep details specific to one owner local to that owner. Put shared concepts in a location
  whose responsibility explains the sharing; avoid miscellaneous utility containers.
- Review names and placement at both declarations and use sites. Report misleading names,
  misplaced concepts, and blurred responsibilities as actionable QA findings. Correct the
  underlying model within the approved scope; seek direction if that requires broader changes.

For example, a constraint on a type variable belongs with the type model even when its only
supported requirement is a protocol reference. The reference's declaration belongs with protocols.

Before adding or extending a dependency across modules or compiler phases, trace which side
would have to change if the representation changed. Share a type when both sides rely on a
contract owned at that boundary. When the representation belongs to one side, convert there.
For example, a change to LLVM layout should affect the emitter and its ABI handling without
forcing a change to the semantic representation of a language type. Similar fields and
existing imports alone cannot justify either sharing a type or introducing a duplicate.
Keep LLVM emission, native ABI packing, filesystem and process operations, and LSP protocol
details in the modules that implement those interfaces.

## Design code

During approved implementation work, identify multiple ways of performing the same operation
and attempt to simplify and unify them while preserving required behavior. If this would extend
the approved scope, stop, explain the proposed extension, and seek approval before proceeding.

* Design code that is general and regular.
  - example: 
    - global functions, local functions, inner functions, lambdas
      - they are all the same, we should treat them in a regular fashion in the most 
        general way.

  

## Design and review expectations

Choose the smallest module or abstraction that owns a responsibility, protects an invariant,
isolates a dependency, supports actual reuse, or lets a test exercise a meaningful boundary.
A pass-through trait or wrapper should have one of those purposes. Extract repeated logic
when the uses express the same operation and should change together. Keep independently
evolving rules separate even when their implementations currently look alike.

Judge simplicity by the effort required to follow the code. Write each compiler phase so
a reader can follow its transformation in order from the entry point. For example,
resolving operands, checking constraints, and building
the result should be recognizable steps. Name intermediate results and use named records
when a fold carries several pieces of meaningful state. Factor out repeated traversal or
reconstruction while keeping evaluation order, state changes, and error accumulation visible
at the call site. Use the phase's input and output contracts to decide what belongs there.
Place operations shared by independently scheduled phases with the concept they both use.

Review compiler phase contracts, type and symbol resolution, ownership transfers, evaluation
order, and ABI boundaries against their authoritative designs. Distinguish semantic assertions,
LLVM validity, runtime behavior, sanitizer evidence, and performance measurements.

Use `.skills/code-review/SKILL.md` for the independent adversarial review and per-claim
verification protocol. Use `.skills/qa-enforcer/SKILL.md` for focused rule compliance;
tracking consistency belongs to `.skills/tracking-doc-review/SKILL.md`.
