# By-name arguments: short-circuiting and/or

## Metadata

- **Owner:** The Author
- **Status:** planned
- **Created:** 2026-09-10
- **Target Branch:** dev/by-name-arguments
- **Parent Branch:** main (Git Town parent verified)
- **Required dependency:** [Allow globals at owning boundaries without cloning](global-owning-boundaries.md).
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **ready_for_signoff** — Review the Stage 1 implementation plan, including how
   lowering preserves ownership for consuming by-name parameters.
2. [ ] **planned** — Deliver short-circuiting `and`/`or` through general by-name parameters.
3. [ ] **planned** — Verify callable propagation, partial application, and ownership boundaries.
4. [ ] **planned** — Complete documentation, compiler verification, review, and task signoff.

## Primary outcome: short-circuiting and/or

Boolean `and` and `or` must control evaluation of their right operand. Their eager LLVM
implementations in
[StandardOperators.scala](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/StandardOperators.scala)
evaluate both operands. [prelude.mml](../../modules/mmlc-lib/src/main/resources/prelude.mml)
is a reference transcription, not a loaded implementation. Replace the injected operators
with ordinary conditional operator bodies whose right parameter is by-name:

- `and`: evaluate the left operand once; evaluate the right operand only when the left is true.
- `or`: evaluate the left operand once; evaluate the right operand only when the left is false.
- Preserve precedence (`and`: 40, `or`: 30), left associativity, and Boolean results.
- Use the general by-name mechanism; do not introduce operator-specific backend behavior.

This is the first product acceptance case. The same mechanism can support `while`, `for`,
and other control combinators. Adding a library of those combinators is outside the first
implementation; a small `while` fixture can demonstrate repeated predicate/body evaluation.

## Settled design

### Evaluation mode in declarations and function types

Use an enum, with no new by-name AST node:

```scala
enum Evaluation:
  case Eager, ByName
```

Add an evaluation field to the existing `FnParam`, defaulting to `Eager`. The source marker
`=>` before the parameter name selects `ByName`, as in `=> pred: Bool` or `=> body: Unit`.
This is parameter syntax, not a `TypeByName` node or a separate `ByNameFnParam` node.
In a function type annotation, `=> Bool -> Bool` takes a by-name `Bool` and returns
a `Bool`. The `=>` marker belongs to the parameter.

Evaluation mode is independent of `typeAsc` and `typeSpec`. The annotation may be absent
where inference is supported; the mode remains known while the result type is unknown.
Full inference for currently annotation-required declarations is outside this task.

`FnParam` carries the declared evaluation mode. In `TypeFn`, each parameter type is
paired with its evaluation mode so callers can read it from the function signature.
Calls through function values follow the corresponding parameter's mode in `TypeFn`.
An eager argument is evaluated before the call. A by-name argument follows the
adaptation rules below.

### Argument adaptation and parameter use

For `=> p: T`, check the argument expression against `T` using ordinary type inference.
Wrap the whole expression once in a nullary lambda. Each read of `p` invokes that wrapper
with `()` and yields a `T`. An unused parameter skips the expression entirely. Repeated
reads repeat its evaluation, including any effects. If the expression names a bound value,
each read retrieves that value from its binding.

Consider `fn double(=> p: Int): Int = p + p;;`. Substituting the argument for each use
of `p` illustrates both calls:

- `double (20 + 1)` reduces to `(20 + 1) + (20 + 1)` and returns `42`.
- `double { 20 + 1 }` would reduce to `{ 20 + 1 } + { 20 + 1 }`. Each operand is a
  function of type `Unit -> Int`, so the checker rejects the argument where `Int` is expected.

For `=> f: Unit -> Int`, the same argument `{ 20 + 1 }` type-checks. Reading `f`
yields the function, and `f ()` calls it to get `21`. If the caller instead supplies
`makeCounter ()` of type `Unit -> Int`, each read of `f` runs `makeCounter ()` to
obtain the function. The returned function's body runs when the callee applies it.

### Lowering to ordinary lambdas

Place by-name elaboration immediately after type checking and before partial-application
elaboration:

```text
Type checking
  -> By-name elaboration
  -> Partial-application elaboration
  -> Closure memory generation
  -> Ownership analysis
```

Type checking preserves the evaluation mode and checks both the argument and uses of the
parameter at the source type `T`. Elaboration then:

1. Lowers each by-name parameter to an eager parameter of type `Unit -> T`.
2. Wraps every by-name argument in one ordinary nullary lambda, including function values.
3. Rewrites references to by-name parameters into applications to `()` by resolved identity.
4. Updates callable types and affected reference types consistently, assigns generated IDs,
   and refreshes captures and the resolved-symbol index.

