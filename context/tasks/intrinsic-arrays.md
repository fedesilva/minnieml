# Intrinsic arrays

## Metadata

- **Owner:** The Author
- **Status:** in_progress
- **Kind:** feature
- **Priority:** HIGH
- **Created:** 2026-11-07
- **Target Branch:** `dev/intrinsic-arrays`

## Execution Checklist

1. [ ] **in_progress** — Implement the [heap-backed array plan](#implementation-stages).
2. [ ] **in_progress** — Migrate programs and entry points, then remove the native array families.
3. [ ] **planned** — Settle the
   [last review](#review-of-the-callback-recursion-and-native-struct-checks) before the
   borrow analysis changes.
   1. [ ] **planned** — Install the corrected compiler. Run the smoke checks, the memory
      fixtures and the benchmark build with it.
   2. [ ] **planned** — Run the Linux suites on AArch64 and x86-64.
   3. [ ] **planned** — Add the missing tests: the rule that a function stays unknown when
      one of its alternatives is unknown ([open finding 16](#open-findings)), and the two
      compile-time corrections. Show that the tests for a conditional with a nested callback
      fail without that behavior.
   4. [ ] **planned** — Review the corrections independently before function summaries
      replace the call handling.
   5. [ ] **blocked** — Decide open findings 1 to 12, 15, 17 and 18: fix, track or accept
      each. Waits for the Author. [Metal safety](metal-safety.md) already lists finding 15.
4. [ ] **design** — Replace call handling in the borrow analysis with
   [function summaries](#function-summaries-for-the-borrow-analysis). Subtasks 2 to 5 start
   when the design is approved.
   1. [ ] **design** — Settle the [open points](#open-points) and get the design approved.
   2. [ ] **planned** — Implement function summaries and replace the call handling.
   3. [ ] **planned** — Close open finding 13: the analysis ends on the three confirmed
      shapes, each with a test.
   4. [ ] **planned** — Close open finding 14: a recursive function can call the functions
      in an array parameter, with a test.
   5. [ ] **planned** — Compare verdicts with the current compiler over the review programs
      and generated programs, and list every difference.
5. [ ] **in_progress** — Verify compiler behavior and ownership, review, and obtain signoff.
6. [ ] **design** — [Optimize storage placement](#storage-placement-optimization) after the heap-backed implementation.

## Problem

Separate monomorphic array types and operation families duplicate array behavior.
The language needs one intrinsic array type with an element type parameter, literals
and indexed access. Its operations can use the existing generic function system.

## Outcome

`Array T` provides element-aware construction, access, replacement, length, destruction,
and conditional cloning, with explicit ownership and borrow-validity rules.

## Scope

Follow the [intrinsic-array draft](../../docs/brainstorming/language/intrinsic-arrays.md).
Cover array types, literals, indexing, checked and unchecked operations,
element ownership, and migration from the existing array families.
User-defined generic types, general borrowed returns and [static bounds checks](static-array-bounds.md)
are separate work.
The initial implementation uses heap-backed storage. String unification is out of scope.
Storage placement optimization is a later subtask.

## Plan

Use [generic signatures](../../docs/brainstorming/language/intrinsic-arrays.md#intrinsic-signatures)
with [compiler-provided bodies](../../docs/brainstorming/language/intrinsic-arrays.md#intrinsic-implementations).
The forms `xs.[i]` and `xs.[i] = value` use the same declarations as explicit calls.
The generic function `length xs` returns the slot count. Arrays expose no fields.
[Indexing requires the dot](../../docs/brainstorming/language/intrinsic-arrays.md#indexed-access).
Both `f[x]` and `f [x]` pass an array literal to `f`. Literals use `Sequence`,
with optional internal lambda lowering. [Empty literals](../../docs/brainstorming/language/intrinsic-arrays.md#empty-literal)
call `array_empty ()` with the expected element type.

String literals follow [ordinary ownership promotion](../../docs/brainstorming/language/intrinsic-arrays.md#6-string-literals-in-owning-slots)
in array literals and calls with eager consuming parameters.

[`array_init`](../../docs/brainstorming/language/intrinsic-arrays.md#array-initialization)
is the only intrinsic for sized construction. It calls the reusable initializer
exactly once per index in ascending order and takes ownership of each non-scalar
result. Length zero returns an empty array without invoking the initializer.
A negative length or allocation-size overflow triggers a panic before allocation
or invocation.
The [by-name helper](../../docs/brainstorming/language/intrinsic-arrays.md#by-name-helper)
`array_new` delegates to `array_init` and evaluates its second argument once per slot.

Treat [element reads as projections](../../docs/brainstorming/language/intrinsic-arrays.md#element-borrows-are-projections).
Copy scalars and borrow all other elements, including scalar-only structs. Ordinary
functions cannot return a borrowed element. Checked and unchecked writes invalidate
all existing non-scalar element borrows from the affected array, regardless of index.
Reads leave borrows valid. A fresh read after a write is valid.

### Implementation stages

Implementation covers the heap-backed feature and migration through verification.
Workstream signoff and storage optimization remain separate.

1. Resolve the invariant element type, lower literals and indexing to typed calls,
   and specialize intrinsic bodies by identity. Check diagnostics, aliases, nested
   types, callbacks and application precedence.
2. Generate heap storage, access, conditional cloning and destruction. Verify bounds,
   evaluation order, zero-sized elements and initializer effects. Keep the storage
   pointer private.
3. Enforce projection lifetimes and replacement together. Identify storage by a
   resolved owner and a sequence of field or element projections. Each read starts
   a distinct borrow. A write to an array invalidates existing borrows below its
   element projection, including those retained in earlier arguments or captures.
   Substitute actual owners and arguments at calls. Preserve the order of writes
   and uses inside helpers and propagate writes back to the caller. Partial application
   binds arguments, invocation performs the operation. Account for recursive and
   indirect calls conservatively when a target or alias cannot be proved.
4. Switch the entry point, fixtures, samples and benchmarks. Preserve in-place fills.
   Remove the native array families and update the prelude and language documentation.
5. Use `xs.![i]` and `xs.![i] = value` for unchecked operations. The exclamation mark
   skips bounds checking only. Preserve evaluation order, ownership and borrow checking.
   Migrate deliberate unchecked calls, including computed indexes.
6. Run compiler, runtime, sanitizer, ABI and migration checks and independent review.

### Arrays of structs in programs

- **Status:** in_progress. The n-body benchmarks need a decision.
- An array of structs replaces records packed by hand into arrays of scalars.
- The A* samples keep heap entries in `Array HeapEntry`, and the
  [animated A*](../../mml/samples/astar3_animated.mml) keeps its events in `Array Event`.
  The [ray tracers](../../mml/samples/raytracer.mml) keep a row of pixels in `Array Vec3`.
  Their outputs match the versions with packed arrays.
- The [n-body benchmarks](../../benchmark/nbody.mml) pack seven doubles per body. With
  `Array Body` and unchecked access the cost is the same. With checked access the program
  takes about 6% more cycles, because each field read checks the index and, without
  [field mutation](struct-field-mutation.md), an update replaces the whole struct.

### Function summaries for the borrow analysis

- **Status:** design. The approach is chosen. The design needs approval before implementation
  planning.

**Problem.** The [borrow analysis](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ArrayBorrowAnalysis.scala)
evaluates a function body once per call, with the values of that call's arguments.

- A recursion that wraps its callback on every call never repeats a call, so the analysis
  merges closures of one lambda that nest in their own captures. Three consecutive reviews
  found programs accepted because this merge lost a write.
- The effects of an active recursive call move to the new arguments by pairing every capture
  with every capture. The paths can then grow on each round without end
  ([open finding 13](#open-findings)).
- The work can grow exponentially with the depth of calls ([open finding 5](#open-findings)).

**Decision.** Keep the rule of the current analysis: a use is an error when a write between
the borrow and the use reaches the borrowed element, with the actual arguments of each call.
A call outside recursion is checked exactly, so its verdict does not change. The current
compiler and the review programs then serve as the reference for the new code. Every
difference is a defect in one of the two, or one of the
[expected differences](#expected-differences-from-the-current-analysis). The alternative was
a rule at each call that written storage cannot be shared between arguments. It needs less
machinery and reports at the call, but it changes the language rule and the expected result
of existing tests.

**Summary.** Each function body is evaluated once, with its parameters and captures as unknown
inputs. Its summary holds:

- *Writes:* the storage that the body can write or move, as paths from its inputs and from
  module values.
- *Result:* the paths and borrows of the returned value relative to the inputs, and the
  function that it returns, if any.
- *Conditions:* uses that are wrong only for some callers. A condition names the use, a
  borrow and a write made after that borrow began. Either the two have different inputs as
  owners, or the borrow came in with an argument. The use is an error when the write covers
  the borrow once the actual arguments are known.
- *Applications:* calls to a function that is itself an input, with their arguments. A borrow
  alive across such a call gets a condition on the writes of that call.

**Calls.** A call substitutes the actual arguments for the inputs of the callee's summary.
The writes apply to the caller's borrows in evaluation order. A condition with both sides
under one owner is decided: it is an error at its use, or it is dropped. A condition whose
owners are different inputs of the caller becomes a condition of the caller. A condition that
no call in the module decides is not reported.

**Function values.** A closure is the summary of its lambda, with the captures substituted
when the closure is created. It is flat: a captured function contributes its effects, or stays
an application of an input of the creating function. No closure holds another closure, so
nothing has to be merged. Applying a summary to a known function resolves its applications
with that function's summary. Functions read from slots, fields and native code keep the
current rules.

**Fixed point.** Functions that depend on each other form a group. A function depends on
the functions it calls, on the closures it creates and on the functions that a slot or field
it calls can hold. The summaries of a group start empty and are evaluated in rounds until
none changes. Substituting a finished summary is exact. Substituting a summary of the group
being evaluated cuts each resulting path at its second entry to a field, and the path then
covers everything below. The current analysis makes the same cut for recursive calls.
Applications are joined per call site. Every part of a summary is therefore a finite set. A
function has one summary per combination of the argument properties that change how its body
is checked, which are whether a struct without cleanup is borrowed, owned or a borrowed
element.

**Kept.** The rules inside one body for borrows, writes, moves and expiry, and those for array
initializers, releases, native calls and module values. The diagnostics and ownership analysis
do not change.

#### Expected differences from the current analysis

- The analysis ends on the programs of [open finding 13](#open-findings) and accepts those of
  open finding 14.
- Analysis time stops growing exponentially with call depth and with callbacks that capture
  each other.
- Verdicts of recursive functions can differ in either direction. The current analysis
  checks a recursive call again with its actual arguments when they overlap in a new way,
  and it pairs every capture of one callback with every capture of the next. A summary
  keeps each input apart and approximates only by the cut above. No program is known to
  change verdict for this reason.

#### Open points

- Whether a diagnostic also names the call that decided a condition.
- Whether a fixed limit on path length backs the cut at repeated fields.
- The programs that change verdict. Verification lists each one with a test. A valid
  program that becomes rejected needs a correction or the Author's decision.
- Whether a summary records that an array escapes, for
  [storage placement](#storage-placement-optimization).

**Verification.** Keep the expectations of `ArrayBorrowTests`. Compare verdicts with the
current compiler over the review programs and over generated programs, and explain every
difference. Run the generated programs that are accepted with sanitizers. Measure analysis
time on the exponential and non-terminating cases.

### Storage placement optimization

- **Status:** design; follows the initial heap-backed implementation.
- Determine when array backing storage can safely use the stack using size, lifetime,
  and escape information. Bound stack use and retain heap allocation when proof is absent.
- Preserve element ownership, destruction, and borrow semantics across storage choices.
- Verify local and escaping arrays, target-derived size and alignment, and element cleanup.
- Prepare a bounded implementation plan before starting this optimization.

## Verification

Cover type and syntax diagnostics, bounds, initialization, replacement, cleanup
and migration. Compare explicit and sugared calls, inferred and explicit type
arguments, partial applications and indirect calls.
Reject returning a borrowed string element directly or through an alias. Accept an
explicit clone or a copied scalar. Check that a write invalidates older borrows
through aliases and calls while allowing fresh reads.

### Host and installed compiler

The full host run includes the corrections from the
[last review](#review-of-the-callback-recursion-and-native-struct-checks). Every other
result in this section and under [Linux execution](#linux-execution) predates them. Those
results come from the reviewed code, which is also the installed compiler.

The focused run passed 1,948 tests across 80 suites with no skips. The tests
cover `length xs` as a generic function, including explicit types, aliases and
function values. They reject `xs.length` on arrays and calls to `array_length`
without a user declaration. String and record fields still resolve. The editor
resolves the type in `(length xs): Count` for hover, definitions, references
and highlighting.

An invalid index reports one error at its operand. Independent receiver and
replacement errors stay visible. Each written use of an expired element has its
own diagnostic. A scalar call chain 24 functions deep type checks alongside an
unrelated array, and calls with scalar signatures still propagate array writes.

On macOS arm64 (Clang 23.1.1, GraalVM JDK 25.0.4.1),
`sbtn "scalafmtAll; scalafixAll; testFull"` passed 3,633 library tests and 9 driver
tests on 2026-12-27. `./tests/smoke/run.sh all` passed all eight checks.
`sbtn mmlcPublishLocal` installed the compiler.

The installed language server accepted 42 programs and rejected 67 as expected.
Go to Definition found the expected parameter at all 50 cursor positions across
checked and unchecked reads and writes, nested indexes and calls inside brackets.
The positions include the argument to `length` inside a literal.

- `./tests/mem/run.sh all` passed all 54 fixtures with AddressSanitizer and
  LeakSanitizer enabled.
- `make -C benchmark clean` followed by `make -C benchmark mml` built 27 targets.
  Checked and unchecked sieve, quicksort, matrix multiplication and n-body programs
  agreed. All six matrix variants returned `-286176` and 12-queens returned 14200.
- Twenty migrated samples compiled and ran, including the help path of the animated
  A* demo. A* variants agreed on a custom wall and the ray tracers produced identical
  pixels at each resolution.
- In the [replacement example](../../mml/samples/mem/array-element-replacement.mml),
  writing slot 0 expired both `x` and `xx`, borrowed from slots 0 and 1. A fresh
  read of slot 0 remained valid. Cloning either value removed only its error.
  Cloning both printed `Fede`, `Silva` and `coco` at `-O0` and `-O3` with sanitizers.
- `python3 tooling/repro_lsp.py` resolved the score assignment in
  [A*](../../mml/samples/astar.mml) to the `init_g` parameter.
- At `-O0` and `-O3` with sanitizers, `length (make ())` called `make` once.
  A typed function value and `length Int rows.[1]` returned the expected counts.
  Unit slots, zero-length arrays and arguments with spaces, empty strings and UTF-8
  also produced the expected outputs.
- Checked and unchecked updates evaluated the receiver, index and replacement once,
  in that order, at both optimization levels. Deliberately changing the array contents
  or the expected recursion checksum made the corresponding test fail.

### Compiler timings

Each time is the median compiler phase duration from three fresh `mmlc ast -m`
runs on the macOS host. They apply to the two inputs below.

- Start with `fn f0(x: Int): Int = 0;;`. Define the next level as
  `fn f1(x: Int): Int = if x == 0 then f0 x + 1; else f0 x + 2;; ;`. Repeat
  with increasing suffixes, calling the preceding function in both branches. Add
  `fn other() = ["x"];;` and `pub fn main(): Unit = println "ok";;`.
  Ownership analysis took 94 ms at depth 16, 104 ms at depth 24 and 110 ms at
  depth 32. The baseline with repeated traversal of scalar calls and parameters
  took 1,452 ms at depth 16.
- For a `main` that binds a literal of 512 integer ones to `xs` and prints
  `to_str (length xs)`, type checking took 168 ms. With the field spelling and
  the original inference pass the same size took 1,475 ms.

### Linux execution

The Linux builders use Ubuntu Clang 20.1.8 and GraalVM JDK 25.0.4.1.1. They
execute the selected suites in containers, one architecture at a time. A run with all
suites scheduled together on emulated x86-64 had 17 timeouts. The grouped run
splits the same suite selection into six batches.

Native Linux AArch64 and emulated Linux x86-64 each passed all 425 selected
tests. The x86-64 batches passed 191, 54, 26, 30, 40 and 84 tests.

```sh
docker compose exec -T mml-linux-arm64 sbtn "testOnly \
  *AggregateAbiTests *LinkingTests *RuntimeTests *NativeTypeEmissionTest \
  *IntrinsicArrayExecutionTests *ArrayBoundsExecutionTests *DoubleArrayExecutionTests \
  *CallExitBlockTests *CloneExecutionTests *StringReturnTests *FunctionSignatureTest \
  *ArrayBorrowTests *IntrinsicArrayTests *SemanticTokensTests"

docker compose exec -T mml-linux-amd64 sbtn "\
  mmlclib / Test / testOnly *ArrayBorrowTests *IntrinsicArrayTests *SemanticTokensTests; \
  mmlclib / Test / testOnly *AggregateAbiTests *LinkingTests *FunctionSignatureTest; \
  mmlclib / Test / testOnly *RuntimeTests *NativeTypeEmissionTest; \
  mmlclib / Test / testOnly *IntrinsicArrayExecutionTests *DoubleArrayExecutionTests; \
  mmlclib / Test / testOnly *ArrayBoundsExecutionTests *CloneExecutionTests; \
  mmlclib / Test / testOnly *StringReturnTests *CallExitBlockTests"
```

Hosted validation is deferred.

### Review of the callback, recursion and native struct checks

- **Status:** finished, not clean. Twenty findings are confirmed. The working copy corrects
  fifteen; five are open.

The review covered the changes to callback, recursion and native struct handling since the
preceding review. Six specialists read the change. A separate reviewer tested each claim on
the reviewed build and on the build before the change. The corrections below have not been
reviewed.

| Finding | Effect | State |
|---|---|---|
| A helper that receives a merged closure loses the closure's writes | Reads a freed element | Corrected. Test "a helper that calls a closure nested by recursion keeps the closure's writes" |
| A second merge drops the closures of an earlier merge | Reads a freed element | Corrected. Test "a second recursion keeps the writes of a closure nested by the first" |
| A call through a function field of a native struct loses the function's writes to module arrays | Reads a freed element | Corrected. Tests "a function in a native struct field writes to a module array when called ..." |
| Two callbacks that capture each other overflow the compiler's stack when a helper receives one | Compiler crash | Corrected. Test "a helper can call one of two callbacks that capture each other" |
| A closure that captures an element is taken for a function read from a slot | Valid program rejected | Corrected. Test "a closure that captures an element is not itself read from an array" |
| A native call that receives functions in a struct or array applies the writes of every function of that type | Valid program rejected | Narrowed to the functions that the module uses as values. Test "a native call runs only functions that the module uses as values" |
| The rest of a block counts as a function that a native argument can hold | Valid program rejected | Corrected, same test |
| Native calls that receive tables of functions make the analysis grow factorially | Compile time | Corrected. Three to six registered callbacks are checked in 0.3 to 1.6 s. No test |
| A chain of conditionals over one merged callback doubles the work per line | Compile time | Corrected. Ten lines are checked in 2.1 s, as before the change. No test |
| The documents say that native code runs only the functions it receives | Wording | Corrected in the memory model and the compiler design |
| The documents say that a raw pointer in a returned struct is never tracked | Wording | Corrected in both documents. [Metal safety](metal-safety.md) lists the case |
| The comment on merged closures says that a nested call always takes the effects of the active call | Wording | Corrected |
| The header of the third ray tracer describes several row arrays written in `main` | Wording | Corrected, with the header of the fused variant |
| No test notices a conditional that loses a merged callback | Test gap | Tests "a conditional keeps a nested callback in its ... branch" added. Not yet shown to fail without the behavior |
| The test named for the cost of callbacks that capture each other asserts no cost | Test gap | Renamed "a recursion keeps the writes of callbacks that capture each other" |
| The analysis never ends when a callback that captures an array, an element of it and another variable goes to a recursive helper | No result; such programs compiled before the analysis followed local recursive functions | [Open finding 13](#open-findings) |
| The analysis never ends when recursion moves storage between two owners with an extra step | No result | Open finding 13 |
| A recursion that passes an array of functions along and calls its elements is rejected | Valid program rejected | Open finding 14 |
| A module that reaches non-scalar slots only through function values from native code is not analyzed | An expired borrow goes unreported | Comment corrected. Behavior: open finding 15 |
| No test covers the rule that a function stays unknown when one of its alternatives is unknown | Test gap | Open finding 16 |

The full host test run includes the corrections. The smoke checks, memory fixtures,
benchmark build and Linux runs do not. A build of the corrected analysis gave the intended
verdict on the 126 programs of the seven behavior findings it corrects. Of 900
generated programs with recursion, callbacks and borrows held across calls, the build accepted
286. The 237 of them that were run finished without a report from AddressSanitizer or
LeakSanitizer. The generator has not reproduced a known defect of the reviewed build, so this
is weak evidence.

The review records, their programs, the batch checker and the program generator are under
`tmp/claude-array-review/`, which is untracked.

## Risks / Notes

### Open findings

No finding below reads or writes invalid memory in MML code alone. Finding 15 depends on
what native code does. Each needs a decision to fix, track or accept it.

1. **Unrelated arrays of functions share one contract.** The analysis groups callable
   elements by element type. An indirect call can be rejected because another array holds a
   function with a different contract.
2. **A function read from a cloned array cannot be called.** The memory model documents it.
3. **Releasing an unknown closure** applies the destructors of every closure of that type, so
   it can end borrows that the actual closure cannot reach. The memory model documents it.
4. **A top-level `let length = 7`** gets no duplicate definition error. Its uses fail with
   unrelated errors.
5. **Ownership analysis can take exponential time.** The causes are calls that fan out over
   many levels, recursion with four or more borrowed arrays, and recursion with three or
   more callbacks that capture each other. An error inside nested array literals and reads
   also doubles the time per level.
   [Function summaries](#function-summaries-for-the-borrow-analysis) target the call and
   recursion causes.
6. **A partially applied lambda literal moves an owned argument**, although its parameter
   does not consume it. `{ a: Array Int, i: Int -> a.[i]; } xs` is rejected. It predates
   the array work and also affects strings and structs.
7. **Some mistakes give two errors:** a borrowed element passed to a consuming parameter,
   and a failed call used as an array operand. Both predate the array work.
8. **`[] == [1]`** reports the untyped array before the mismatch. An untyped array beside
   another error is not mentioned until that error is fixed.
9. **An expired element that was already reported** is not reported again when it is used
   through a `let` binding.
10. **The editor finds no type** written after a bare name or a literal, such as `x: Count`,
    for hover and navigation. A test pins the missing highlighting.
11. **A struct with only scalar fields** stays usable after it moves into an array inside a
    recursive call.
12. **A module named `mml`** can define functions whose link names collide with the runtime.
    It predates the array work and belongs to [module naming](module-name-collisions.md).
13. **The analysis does not end** on some valid programs, and the compiler prints nothing.
    A recursive call maps the storage of the active call to the new arguments by pairing
    every capture with every capture, and a path can then grow on every round. Three shapes
    are confirmed. The first is a callback passed to a recursive helper that captures an
    array, a borrowed element of it and any other variable, as in a depth-first graph walk
    with a local recursive function. Such programs compiled before the analysis followed
    local recursive functions. The others are a recursion that exchanges two structs while
    descending one, and a tree walk whose continuation writes the node.
    [Function summaries](#function-summaries-for-the-borrow-analysis) remove the cause.
14. **A recursive function that calls the functions in an array parameter is rejected** with
    "Callable alternatives must agree on consuming parameters". The lookup of the array's
    origin treats the recursive call as an unknown source. An inner recursive function that
    captures the array is accepted. Function summaries include the correction.
15. **A module is not analyzed** when only function values that native code supplies reach
    its non-scalar slots, and the compiler generated no clone function for an array with
    such slots. An expired or escaping borrow in it goes unreported. This affects arrays of
    functions, of structs that hold functions and nested arrays of functions. The programs
    were not linked or run. [Metal safety](metal-safety.md) lists the case.
16. **A rule has no test that fails without it:** a function stays unknown when one of its
    alternatives is unknown. Without the rule, three programs without native code use or
    free released memory and every borrow test passes. The tests for a conditional that
    carries a nested callback have not been run against code without that behavior.
17. **Seen during the review and not verified.** Some calls that were already rejected
    report the contract error twice. A type error can add an ownership error on valid code.
    `gs.[0] = fs.[0]` between arrays of functions can add a second contract error. `^fs` on
    an array of functions reports a missing `Clone` instance, which a program cannot supply.
18. **Leftovers in the code.** `emitSDiv`, `emitSub`, `emitMul` and `emitXor` in the emitter
    package have no callers. The style guide fixture under `tests/smoke` defines `%%` with a
    raw `srem` template, which is undefined for a zero divisor. A guard in the type checker
    on calls with a known function type and no expected type, and the name kept for array
    clone members in the monomorphizer, may have no effect. Whether the general name
    `IntrinsicImpl` should stay is undecided.

Storage that native code shares, keeps or returns is covered by
[Metal safety](metal-safety.md). [Compiler stack safety](compiler-stack-safety-and-traversal-cost.md)
covers the stack overflow on long expressions and literals.

[Integer arithmetic](defined-int-arithmetic.md) and the
[bounds check calls](array-bounds-check-freeze.md) are implemented on this branch. Their
task files still describe the work as open.

### Limitations and related work

Array reads share a projection path across indexes and get a distinct lifetime per read.
The [projection design](../../docs/brainstorming/language/intrinsic-arrays.md#draft-ownership-path)
also applies to [struct field mutation](struct-field-mutation.md).

A native struct cannot have an array field. The compiler rejects the declaration, and
[Metal safety](metal-safety.md) covers lifting the limitation. The analysis trusts raw
pointers that native code returns.

The [native array investigation](double-and-n-body.md#native-array-ownership)
documented duplicate owners and escaping data pointers. The intrinsic type exposes
neither the backing pointer nor a representation constructor. The tests exercise
both restrictions and independent storage after cloning.

The standard function `length` shares the top-level namespace with program functions.
An existing top-level helper named `length` conflicts with it. The migrated
ray tracers use `vec_length` and the string test helpers use `text_length`.

The language server reports an extra operator error for `xs.[true] + 1` with
`xs: Array Int` and for `read true + 1` with `fn read(x: Int): Int = x;;`.
Both report the type mismatch at `true`. A bad argument annotation can also
produce an unresolved argument diagnostic for both arrays and scalars, as in
`use 1: NoSuch` with `fn use(item: Int): Int = 0;;`. Compare these with the
[grouping diagnostics task](grouping-diagnostics.md) before deciding whether
the failures share a cause.

The language server supports workspace symbols but rejects the separate
`textDocument/documentSymbol` request in [the editor reproducer](../../tooling/repro_lsp.py).
This pre-existing limitation does not prevent definition lookup. Document symbols are
outside the array migration.

The wall calculation in [A* 2](../../mml/samples/astar2.mml), its
[smoke fixture](../../tests/smoke/astar2.mml) and [A* 3](../../mml/samples/astar3.mml)
can overflow the row number for arguments `1 2147483647 2`. The same arithmetic
predates the migration. Runs at O0 and O3 matched an empty wall. No invalid write
was observed. A separate decision is needed on limiting the loop to the grid height.

## Signoff

- Workstream signoff: pending.
- Tracked item completion: pending.
- Commit authorization: granted for the current state of the branch, with sync. It does
  not cover completion of the task or of a checklist step.

## Task Working Memory

The [language decisions](../../docs/brainstorming/language/intrinsic-arrays.md#decisions-for-the-author)
and initializer contract are settled. The implementation includes array type checking,
specialization, ownership analysis, code generation and command-line argument conversion.
The native array families and their support functions have been removed.

The migration covers checked and unchecked access in samples, benchmarks and fixtures.
Use `length xs` for arrays. String and struct fields keep their ordinary field syntax.
Generated references retain diagnostic spans without obscuring operand definitions or
semantic tokens. Reusable initializers cannot supply the same captured scalar-only
aggregate to multiple slots, including through deferred arguments.

The borrow analysis follows writes through callbacks chosen by a conditional or read from
a field or slot, functions passed to native code, recursive local functions and closures
that capture each other. Closures of one lambda that nest in its captures are merged into
one table of captures per lambda. `/`, `%` and shifts have defined results for every operand,
and the bounds check calls one cold failure function.

The [last review](#review-of-the-callback-recursion-and-native-struct-checks) is finished
and not clean. The working copy corrects fifteen of its twenty findings. The corrections
have not been reviewed. The installed compiler predates them.

The next action is the first open subtask of step 3 in the
[checklist](#execution-checklist): the checks on the corrected compiler. Approval of the
[function summaries](#function-summaries-for-the-borrow-analysis) design follows. The Author
decides the [open findings](#open-findings) and the n-body benchmarks. Storage placement
needs a separate plan.
