# By-name arguments: short-circuiting and/or

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Created:** 2026-09-10
- **Target Branch:** dev/by-name-arguments
- **Parent Branch:** main (Git Town parent verified)
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — By-name arguments and short-circuiting Boolean operators.
   [Implementation](#implementation-plan) · [Review corrections](#review-corrections) ·
   [Verification](#feature-verification) · [Signoff](#signoff)

## Primary outcome: short-circuiting and/or

Boolean `and` and `or` control evaluation of their right operand. The injected
[operators](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/Operators.scala)
use ordinary conditional bodies with a by-name right parameter.
[prelude.mml](../../modules/mmlc-lib/src/main/resources/prelude.mml) transcribes those definitions.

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
For a consuming by-name parameter, write `=> ~a: String`. Reject the reverse marker
order and show the expected spelling in the diagnostic.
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

### Callable compatibility and protocol instances

Evaluation mode is part of function type identity at every parameter position.
`Bool -> Bool` and `=> Bool -> Bool` are incompatible in both directions. An eager
caller supplies a value where a by-name implementation expects a thunk, and a by-name
caller supplies a thunk where an eager implementation expects a value. Reject either
mismatch. A programmer can write a lambda to adapt the call explicitly.

The protocol fixes each parameter's mode. An instance must repeat every `=>` marker
even when it omits the parameter type. An unmarked parameter is eager. Reject both a
missing marker on a by-name parameter and an extra marker on an eager parameter,
just as instance checking requires matching `~` markers.

### Argument adaptation and parameter use

For `=> p: T`, check the argument expression against `T` using ordinary type inference.
When the entire argument is a reference to a compatible by-name parameter, pass its
existing thunk unchanged. Identify the parameter by resolved ID. Forwarding neither
invokes the thunk nor creates a new one. This rule applies to all calls, including
tail-recursive calls.

Wrap any other argument expression once in a nullary lambda. Each use of `p` that
requires a value calls its thunk with `()` and yields a `T`. An unused parameter
skips evaluation. Repeated reads repeat effects. Reading an ordinary bound value
retrieves the value from its binding.

Given `=> x: Int` and a by-name input to `inner`, the distinction is visible after lowering.

| Source | Lowered | Reason |
|---|---|---|
| `inner x` | `inner x` | Forward the existing thunk. |
| `inner (x + 1)` | `inner { x () + 1; }` | Defer the whole addition. |
| `x + 1` | `x () + 1` | Addition needs the value. |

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

Place by-name elaboration after type checking and before partial-application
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
2. Uses the source signature and resolved argument ID to recognize direct forwarding.
   Passes the existing thunk unchanged. Wraps other by-name arguments once, including
   expressions that produce function values.
3. Rewrites value reads of by-name parameters into applications to `()` by resolved ID.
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

#### Capture and binding identity

Analyze every module value initializer from an empty local scope. Enter local scopes as
the traversal encounters bindings, including parameters of immediately applied lambdas.
Generated wrappers capture the local IDs they read. Module globals stay outside the
capture set.

Once a reference has a resolved ID, use only that ID to identify its binding in every
later phase. Key local values, callables, captured operands and environment slots by ID.
A missing local ID in the emission scope is an error. Never retry by name or select a
same-named global. Resolve module references by their module binding ID. Names remain
useful for source diagnostics.

#### Direct lambda applications

Keep the existing rewrite order. [ExpressionRewriter](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ExpressionRewriter.scala)
handles direct calls before type checking. For a lambda with a callable type ascription,
[TypeChecker](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/TypeChecker.scala)
checks the full signature first. Both use
[DirectLambdaApplication.lower](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/DirectLambdaApplication.scala)
to nest unary applications. Each binding keeps its original `FnParam`, so the later
by-name pass can still identify the argument to defer.

For a full call, the three lines show the proposed source, the nested applications,
and the result of by-name elaboration.

```text
{ => x: Int, y: Int -> x + x + y; } (expensive ()) 2
{ => x: Int -> { y: Int -> x + x + y; } 2; } (expensive ())
{ x: (Unit -> Int) -> { y: Int -> x () + x () + y; } 2; } { expensive (); }
```

For a partial call, the inner lambda waits for `y`.

```text
{ => x: Int, y: Int -> x + x + y; } (expensive ())
{ => x: Int -> { y: Int -> x + x + y; }; } (expensive ())
{ x: (Unit -> Int) -> { y: Int -> x () + x () + y; }; } { expensive (); }
```

Extend the [direct application tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/AppRewritingTests.scala)
to cover both paths. Preserve evaluation modes when rebuilding `TypeFn`, including in
[LocalBindings.bind](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/LocalBindings.scala).
Check that the partial application captures the wrapper without calling it. Verify
capture ownership separately from consumption of the value returned by the wrapper.
Each full invocation calls `expensive` twice. An unused `x` skips it entirely.

Also check a full call with an explicit callable type and a deferred **last** parameter.

```text
(({ x: Int, => y: Int -> x + y + y; }): Int -> => Int -> Int) 2 (expensive ())
```

Immediately after type checking, the inner unary lambda's `FnParam` and `TypeFn` must
both mark `y` by-name. After elaboration, verify one wrapper and two calls to it.
Replacing the body with `x` must return `2` without running `expensive`.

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

Use the existing [global ownership rules](../../docs/memory-model.md#globals).
A wrapper may return a global for borrowing. Reject a global-backed value where ownership
is required. The caller can supply `^greeting` to produce an independent owned copy on
each read. Keep the existing [literal promotion rules](../../docs/memory-model.md#clone-operations).

For `fn inspect(=> p: String): Unit = println p;;` and a module-level
`let greeting = "hello";`, the possible wrappers at `p ()` must agree on result ownership.
Check these cases in separate programs.

- `inspect "hi"` and `inspect greeting` return static strings from their wrappers.
  Print both without cloning or freeing either string.
- `inspect (^greeting)` and `inspect (to_str 42)` produce owned strings. Release each
  result exactly once after printing. The original `greeting` remains available.
- `inspect greeting` and `inspect (to_str 42)` mix static and owned results at one
  indirect call. Keep the [ownership check](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala)
  and expect `ResultOwnershipMismatch`, as in the
  [mixed-return regression](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/CallStageOwnershipTests.scala).

The [globals proposal](global-owning-boundaries.md#requirement-for-borrowing-a-returned-string)
covers accepting mixed results without cloning. By-name arguments can ship independently.

See the [lambda reference](../../docs/language-reference.md#lambda-expressions) and
[memory model](../../docs/memory-model.md#closures).

## Implementation plan

### Stage 1 — General by-name mechanism and short-circuiting operators

Deliver the smallest coherent end-to-end implementation, with `and`/`or` as the first
by-name acceptance tests. [Borrow the wrapper](#wrapper-and-result-ownership) and apply
ordinary ownership rules to each result. Reject by-name parameters on foreign/native
declarations and [affected native library exports](#native-library-exports) with source
diagnostics.

Implementation steps:

1. **First compiler checkpoint.** The [eager regressions](#verification) cover
   [module initializer captures and resolved-ID lookup](#capture-and-binding-identity).
   The Author authorized syntax work after clean independent review of the corrections.
   Repeat [both cases](#high-priority) with generated wrappers once elaboration is available.
2. **[Syntax checkpoint](#syntax-checkpoint).** Parameter declarations and function types
   carry an evaluation mode. The parser accepts `=> name: T` and `=> ~name: T`, with
   diagnostics for reversed markers and native declarations. The printers retain the mode.
   [Generic type arguments](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/generics.scala#L88)
   accept both `identity (=> Bool -> Bool)` and `identity (Bool -> Bool)`.
3. Enforce mode compatibility on callable types and protocol instances. Apply the agreed
   evaluation rules at calls. Use the parameter's source type as the expected type for
   the argument, including contextual lambda inference, and for references to the parameter.
   Cover [direct lambda applications](#direct-lambda-applications) with and without callable
   type ascriptions. Preserve eager behavior and accumulate useful type errors using existing
   test helpers.
4. Add the post-type-checking elaboration pass. Rewrite by resolved identity, including nested
   references and function-valued callees; preserve shadowing and source origins. Rebuild
   generated captures, IDs, types, and indexes before partial-application processing.
   Apply the [wrapper and result rules](#wrapper-and-result-ownership) to direct calls
   and partial applications.
5. Replace the eager Boolean templates injected by `Operators.scala` with ordinary
   conditional definitions using a by-name right operand. Keep the `prelude.mml` reference
   transcription aligned. Preserve operator precedence and associativity.
6. Move the bare-operand assertions in
   [AlphaOpTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/AlphaOpTests.scala#L362)
   to the rewritten tree in the state returned by
   [prepareForTypeChecking](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/test/BaseEffFunSuite.scala#L136).
   Check grouping there. Immediately after elaboration, check that the left operand
   stays eager and the right operand forwards an existing thunk or creates exactly one.
7. Establish skipped, required, and exactly-once right-operand execution with observable effects
   at runtime, including nested/mixed `and`/`or` expressions. Check that a bare
   `Unit -> Bool` function is rejected as a Boolean operand and an explicit call is accepted.
8. Add a runnable program under `mml/samples/` showing which right-hand effects `and` and
   `or` skip and which run once. Run it and the [sensor sample](../../mml/samples/by-name.mml)
   with the installed compiler and check the exact output.

#### Wrapper and result ownership

Borrow the wrapper for the duration of a synchronous call. A consuming parameter requires
ownership of each result it consumes. When lowering a directly applied lambda, recompute
the residual lambda's borrowed and transferred capture IDs from the lowered bindings.
Remove a transfer attributed solely to the original consuming parameter. Preserve any
transfer that actually consumes a captured callable or its payload. The usual escape
checks apply to a partial application that retains a wrapper.

Use existing ownership proofs at the consuming use. Given `take(~s: String)`, the direct
call `take "hi"` keeps ordinary literal promotion. Inside a named function forwarding
by-name `p` to `take`, the lowered call is `take (p ())`. An observed caller supplying
`"hi"` alone cannot prove literal provenance. Expect `BorrowedSink` for that unproven
result. A caller can defer an explicit copy with `^"hi"`. Each read then supplies an
owned result. A global still requires an explicit copy at an owning boundary.

#### Native library exports

Until native export tables can describe ownership contracts, reject any native library
export whose exposed type contains a by-name parameter. Check functions and module values.
Follow type aliases and nested callable signatures, including returned functions and
fields of exported aggregates. Report the source declaration and offending parameter.
An export can use by-name helpers internally. Ordinary executable calls remain valid.

Identify affected exports from checked signatures before elaboration erases the modes.
Apply the diagnostic during [output validation](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/compiler/CodegenStage.scala#L40).
Do not infer an export from `pub` alone or treat every front-end query as a library build.
Test a public `inspect` with no local callers and with only allocating callers.
Both library builds must fail. Check an internal `inspect` behind an eager
public interface and an executable as accepted controls. Revisit the restriction with
[library output](../tracker.md#library-output).

### Stage 2 — Callable and ownership integration

1. Test local functions, lambdas, aliases and higher-order calls. For direct forwarding,
   assert that the argument retains the incoming thunk's ID with no invocation or new
   lambda. Contrast with a compound argument that must defer the entire expression.
2. Test partial application: supplied eager arguments execute at creation, while deferred
   bodies execute only on use. Check residual callable modes and escaping capture lifetimes.
   Supply a deferred allocation to a consuming parameter of a partially applied direct
   lambda. Read it once per invocation. Expect no allocation of the deferred value at
   creation, then two allocations and two releases across two calls to the same partial
   application. A control that transfers an owned capture must reject a second call.
3. Test unused parameters, repeated uses, and mixed eager/by-name argument order. For a
   by-name function `f` produced by a factory, call `f (mark 1)`. Require the exact trace
   `1 → factory → body` once per invocation. Skipping the call must skip all three effects.
4. Add a bounded recursive `while` fixture with a by-name `Bool` predicate and a by-name
   `Unit` body. The recursive call `while pred body` must reuse both incoming thunks.
   Wrapping them again would retain iteration-local storage across the
   [loop back edge](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/ClosureCodegenTest.scala).
   With default tail-call optimization, expect only the predicate for zero iterations
   and `predicate → body → predicate → body → predicate` for two. Use an independent
   bound so a cached true predicate cannot hang the test.
5. Test fresh heap results, borrowed-return rejection, function values with consuming captures,
   escaping borrows, and invalid repeated consumption. Cover the separate
   [`inspect` cases](#ownership-and-lifetime). Check output, clone calls, and cleanup.
   Test the [consuming literal cases](#wrapper-and-result-ownership) in separate programs
   so differing return contracts cannot mask the expected diagnostic.
   At a consuming use, verify that a bare global fails and an explicit `^` copy succeeds.
   Check that an unused argument skips the clone and two reads produce two independent copies.
   Run the accepted fixtures through the memory harness for invalid frees and leaks.
6. Validate that no unlowered by-name contract reaches closure-memory generation or codegen,
   while invalid source programs retain useful diagnostics rather than causing phase crashes.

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
lambda elaboration, short-circuiting Boolean operators, runnable examples, integration tests,
and documentation.

Out of scope: implicit memoization, a future effect system, full type inference, broader
borrowed-return support, general automatic invocation of ordinary function values, general
expression-to-thunk coercion outside by-name arguments, and a control-combinator library.

## Verification

### Feature verification

[ByNameTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/ByNameTests.scala)
checks mode compatibility, parameter identity, specialization, export validation and
ownership diagnostics. [ByNameRuntimeTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/ByNameRuntimeTests.scala)
runs native programs under address and leak checks. It compares exact output for Boolean
grouping, partial calls, factories, recursive forwarding and
[owned results](../../tests/mem/by-name.mml).

The focused tests exposed an ownership mismatch when a nullary wrapper and a forwarded
parameter with no observed caller reached the same call. A nullary function takes only
erased Unit, so no argument resource can transfer. The result check remains independent.
The first full run reported six failures. Three navigation tests exposed a source view
overriding a supplied recovery module. Document storage now selects the source view.
Three code generation tests counted the standard operators' closure parameters in
unrelated programs. They now check the direct caller and callee.

Tree-sitter generation and `tree-sitter test` in `tooling/tree-sitter-mml` passed 24
corpus cases and four highlighting assertions. `npm test` in `tooling/vscode` passed
8 tests. `nvim --headless -u NONE -l tooling/nvim-syntax/test/syntax.lua` passed
both contextual constraint and numeric syntax checks.

On Apple Silicon with LLVM 23.1.1, `sbtn "scalafmtAll; scalafixAll; testFull"` passed
3,214 library and 9 CLI tests after the parser correction, with zero skips.
The installed compiler reported only `Invalid type syntax` over `Int -> => Bool`
in the single-argument `choose` example from the [syntax checks](#syntax-checks).
`./tests/smoke/run.sh all` passed
8/8 including optimized `astar2`. After `sbtn mmlcPublishLocal`, the installed
compiler printed `120` for `tests/smoke/partial-fac1.mml`. Both
`make -C benchmark clean` and `make -C benchmark mml` succeeded without timings.
`./tests/mem/run.sh all` passed 54/54 with address and leak checks. The closure
representation and native calling convention are unchanged. Linux container checks
were outside this host verification.

The installed `mmlc -x lib` rejected a public generic specialization with a deferred
input and a public function with a nested by-name callback. The latter diagnostic
highlighted the callback's `Bool` input. A recursive callback alias and a declaration-only
foreign import each compiled successfully. The corrected Tree-sitter grammar passed all
24 cases including the extended operator and lambda fixture.

The installed compiler ran both programs with `mmlc run` and each output matched
its expected lines exactly. The [sensor](../../mml/samples/by-name.mml) printed
`0`, two `reading` lines and `42`. The [Boolean sample](../../mml/samples/short-circuit.mml)
printed these four lines.

```text
false and check = false
true and check = [checked] true
true or check = true
false or check = [checked] true
```

### First compiler checkpoint

[BindingIdentityTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/BindingIdentityTests.scala)
exercises eager applications and explicit closures at O3 with address and leak checks.
[CaptureAnalyzerTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/CaptureAnalyzerTests.scala)
checks the captured IDs and the absence of a capture for a global.
The [runtime tests](#feature-verification) repeat these cases with generated wrappers.

Host verification used Apple Silicon and LLVM 23.1.1.

- The initial runtime tests reproduced the missing capture and the incorrect `true` for
  shadowed arguments, including a global. The corrected runs produced `true` in both
  initializer scopes and `false` for the shadowed local, renamed control, explicit closure
  and global. A shadowed callable retained its environment and returned `42`.
- Shadowed and renamed parameters, both borrowed and consuming, produced `3` for the
  captured string length in all four cases. The `Unit` initializer printed `init` once,
  followed by `42` and `43` from the two calls.
- Invoking global closures after initialization produced `42`, `43`, `44` and `45` for direct,
  aliased and both conditional results. Only the static branch destroys the unused closure.
  The owned and static string alternatives printed `42` and `static`. Returning a borrowed
  alias whose owner is destroyed fails in either branch order.
- Immediate recursive calls through nested closures returned `42` without an outer capture,
  `43` with a borrowing environment and `44` with a moving one. A returned move closure
  can retain a recursive function without an environment. The two capturing variants
  report `CapturedBorrowedHeapBinding` on the recursive binding.
- Two test fixtures needed corrections before verification. A synthetic conditional lacked
  a Boolean type and the emitter test lacked a declaration for its two-field environment.
  The [emitter tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/emitter/ParameterLoweringTests.scala)
  verify stores of `11` and `22` in order. They reject a known call, an erased Unit capture
  and a static callable capture when the corresponding local binding is missing.
- `sbtn scalafmtAll` and `sbtn scalafixAll` passed. All 134 tests in
  `ApplicationQueriesTests`, `BindingIdentityTests`, `CallableTargetAnalysisTests`,
  `CaptureAnalyzerTests`, `ParameterLoweringTests`,
  `FunctionEmitterBorrowClosureValidatorTest`, `ClosureMemoryFnGeneratorTests` and
  `OwnershipAnalyzerTests` passed. `sbtn testFull` passed 3,134 library and 9 CLI tests with no skips.
- `./tests/smoke/run.sh all` passed 8/8. An earlier run reported 7/8 because `sbtn`
  timed out closing the connection after quicksort printed checksum `32767`. Its retry
  and the run after the review corrections both passed.
  After `sbtn mmlcPublishLocal`,
  `mmlc run -b build/test-smoke tests/smoke/partial-fac1.mml` printed `120`.
- `make -C benchmark clean` and `make -C benchmark mml` passed. These checks build the
  programs without measuring performance. `./tests/mem/run.sh all` passed 53/53 with
  ASan and leak detection. Calling conventions and physical field order are unchanged.

### Syntax checkpoint

[ByNameSyntaxTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/grammar/ByNameSyntaxTests.scala)
checks function, operator and lambda declarations, marker order, grouped inputs, native
diagnostics and formatting. It distinguishes a prefix `=>` from a parameter marker, an
implicit eager `Unit` from a deferred input, and checks inherited protocol types.
[GenericTypeArgumentResolutionTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/GenericTypeArgumentResolutionTests.scala)
checks the resolved Boolean input and result and distinguishes eager and by-name inputs.
[ByNameEmissionTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/ByNameEmissionTests.scala)
checks that the emitter rejects an unlowered parameter and an indirect by-name call.
This historical checkpoint covered syntax and signature representation only.

On the same host, `sbtn scalafmtAll` and `sbtn scalafixAll` passed. The first compilation
exposed three tests copying a removed signature field. The next exposed diagnostic
assertions comparing lists with vectors. Both sets of fixtures were corrected.
All 213 focused tests passed, followed by `sbtn testFull` with 3,161 library
tests and 9 CLI tests, no skips. `./tests/smoke/run.sh all` initially reported 7/8
after `nested-tco` printed checksum `6048` and `sbtn` timed out closing its connection.
The complete retry passed 8/8. After
`sbtn mmlcPublishLocal`, `mmlc run -b build/test-smoke tests/smoke/partial-fac1.mml`
printed `120`. Both `make -C benchmark clean` and `make -C benchmark mml` passed without
timings. `./tests/mem/run.sh all` passed 53/53 with address and leak checks.

Before elaboration, `mmlc ast mml/samples/by-name.mml` displayed the deferred parameter
and `mmlc ir mml/samples/by-name.mml` exited 1 with `UnloweredByName` on
`=> reading: Int`. See [feature verification](#feature-verification) for the runtime checks.

### Baseline evidence

The eager examples below were tested separately on `e1656aaa` with
`sbtn "run run -b <build-dir> <source>"` and default optimization.

### Module initializer capture regression

The compiler failed during code generation at the inner `x` on line 2 with
`Missing local binding or unresolved reference 'x'` and exited 1.

```mml
fn force(f: Unit -> Bool): Bool = f ();;
let result = { x: Bool -> force { x; }; } true;
pub fn main(): Unit = println (to_str result);;
```

Moving the same initializer into a function printed `true` and exited 0.

```mml
fn force(f: Unit -> Bool): Bool = f ();;
fn run(): Bool =
  let result = { x: Bool -> force { x; }; } true;
  result;
;
pub fn main(): Unit = println (to_str (run ()));;
```

Both programs must print `true`. In each, the closure passed to `force` must capture the
immediately applied lambda's parameter by ID.

### Eager shadowing regression

This program printed `true` then `false`. The generated LLVM IR returned `i1 1` from `shadowed`
and `i1 0` from `control`. Both must print `false` under the
[scoping rules](../../docs/language-reference.md#scoping). Renaming the unused
first parameter cannot change the meaning of the caller's second argument.

```mml
fn shadowed(): Bool =
  let x: Bool = false;
  { x: Bool, y: Bool -> y; } true x;
;

fn control(): Bool =
  let x: Bool = false;
  { a: Bool, y: Bool -> y; } true x;
;

pub fn main(): Unit =
  println (to_str (shadowed ()));
  println (to_str (control ()));
;
```

Keep both as runtime regressions. Add the deferred variant in
[finding 2](#high-priority) once argument elaboration is available.

## Risks / Notes

### Review corrections

- Library validation traversed a recursive callback alias indefinitely, skipped public
  specializations and treated some foreign imports as definitions. Check the concrete
  signatures before lowering, visit each alias ID once per path and exclude imports.
  The diagnostic points to the offending callback input.
- The type checker could lose the inferred type of an outer local when an earlier
  lambda parameter shared its name. It now keeps typed locals by resolved ID.
- The optimized loop validator rejected a synchronous wrapper calling a borrowing
  closure from the same iteration. It checks uses inside the wrapper while retaining
  the back-edge restriction.
- The editor grammar split `=>=` and could end a lambda annotation before a nested
  marked input. Longer operators and complete annotations have corpus coverage.
- Test corrections check capture and forwarding IDs, modes, source locations, the
  conditional wrapper, ownership guards and clone and destruction calls. Other changes
  clarify comments, share predicates and remove discarded reference-type reconstruction.

### Syntax checks

- Rewriting an immediate lambda to `BindOwnership` allowed an unused deferred argument to
  emit a call to `readline`. The emitter now checks the retained parameter and the first
  remaining input at each call. Regression tests cover both paths.
- A prefix operator on a constructor could be parsed as a type in a lambda body or
  following an explicit type argument. Speculative parsing now requires a following arrow
  for a marked first input. The parser retains the type error for a marked result
  even when it replaces the only arrow type in the call. The
  [syntax tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/grammar/ByNameSyntaxTests.scala)
  require a single diagnostic for both `choose (Int -> => Bool)` and
  `choose (Int -> Int) (Int -> => Bool)`.
  Reversed markers retain both flags and the annotation, so a consuming identity
  function gets the marker-order error without a spurious borrowed-return error.
- Local native declarations now receive the same check as module declarations, including
  unused generic locals. Generated parameters of partial applications keep the modes
  of their remaining inputs. Grouped alias summaries retain nested markers.

### Eager closure and binding checks

- A borrowing closure stored by a module initializer can outlive its local environment.
  [Ownership analysis](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala)
  checks stored results and function returns for this escape. The
  [semantic tests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/OwnershipAnalyzerTests.scala)
  cover direct and aliased returns, move closures and global reads.
- The generated initializer for a move closure returned through a local binding destroyed
  its environment before storing it. Module storage now transfers the result out of local
  cleanup. Direct, aliased and conditional results remain callable.
- A nested closure calling its enclosing recursive function omitted the function's local ID.
  The nested closure now captures the recursive binding. The function itself does not
  need a self capture. Its recursive reference borrows the active environment. A nested
  move closure that retained this reference could outlive the environment. Both borrowing
  and moving outer functions now reject that transfer when they capture local values.
- When one branch moved a string and the other selected a borrowed alias, branch cleanup
  freed the owner before the module stored the alias. Each branch now checks the result's
  dependencies against the owners it frees before the scopes merge.
- Unit values and known static callable captures occupy no payload slot. Constructed
  compiler inputs with missing bindings bypassed the scope check. Both cases now report
  the missing ID before the emitter omits their storage.
- Name-based ownership lookup rejected a valid move of an outer string when an inner
  parameter borrowed a string of the same name. With two consuming parameters, the move
  could instead suppress cleanup of the inner string and leave two owners of the outer one.
  Ownership and cleanup now follow the same binding ID as the emitted capture.
- A reference to a global `Unit` exposed an invalid LLVM `load void`. Module initialization
  preserves effects without allocating or loading storage for `Unit`.

### By-name design review

Six specialists reviewed the design against the compiler and tests. Independent static
verification confirmed all 14 findings. The [baseline examples](#baseline-evidence)
reproduce the first two with ordinary eager arguments.

The first checkpoint covers findings 1 and 2. The [native export restriction](#native-library-exports)
addresses finding 3. The [feature checks](#feature-verification) cover the remaining design findings.
The numbered notes below record the original review and its acceptance criteria.

Keep the [direct lambda rewrite order](#direct-lambda-applications). Parameter identity
survives the rewrite. The risks arise when later phases collect captures, rebuild signatures,
and look up values. The [separate String cases](#ownership-and-lifetime) remain valid for
known callers. Finding 3 covers callers outside the module.

#### High priority

1. **Module initializer captures.** [Capture analysis](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/CaptureAnalyzer.scala)
   starts every initializer with an empty local scope. The [ordinary closure](#module-initializer-capture-regression)
   captures the immediate parameter. For `let result = { x: Bool -> true and x; } true;`,
   verify that the generated wrapper captures the local ID and the program returns `true`.
   Repeat with a module-level `x` and expect no local capture.

2. **Shadowing.** The [eager case](#eager-shadowing-regression) and its explicit closure
   control must read the caller's `x`. This by-name variant must also return `false`.

   ```text
   fn test(): Bool =
     let x: Bool = false;
     { x: Bool, => y: Bool -> y; } true x;
   ;
   ```

   Nesting the applications places wrapper creation inside the scope of the inner `x`.
   [Local emission](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/codegen/emitter/expression/Applications.scala)
   and [capture lookup](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/codegen/emitter/ExpressionCompiler.scala)
   use resolved IDs. Assert both the generated capture's ID and the runtime result.

3. **Exported functions need a result ownership contract.** Exporting
   `pub fn inspect(=> p: String): Unit = println p;;` would admit callers the compiler cannot see.
   The [closure representation](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/codegen/emitter/package.scala#L856)
   carries only function and environment pointers. The
   [ownership check](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala#L2032)
   compares known targets. With no local callers, an external owned result could leak.
   With only allocating local callers, cleanup could free an external static result.
   Rejecting foreign declarations leaves exports uncovered. Enforce the
   [temporary restriction](#native-library-exports) when building native libraries.

#### Medium priority

4. **A reusable partial application can become single-use.**
   [Direct lambda lowering](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/DirectLambdaApplication.scala#L31)
   records transferred capture IDs before by-name elaboration.
   [Partial-application elaboration](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/PartialApplicationElaborator.scala#L107)
   can retain those IDs even if the wrapper parameter becomes borrowing. Reclassify
   captures using the wrapper's ownership. Call the result twice with fresh allocations
   and retain a negative control that actually transfers a captured value.

5. **A consuming use needs proof of literal provenance.** Printing `"hi"` only borrows it. Passing
   `p ()` to a consuming parameter requires proof that the result can supply ownership.
   [Callable analysis](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/CallableValues.scala#L258)
   cannot prove a named formal returns literals from one observed caller alone.
   The [Stage 1 plan](#wrapper-and-result-ownership) keeps the existing proof requirement.

6. **Explicit generic type arguments have a separate parser path.** The
   [grouped argument parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/generics.scala#L88)
   recognizes the marker in `identity (=> Bool -> Bool)`. The [syntax tests](#syntax-checkpoint)
   verify the parameter mode after parsing and resolution.

7. **A pure operand hides premature evaluation of a function factory.** For a by-name
   `f` producing an `Int -> Int`, use `f (mark 1)`, which lowers to `(f ()) (mark 1)`.
   [Staged calls](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala#L1903)
   evaluate supplied operands before invoking the callees. Require the trace
   `1 → factory → body`, with each effect occurring once.

8. **Grouping assertions depend on the phase.**
   [AlphaOpTests](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/AlphaOpTests.scala#L362)
   expects bare right operands in the final semantic tree. Correct wrappers would break
   those assertions. Check precedence and associativity before by-name elaboration,
   then check wrapper placement separately.

9. **The last parameter takes a different rewrite path.**
   [The final unary signature](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/DirectLambdaApplication.scala#L45)
   is rebuilt separately from `LocalBindings.bind`. The
   [ascribed direct call](#direct-lambda-applications) tests that path with a deferred
   final parameter.

#### Low priority

10. **Keep `=>` contextual.** It is a valid
    [symbolic operator](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/identifiers.scala#L25).
    The compiler distinguishes `{ => x }` with a declared prefix operator from
    `{ => x -> x }` with a by-name parameter. Repeat this check in the editor grammars.

11. **Give signature construction one owner.** The parser, type checker, protocol
    selection and direct lambda rewrites each build callable signatures.
    The AST type model pairs declared types with modes and distinguishes an explicit
    `=> body: Unit` from the
    [synthesized eager Unit input](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/ast/types.scala#L93)
    of a nullary function.

12. **Include the memory model in Stage 3.** Its
    [partial application rules](../../docs/memory-model.md#partial-applications)
    say supplied expressions run at creation. Explain when the wrapper is created and
    when its body runs. Contrast the [eager Unit case](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/PapCreationTest.scala#L127)
    with an unused by-name partial application. Only the eager case should signal.

13. **Scalar capture copies the value.** The wrapper around `int_to_str n` stores a
    copy of the `Int` in its stack environment. The closure can be borrowed while
    [borrow dependency analysis](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala#L1362)
    excludes the scalar. Each invocation still produces a fresh owned string.

14. **Test results that differ from the left operand.** Correct effect traces alone
    can miss an operator that always returns the left value. Require `true and false`
    to return `false` and `false or true` to return `true`, with both operands traced
    once in order. [Existing execution coverage](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/codegen/CallExitBlockTests.scala#L162)
    already exercises this distinction for `or`.

## Signoff

- Agreed design includes `=> ~a` marker order, matching evaluation modes in callable
  types, explicit protocol instance markers and [direct thunk forwarding](#argument-adaptation-and-parameter-use).
  Keep evaluation mode on `FnParam` and in `TypeFn` through type checking. Elaborate
  afterward, wrapping each new deferred expression once and invoking thunks on value reads.
- The [native export restriction](#native-library-exports) and
  [wrapper and result ownership](#wrapper-and-result-ownership) are settled.
  Execution requires no further design approval within this scope.
- Feature signoff covers the compiler, Boolean operators, samples, editor support,
  documentation and tests, including the [syntax correction](#syntax-checks).
- Historical document update only: signed off for local commit and squash delivery to
  `dev-2026-03-21-lambdas`.
- Historical evidence: the task-definition-only errand received signoff and local commit
  authorization on 2026-09-10; that authorization does not cover feature implementation.

## Task Working Memory

The Boolean operators use the general by-name mechanism. The non-capturing
tail-recursive fallback has static review coverage because execution can select
the direct entry.

[ByNameElaborator](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ByNameElaborator.scala)
runs on specialized executable members before capture refresh and partial application.
The checked source module supplies editor queries and native library validation.
Loop validation allows synchronous borrowing arguments and checks the back edge
separately. The [feature checks](#feature-verification) cover the operators, callable
integration, ownership and tooling.

All six specialists completed the combined review. Fresh verifiers checked 38 claims.
All confirmed findings received [corrections](#review-corrections). The approved
single review round used direct verification for the fixes, including the final
parser correction. Host checks, installed samples, library probes and editor
tests passed. No findings remain open.

## Implementation constraints

### Ownership of the wrapper and its result

The [wrapper borrowing rule](#wrapper-and-result-ownership) keeps the wrapper reusable
when each invocation supplies a fresh result. Copying the source parameter's `consuming`
flag onto the generated formal would require the caller to transfer the wrapper itself.
Test two consuming reads of `to_str n` and rejection of even one attempted transfer
from a wrapper that borrows a bound string.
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

In `while pred body`, [forward both incoming thunks](#argument-adaptation-and-parameter-use)
unchanged across the recursive call.

In `build_vertical_wall`, the right operand of `and` is a new expression, `wx < width`.
Its wrapper captures two locals and must finish any reads before the loop reuses their
storage. With default tail-call optimization, the loop validator rejects an inline capturing
lambda with `NonLocalLoopBorrowClosure` but permits a named iteration-local borrow closure
as a synchronous call argument. Preserve the escape checks and run the existing `astar2`
smoke fixture with default optimization in Stage 1.
[Smoke program](../../tests/smoke/astar2.mml) ·
[Loop validator](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/codegen/emitter/FunctionEmitter.scala)

### Callable types, lowering, and editor behavior

- **Generic functions.** Preserve source signatures on the checked templates retained by
  `FnMonomorphizer`. Lower executable instances before partial-application elaboration
  and refresh captures after generating wrappers. The existing capture refresh on concrete
  members can serve this purpose. Verify both signatures with a generic higher-order call.
  [Semantic pipeline](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/compiler/SemanticStage.scala)
- **Hover and highlighting.** Preserve the source type and evaluation mode by resolved
  parameter ID. For `=> pred: Bool`, hover must show a by-name `Bool` and semantic tokens
  must classify `pred` as a parameter. Check both the declaration and a use. The generated
  `Unit -> Bool` thunk must stay invisible to the editor.
  [Hover lookup](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/lsp/AstLookup.scala) ·
  [Semantic tokens](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/lsp/SemanticTokens.scala)

### Acceptance checks

- **Callback compatibility.** Reject both directions of mode mismatch through aliases,
  assignments, higher-order calls and generic inference. Accept matching signatures
  and explicit lambda adapters. Check that specialization keys distinguish modes.
  [Type compatibility](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/TypeCompatibility.scala) ·
  [Generic inference](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/GenericInference.scala) ·
  [Specialization](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/FnMonomorphizer.scala)
- **Protocol instances.** Test missing and extra `=>` markers with and without explicit
  parameter types. Check that selection and instance checking agree on the signature.
  A matching implementation that ignores its by-name argument must skip its effects.
  [Protocol selection](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ProtocolSelection.scala) ·
  [Instance checking](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ProtocolChecker.scala)
- **Marker syntax.** Accept `=> ~a: String` and reject `~ => a: String`.
  Parse, print, and reparse
  `Int -> => (Unit -> Bool) -> Bool` to verify that the marker stays on the second outer
  parameter. The declaration and arrow-type grammars need separate coverage.
  [Declaration parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/members.scala) ·
  [Arrow-type parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser/types.scala)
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