The output must be fully typed ordinary lambda/application AST. No by-name evaluation mode
may remain at the downstream executable boundary. Preserve source origins for diagnostics.

A partial application captures each supplied by-name argument as a thunk. Each remaining
parameter keeps its evaluation mode in the source-level type of the resulting function.
Elaboration precedes partial-application elaboration so the generated closure captures
the thunk without invoking it. The existing
[semantic pipeline](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/compiler/SemanticStage.scala)
performs initial capture analysis before type checking; generated lambdas therefore need
capture analysis after elaboration as well.

### Ownership and lifetime

Generated lambdas borrow captures by default and follow ordinary capture, escape, consuming
capture, return-ownership, and destruction rules. There is no separate by-name ownership
system and no implicit move inserted to make an invalid capture legal. When the argument
is a lambda, its own captures follow the existing lambda rules.

A by-name parameter may be consuming. Each read evaluates the argument, and the existing
ownership rules determine whether the resulting value can be consumed. For example, two
reads of `to_str 789` allocate two strings, so each can be consumed. If the argument is
an existing owned string `s`, the generated wrapper borrows `s` and cannot transfer it
even once. A callable that owns a capture can borrow it repeatedly, but transferring it
out consumes the callable. See the [PAP ownership examples](../../mml/samples/pap-ownership.mml).

Fresh heap results are produced per invocation. A borrowed heap value does not become an
owned return merely because its reference is deferred. Keep existing borrowed-return
restrictions for this implementation; broader borrowed-return support is outside scope.
Consuming captures must obey existing callable consumption rules, including rejection of
invalid repeated consumption.

Each invocation of a generated wrapper must carry the ownership mode of its result
through to the code that uses or cleans up that value. This applies the globals
proposal's [rule for borrowing a returned String](global-owning-boundaries.md#requirement-for-borrowing-a-returned-string).

Given `fn inspect(=> p: String): Unit = println p;;` and a module-level
`let greeting = "hello";`, the same program must accept `inspect "hi"`, `inspect greeting`,
and `inspect (to_str 42)`. The first two calls print directly from static storage and leave
`greeting` available for later use. Each read of `to_str 42` produces a fresh string
that must be released exactly once after printing.

See the [lambda reference](../../docs/language-reference.md#lambda-expressions) and
[memory model](../../docs/memory-model.md#closures).

## Implementation plan (approval pending)

### Stage 1 — General by-name mechanism and short-circuiting operators

Deliver the smallest coherent end-to-end implementation, with `and`/`or` as the first
runtime acceptance tests. Use the existing ownership checks for consuming parameters. Review
how lowering preserves ownership of the produced value and of the wrapper. Reject by-name
parameters on foreign/native declarations with a source diagnostic.

Implementation steps:

1. Add `Evaluation` and the defaulted `FnParam` field. Parse `=> name: T` consistently for
   functions, operators, and lambda parameters. Preserve the marker in relevant printers and
   diagnostics. Add parser coverage for valid markers and malformed declarations, and a
   diagnostic test for by-name parameters on foreign/native declarations.
2. Pair each parameter type in `TypeFn` with its evaluation mode. Apply the agreed
   evaluation rules at calls. Use the parameter's source type as the expected type for
   the argument, including contextual lambda inference, and for references to the parameter.
   Preserve eager behavior and accumulate useful type errors using existing test helpers.
3. Add the post-type-checking elaboration pass. Rewrite by resolved identity, including nested
   references and function-valued callees; preserve shadowing and source origins. Rebuild
   generated captures, IDs, types, and indexes before partial-application processing.
   Preserve result ownership through each generated wrapper call for ownership analysis.
4. Replace the eager Boolean templates injected by `StandardOperators.scala` with ordinary
   conditional definitions using a by-name right operand. Keep the `prelude.mml` reference
   transcription aligned. Preserve operator precedence and associativity.
5. Establish skipped, required, and exactly-once right-operand execution with observable effects
   at runtime, including nested/mixed `and`/`or` expressions. Check that a bare
   `Unit -> Bool` function is rejected as a Boolean operand and an explicit call is accepted.

Stop for review and signoff before advancing to Stage 2. A partial Stage 1 artifact must not
be described as a completed compiler handoff; a compiler handoff runs the required gates.

### Stage 2 — Callable and ownership integration

1. Test local functions, lambdas, aliases, higher-order calls, and forwarding a by-name
   parameter into another by-name parameter without forcing it prematurely.
2. Test partial application: supplied eager arguments execute at creation, while deferred
   bodies execute only on use. Check residual callable modes and escaping capture lifetimes.
3. Test unused parameters, repeated uses, and mixed eager/by-name argument order. For a
   function-valued parameter, verify when the argument produces the function and when its body runs.
4. Add a bounded recursive `while` fixture with a by-name `Bool` predicate and a by-name
   `Unit` body. Verify the predicate is reevaluated and the body runs once per iteration.
5. Test fresh heap results, borrowed-return rejection, function values with consuming captures, escaping borrows,
   and invalid repeated consumption. Run the three `inspect` calls above in one fixture and
   assert that it prints `hi`, `hello`, and `42` in order. Check that the literal and global
   paths print without cloning and that only the fresh result receives cleanup. Use the
   memory harness to check for invalid frees and leaks.
   Run applicable fixtures with sanitizer coverage.
6. Validate that no unlowered by-name contract reaches closure-memory generation or codegen,
   while invalid source programs retain useful diagnostics rather than causing phase crashes.

Stop for review and signoff before advancing to Stage 3. These integration cases are required
for feature completion even though short-circuiting is the first acceptance milestone.

### Stage 3 — Documentation and full verification

Update the language reference and compiler design with the syntax, evaluation rules,
function-valued argument examples, phase contract, and ordinary ownership limitations. Update
editor grammars/highlighting where the new parameter syntax requires it.

Run the compiler gates in [coding-rules.md](../coding-rules.md) and
[dev-tools.md](../dev-tools.md): formatting/linting, smoke checks, full tests, verified local
compiler publishing, benchmarks, and the full memory harness. Run sequential `sbtn` sessions.
If implementation changes an ABI, also run the required Linux ARM64 and AMD64 container
verification. Use local post-chores for QA enforcement and independent code review at handoff.
Record actual commands, outcomes, and unmet gates in this task; do not substitute the plan
for evidence. Obtain feature signoff before closure; commit and push remain separate actions.

## Scope boundaries

In scope: by-name parameter syntax and evaluation mode, callable propagation, type checking,
lambda elaboration, short-circuiting Boolean operators, integration tests, and documentation.

Out of scope: implicit memoization, a future effect system, full type inference, broader
borrowed-return support, general automatic invocation of ordinary function values, general
expression-to-thunk coercion outside by-name arguments, and a control-combinator library.

## Verification

This record defines proposed compiler work. Compiler/runtime verification is pending.
Document validation passed: tracking consistency review, local file links, and
`git diff --check`. No compiler checks apply to this document-only update.

## Signoff

- Design decisions: each by-name argument has the parameter's source type and is wrapped once.
  Reads invoke the generated wrapper. Evaluation mode on `FnParam` and in `TypeFn`, and
  post-type-checking lambda elaboration, are agreed.
- Implementation plan: pending approval, including the Stage 1 representation details.
- Feature signoff and tracked item completion: pending.
- Document update: signed off for local commit and squash delivery to
  `dev-2026-03-21-lambdas`. Feature implementation remains pending approval; no push authorized.
- Historical evidence: the task-definition-only errand received signoff and local commit
  authorization on 2026-09-10; that authorization does not cover feature implementation.

## Task Working Memory

Primary acceptance: short-circuiting `and`/`or` using the general by-name mechanism.
Working branch: `dev/by-name-arguments`, parent `main`.

Next action: review the Stage 1 implementation plan for approval.
Stage 1 implementation approval, verification, and feature signoff are pending.

## Appendix — Unresolved issues and open questions

### Ownership of the wrapper and its result

**Current compiler limitation.** In the
[three-call fixture](#ownership-and-lifetime), all three wrappers reach the same parameter.
At `p ()`, two possible targets return static storage and the third returns an owned
allocation. The ownership analyzer reports `ResultOwnershipMismatch` for an indirect call
with these differing result contracts, even when the next operation only prints the string.
Implementing the agreed ownership rule requires the analyzer to use the mode carried
through `p ()` when it determines cleanup.
[Ownership check](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala) ·
[Existing mixed-return regression](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/CallStageOwnershipTests.scala)

**What does a consuming by-name parameter own?** A wrapper around `int_to_str n` borrows
caller-local `n` and produces a fresh owned string on every invocation. Copying the
source parameter's `consuming` flag onto the generated formal would require the caller to
transfer the wrapper itself. Specify the wrapper's lifetime at call entry and the ownership
required of each result when used. Test two consuming reads of `int_to_str n` and rejection
of even one attempted transfer from a wrapper that borrows a bound string.
[Argument ownership analysis](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala)

Two related cases make the lifetime rules observable.

- Under the retained borrowed-return restriction, binding `s = to_str 42` before calling
  `inspect s` changes the outcome. The wrapper would have to return its borrow of `s` before
  `println` could use it. Document and test this rejection alongside the direct allocation.
- If an early by-name argument reads `text.length` and a later eager argument consumes the
  same `text`, the wrapper would retain a borrow after the move. Require a source diagnostic.
  Computing the length before the call provides a valid control.
  [Related argument-lifetime tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/LambdaLiteralBorrowingTests.scala)

### Tail-recursive callers

**How should a loop pass a synchronous wrapper to `and`?** In `build_vertical_wall`,
the right operand `wx < width` captures two locals. With default tail-call optimization,
the loop validator rejects an inline capturing lambda with `NonLocalLoopBorrowClosure`.
The recursive call passes ordinary values. The validator already permits a named
iteration-local borrow closure as a synchronous call argument. Choose a lowering for
this case and run the existing `astar2` smoke fixture in Stage 1.
[Smoke program](../../tests/smoke/astar2.mml) ·
[Loop validator](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/codegen/emitter/FunctionEmitter.scala)

**How should `while` forward its predicate and body into the next iteration?** Wrapping
each bare parameter again creates a closure that captures the incoming thunk. Passing even
a named wrapper across the loop's back edge triggers `EscapingLoopBorrowClosure`, because
the next iteration can reuse its storage. Options include forwarding the original thunk
when equivalent, or retaining ordinary recursion for that call. Exercise the bounded
fixture with default tail-call optimization. Zero iterations must evaluate only the predicate.
Two must evaluate predicate, body, predicate, body, predicate. Give the fixture an
independent bound so a cached true predicate cannot hang it.
[Back-edge regression](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/ClosureCodegenTest.scala)

### Callable types, lowering, and editor behavior

- **Generic functions.** Where does elaboration run relative to specialization?
  `FnMonomorphizer` creates executable instances and retains checked templates for tooling.
  The existing pipeline refreshes captures on concrete members before partial-application
  elaboration. A candidate insertion point is immediately before that refresh. Verify a
  generic higher-order call and check that the template retains its source signature while
  its executable instance has the lowered signature.
  [Semantic pipeline](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/compiler/SemanticStage.scala)
- **Callback compatibility.** Can a by-name function be assigned to an eager function
  type, or vice versa? For example, an eager caller of `f: Bool -> Bool` supplies a
  Boolean, whereas a lowered by-name target expects a closure. Choose rejection or an
  explicit adaptation rule in each direction. Apply it to aliases, type comparison,
  generic inference, and the keys that determine whether a specialization can be reused.
  [Type compatibility](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/TypeCompatibility.scala) ·
  [Generic inference](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/GenericInference.scala) ·
  [Specialization](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/FnMonomorphizer.scala)
- **Protocol instances.** Does an instance inherit the evaluation mode from its protocol
  or have to repeat the marker? Protocol selection and instance checking construct
  signatures separately. Test both directions of disagreement and a matching instance
  whose unused parameter skips an observable effect.
  [Protocol selection](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ProtocolSelection.scala) ·
  [Instance checking](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ProtocolChecker.scala)
- **Marker syntax.** Which order combines `=>` and the consuming marker `~`? Specify the
  accepted spelling and diagnostic for the other order. Parse, print, and reparse
  `Int -> => (Unit -> Bool) -> Bool` to verify that the marker stays on the second outer
  parameter. The declaration and arrow-type grammars need separate coverage.
  [Declaration parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/members.scala) ·
  [Arrow-type parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/types.scala)
- **Editor queries.** How will tooling recover the source type after elaboration? Hover
  and semantic tokens read the final parameter type. Retaining the source span alone can
  display a by-name Boolean as `Unit -> Bool` and highlight it as a function. Check hover
  and token classification at both the declaration and a use of the parameter.
  [Hover lookup](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/lsp/AstLookup.scala) ·
  [Semantic tokens](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/lsp/SemanticTokens.scala)

### Acceptance checks

- **Boolean evaluation and grouping.** Trace both operands. For each operator and each
  deciding left value, assert the Boolean result and the exact trace. Expect left alone when
  short-circuited and left then right otherwise. This catches duplicated left-side effects.
  Both groupings of repeated `and` can produce the same trace, so assert left associativity
  on the rewritten tree as the existing repeated-`or` test does.
  [Operator grouping tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/AlphaOpTests.scala)
- **Shadowed parameter identity.** Inspect the result of by-name elaboration before
  partial-application elaboration. A nested read of outer by-name `p` must apply its
  resolved ID to `()` at the source use span. A same-named eager parameter in a sibling
  lambda must remain a plain reference to its own ID. Checking only for the absence of
  by-name markers would miss an erroneous invocation.
  [Existing resolved-ID assertions](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/PartialApplicationElaboratorTests.scala)

### Scope of the recorded signoff

The squash-delivery entry in [Signoff](#signoff) names `dev-2026-03-21-lambdas` and
applies only to the historical document update. The task branch has `main` as its
parent. Label the older entry as historical when reconciling signoff. Stage 1 implementation
approval remains pending.
