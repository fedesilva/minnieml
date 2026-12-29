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
3. [x] **complete** — Settle the
   [last review](#review-of-the-callback-recursion-and-native-struct-checks) before the
   borrow analysis is redesigned.
   1. [x] **complete** — Install the corrected compiler. Run the smoke checks, the
      memory fixtures and the benchmark build with it.
      [Results](#host-and-installed-compiler).
   2. [x] **complete** — Run the Linux suites on AArch64 and x86-64.
      [Results](#linux-execution).
   3. [x] **complete** — Add the missing tests: the rule that a function stays unknown when
      one of its alternatives is unknown, and the two compile-time corrections. Show that the
      tests for a conditional with a nested callback fail without that behavior.
      [Evidence](#tests-added-after-the-review).
   4. [x] **complete** — Review the corrections independently before function summaries
      replace the call handling, and fix what the review confirms.
      [Results](#review-of-the-corrections).
   5. [x] **complete** — Fix [open findings](#open-findings) 4, 7, 8, 9, 11, 17 and 18.
      [Results](#open-findings-fixed).
4. [x] **complete** — Replace call handling in the borrow analysis with
   [function summaries](#function-summaries-for-the-borrow-analysis).
   1. [x] **complete** — Settle the design in the
      [spec](../../docs/brainstorming/language/array-borrow-checker.md).
   2. [x] **complete** — Implement function summaries and replace the call handling, following
      the [plan](#implementation-plan).
   3. [x] **complete** — Close open finding 13: the analysis ends on the three confirmed
      shapes and on the program that crashes, each with a test.
   4. [x] **complete** — Close open finding 14: a recursive function can call the functions
      in an array parameter, with a test.
   5. [x] **complete** — Close open findings 5 and 17, each with a test: analysis time stays
      bounded on repeated calls, and a refused write gives one error. Finding 5 has other causes,
      which the Author accepted.
   6. [x] **complete** — Compare verdicts with the current compiler over the review programs
      and generated programs, and list every difference. [Results](#comparison-with-a472b33c).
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

- **Status:** ready_for_signoff
- An array of structs replaces records packed by hand into arrays of scalars.
- The A* samples keep heap entries in `Array HeapEntry`, and the
  [animated A*](../../mml/samples/astar3_animated.mml) keeps its events in `Array Event`.
  The [ray tracers](../../mml/samples/raytracer.mml) keep a row of pixels in `Array Vec3`.
  The [n-body benchmarks](../../benchmark/nbody.mml) keep the planets in `Array Body`.
  Their outputs match the versions with packed arrays.
- N-body at 50,000,000 steps on Apple M5, mean of five runs. Both print the reference
  energies, and a 1,000-step run is clean under ASan.

  | Program | Packed doubles | `Array Body` |
  |---|---|---|
  | `nbody.mml`, unchecked | 925 ms | 921 ms |
  | `nbody-safe.mml`, checked | 922 ms | 880 ms |

The editor grammar reads `Array X` types, array literals, `xs.[i]` and `xs.![i]`.
`tooling/zed/test.sh` passes on its 13 reference programs.

### Function summaries for the borrow analysis

- **Status:** in_progress. The design and the plan are approved. The code is written and awaits the
  Author's review.
- **Spec:** [Array borrow checker](../../docs/brainstorming/language/array-borrow-checker.md). It
  expands this section with examples and expected verdicts. Where the two differ, the spec
  decides. It differs on how applications are told apart, where a growing path is cut, how
  nested closures share a name, which checks get conditions and how functions without a known
  caller are handled.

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
- A refused write between arrays of functions gives one error, without the second one of open
  finding 17.
- Analysis time stops growing exponentially with call depth and with callbacks that capture
  each other.
- Verdicts of recursive functions can differ in either direction. The current analysis
  checks a recursive call again with its actual arguments when they overlap in a new way,
  and it pairs every capture of one callback with every capture of the next. A summary
  keeps each input apart and approximates by the cut above and by one name for the results of
  all rounds. [Choices 4 and 5](#choices-for-the-author) have the valid programs that are
  refused for this reason.

#### Open points

The [decisions table](../../docs/brainstorming/language/array-borrow-checker.md#decisions)
of the spec holds the settled points, and its
[open questions](../../docs/brainstorming/language/array-borrow-checker.md#12-open-questions) are
for the implementation to answer. This also remains:

- The programs that change verdict. Verification lists each one with a test. A valid
  program that becomes rejected needs a correction or the Author's decision.

**Verification.** Keep the expectations of `ArrayBorrowTests`. Compare verdicts with the
current compiler over the review programs and over generated programs, and explain every
difference. Run the generated programs that are accepted with sanitizers. Measure analysis
time on the exponential and non-terminating cases.

#### Implementation plan

- **Approval:** granted, for all checkpoints without a stop between them.
- **Signoff:** granted by the Author on 2026-12-29, after the open risks were decided one by one.

**Progress.**

- **Reference:** the compiler of `a472b33c`, the comparison programs and `verdicts.py` are in
  `tmp/summaries-impl/`. `mmlc-new` there runs the compiled classes without installing them, after
  `snapshot.sh`.
- **A:** `ArrayBorrowAnalysis.scala` evaluates each body once per combination of argument kinds.
  `BorrowSource.scala` holds the names of owners and the coverage of a borrow by a write,
  `BorrowValue.scala` the values and their substitution, and `BorrowSummary.scala` the conditions
  and effects. A chain of 40 functions with four calls each takes 1.8 s in the ownership phase.
- **B:** calls to functions that a caller supplies.
  - An unknown call keeps its call stage, its function value and its arguments. When a caller
    knows the function, the ordinary check of that stage runs with the values filled in. This
    covers the other conditions of section 7 of the spec.
  - The result of an unknown call is one more input of the summary, named by its call expression.
  - A call whose summary has unknown calls gets an entry of its own in the worklist, so closures
    that run each other reach a fixed point.
  - A closure that contains a closure of its own lambda carries one merged environment per lambda.
- **C:** the full suite passes, 3,786 and 9 tests without a cached result. Every expected result of
  the spec has a test in `ArrayBorrowCallTests`, with findings 13, 14 and 17.
  - An error that only some callers cause names the first call that causes it.
  - An error at a new name is hidden when the use that handed over the same borrow is an error too.
  - `ArrayBorrowAnalysis.escapes` finds the parameters and new values that can outlive their
    function. `EscapeTests` covers it. No compiler phase uses the answer yet.
- **D:** implemented and reviewed.
  [Comparison](#comparison-with-a472b33c) and [checks](#checks-of-the-function-summaries).

- **Sample:** `mml/samples/array-borrows.mml` shows what the borrow checker accepts and its limits.
  Each block that it lists as refused was tried on its own.
- **Parser fix, ordered by the Author on 2026-12-29:** the sample took about 7 s to parse.
  `sequencedExprP` parsed every statement after a `;` twice. A `let` contains the rest of its block,
  so a statement followed by a `let` could double the work. The line is also on `main`. Each
  statement is parsed once now, and the sample takes about 0.5 s. Four tests in
  `ParenthesizedExpressionWorkTests` count the parser's steps. They fail with the old line.
- **Found by the comparison, corrected:** a captured function without a value at hand counted as an
  unknown one. That refused valid programs in which a function inside a recursive function calls
  it. It also lost writes, so this wrong program was accepted:

  ```mml
  let words = ["old"];
  fn fire_all(fs: Array (Unit -> Unit)): Unit = @metal:ffi;;
  pub fn main(): Unit =
    fn poke(): Unit = words.[0] = "new";;
    let old = words.[0];
    fire_all [~{ poke (); }];
    println old;    // reads a released string
  ;
  ```

- **Found by the generated programs, corrected:** a round of the evaluation replaced a summary
  instead of adding to it, against section 6 of the spec. The compiler did not finish on a plain
  recursion that swaps two arrays:

  ```mml
  fn swap(a: Array String, b: Array String, n: Int): Unit =
    let s = b.[0];
    if n > 0 then swap b a (n - 1);;
    a.[0] = "new";
    println s;      // refused, because the recursive call writes b
  ;
  ```

  Rounds only add now. A function outside a recursion is evaluated after everything that it calls.

- **Found by the code review, corrected:** six kinds of wrong program were accepted. The
  compiler of `a472b33c` refuses all of them. Each kind has tests in `ArrayBorrowCallTests` or
  `RecursiveCallableOwnershipTests`.

  | Accepted before the correction | Cause |
  |---|---|
  | `let r = f 1; r.[0] = "new";`, where `f` returns a module array that the caller borrows from | The write to `r` was dropped with the name of the result |
  | A returned closure lends its captured array to a function that writes it | The array had no name outside the function that created it |
  | A borrow of `r.left.[0]` used after a write to `r.right.[0]`, where native code returns `r` | Two fields always counted as separate arrays. Native code can put one array in both |
  | `after store (P 1)`, where `after` uses the struct after `store` moved it | A new struct without a name had no owner |
  | `run { show q; } q`, where `run` moves its second argument and then calls the closure | A closure did not say which structs it holds |
  | A public function passes its callback to itself and to `run`, and no code in the module calls it. The callback can consume a string that `run` still owns | The callback counted as known because the function passes it to itself, so the unknown callback was not reported |

  ```mml
  let words = ["old"];
  fn get(i: Int): Array String = words;;
  fn clear(f: Int -> Array String): Unit = let r = f 1; r.[0] = "new";;
  pub fn main(): Unit =
    let old = words.[0];
    clear get;
    println old;    // reads a released string
  ;
  ```

- **Found by the review of those corrections, corrected:** two of the six corrections were
  incomplete. The compiler of `a472b33c` refuses these programs too.

  | Accepted before the correction | Cause |
  |---|---|
  | The callback of a returned closure calls the closure again, which writes the array that the callback borrows from | The array that the closure owns had one name for each view of the closure |
  | The same with the closure in a struct field | The callback took that array for a local one of its own and dropped the write |
  | A public function passes its callback to itself through `if c then g; else g;` | The conditional counted as a value from elsewhere, so the callback counted as known |

  An array that a closure owns now has one name in every function. This also refuses a wrong
  program that `a472b33c` accepts: the second call goes through a helper function.

- **Found by the review of that name, corrected:** three kinds of wrong program that `a472b33c`
  accepts too.

  | Accepted before the correction | Correction |
  |---|---|
  | `hs.[0].run { ... hs.[0] = other; ... }`: replacing the slot destroys the closure that runs. AddressSanitizer reports a use after free in three such programs | A call of a closure in a slot cannot replace a slot of that array |
  | `h.run { a: Array String -> let s = a.[0]; f h; println s; }`: an unknown or native `f` receives the struct and can run its closure, which writes its array | The writes to arrays that closures own count for functions found by type |
  | The same with a closure that only lends its array to its callback | Unknown code can pass a function of its own, which counts as unknown |

  An independent review of these corrections found no wrong program that they newly accept. Three
  narrower forms stay accepted, as in `a472b33c`. Each needs code outside the module. They are
  entries 21 to 23 of [Metal safety](metal-safety.md), and entry 24 is an older one.

- **Installed compiler:** built from the working copy on 2026-12-29 at 09:44, with all
  corrections above. The build that the Author installed at 00:38 that day accepts the wrong
  programs of the tables above and does not finish on the recursion that swaps two arrays.

#### Comparison with a472b33c

Generated programs run in an interpreter that says whether they read a released element or run a
destroyed closure. Each set has the number of programs in brackets.

| Programs | Wrong, accepted before | Wrong, accepted now | Valid, accepted before | Valid, accepted now |
|---|---|---|---|---|
| Closures that own arrays and are called again from their own callback (900 each) | 18 | 0 | 604 | 591 |
| The same, with slots replaced while a closure runs (900 each) | 129 | 0 | 606 | 550 |
| Results of supplied functions, returned closures, struct fields (1,200 each) | not run | 0 | 1,131 | 1,131 |
| Calls, callbacks and recursion (3,800 wrong, 1,900 valid) | not run | 0 | 1,765 | 1,780 |

Of the valid programs, 70 are newly refused:

- 51 replace a slot while a closure from that array runs, as in
  [choice 11](#choices-for-the-author).
- 14 have two closures of one function, which count as owners of one array, as in choice 10.
- 4 also call a closure from a struct field or a slot, which is found by type, as in
  [open finding 1](#open-findings).
- 1 has a closure that is never called and that would read a released element. The refusal is
  correct. When the closure is called, `a472b33c` gives the same errors.

Another 15 are newly accepted. `a472b33c` did not finish within 60 seconds on 13 of them and
refused two. Ten of the 15 run clean with AddressSanitizer. Code generation refuses the other
five: "Borrow closure on a loopified path must stay iteration-local".

The 6,005 programs of the earlier reviews and tests, and variations of them, with a limit of 60
seconds. The verdicts of `a472b33c` come from an earlier run with a limit of 10 seconds:

| Before | Now | Programs |
|---|---|---|
| accepted or refused | the same | 5,791 |
| no answer or a crash | accepted | 85 |
| no answer | refused | 74 |
| refused | accepted | 27 |
| accepted | refused | 1 |
| accepted | a crash, only in the comparison | 2 |
| no answer or a crash | no answer or a crash | 25 |

- The newly refused program replaces the slot of a closure while the closure runs. AddressSanitizer
  reports a use after free when `a472b33c` compiles it.
- 96 of the 112 newly accepted programs run clean with AddressSanitizer. One is an endless
  recursion. The other 15 cannot be built into a program that runs: six have no `main`, seven call
  a native function that does not exist, and two reach the limit of code generation above.
- The comparison checks many programs in one process, and a few crash only there. Both compilers
  accept the two programs above when they run alone.
- Of the last 25, 19 are deeply nested or very long literals, types, calls or lists of `let`, four
  have the chain of conditionals of [open finding 5](#open-findings), and two have callbacks that
  wrap each other. Those two get an answer alone, after 9 s and 37 s.
- The compared build lacks the last edits after the fourth review, which change no verdict.
- All 274 samples keep their verdicts. `stack_depth_1000_lets.mml` overflows the stack of the
  comparison with both compilers.

#### Checks of the function summaries

macOS arm64, 2026-12-29.

- `sbtn testFull`: 3,878 of 3,888 tests passed in low power mode. The other ten reached their time
  limits of 5, 20 and 31 seconds. Their seven suites passed at normal power, 363 of 363 tests.
- `./tests/smoke/run.sh all`: 8 of 8.
- `sbtn mmlcPublishLocal`, then the memory fixtures with AddressSanitizer and LeakSanitizer: 54 of
  54. `make -C benchmark clean` and `make -C benchmark mml` built 27 targets.
- Linux AArch64, in a container: 828 of 828 selected tests. Emulated Linux x86-64: the same 828 in
  batches of 559, 54, 26, 60, 45 and 84.
- Five rounds of `code-review`, the last four only for corrections. The fourth found no wrong
  program that the change newly accepts, and its low findings are corrected. The fifth reviewed
  those corrections and is clean. It named one comment line of 101 characters, which is corrected.

The new code replaces the old code in place. There is never a second analysis behind a switch.
Between checkpoints A and C some tests fail; each checkpoint lists which ones and why. No
compiler is installed until C passes the whole suite.

**Kept from the current analysis:** the rules for one body, the lookup of functions in slots and
fields, module values, native calls, releases, array initializers and the filter that skips
modules without element borrows. **Removed:** `Folded`, `foldCopies`, `Call`, `identify`,
`bounded`, the recursive `Summary` and the evaluation of a callee's body at each call.

1. **Reference.** Keep a copy of the compiler built from `a472b33c` under `tmp/` and record its
   verdict and time for the programs of the earlier reviews. Add a test for each row of the
   spec's expected results that has none. Rows that change verdict get their test in the
   checkpoint that changes them.
2. **A: functions without function values.** Inputs as unknowns, writes, results, conditions,
   substitution at a call, groups evaluated in rounds, the cut of growing paths and the numbers
   for local arrays. The summary types and substitution go in a file of their own, with unit
   tests. Done when the tests without callbacks or closures pass, and `f10` of finding 5
   compiles without exponential growth.
3. **B: function values.** Applications, names for results and for closures passed as arguments,
   the shared name of nested closures, unknown and native functions, and functions read from
   slots with the correction for finding 14. Done when the tests with callbacks and closures
   pass, and the programs of findings 13 and 14 have the expected verdicts.
4. **C: the other conditions and the errors.** The checks of section 7 of the spec, one summary
   per combination of argument kinds, escapes, hidden repetitions, the call named in the error
   and finding 17. Done when the whole test suite passes and every row of the expected results
   has a test. The replaced code is gone.
5. **D: comparison.** Compare verdicts and times with the reference compiler over the review
   programs and over generated programs. Explain every difference. Run accepted generated
   programs with AddressSanitizer. Run the smoke, memory and benchmark builds and the Linux
   suites. Update the memory model and the compiler design document.

Checkpoints B and C cover steps 4.3 to 4.5 of the checklist, and D covers 4.6. Each checkpoint
ends with `post-chores` and a `code-review`.

**Cases for the Author.** Record a small program that shows the case, take the choice that never
accepts a wrong program, add it to [the list](#choices-for-the-author), and continue, when

- a program that reads released memory is accepted;
- a valid program that is accepted today is refused, outside the cases that the spec allows;
- an evaluation does not end, which includes open question 2 of the spec;
- the design needs a rule that the spec does not have.

**Limits.** Every compile of a probe or review program has a time limit of 10 s, and the
comparison runs at checkpoint D, not after each edit.

#### Choices for the Author

Each entry has a small program, the choice, the reason for it and the alternatives. Where the
spec gives no answer, the choice never accepts a wrong program.

1. **How a summary treats a function parameter (checkpoint B).**

   ```mml
   fn around(f: Array String -> Unit): Unit =
     let ys = ["local"];
     let s = ys.[0];
     f ys;
     println s;
   ;
   ```

   - **Choice:** the approved design. `around` has one summary, which says that it applies `f`
     to `ys`. Each caller fills in `f`.
   - **Alternative:** one summary for each function that callers pass, such as one for
     `around put`. The function is then always known. Names for the results of unknown functions
     and numbers for local arrays are not needed. By hand, it gives the expected verdict on the
     programs of the spec with swapped arguments and with local arrays in a recursion.
   - **Cost of the alternative:** a chain of functions that wraps a callback twice per level
     needs a summary for each wrapped closure, so it stays exponential. The approved design has
     one summary per function there, unless the closure is passed to an unknown function.

2. **Two lookups outside the borrow analysis (checkpoint A).**

   ```mml
   fn f1(a: Array String, b: Array String): Unit = f0 a b; f0 b a; f0 a a; f0 b b;;
   ```

   - **Finding:** the exponential time of open finding 5 has three causes. The borrow analysis is
     one. `CallableValues.lambdas` follows every caller of an array parameter to find functions,
     and `OwnershipAnalyzer.staticResultOrigins` follows every discarded result into its callee.
   - **Choice:** correct both. The lookup skips values whose type is not a function. The origin of
     an argument is worked out only when the result uses it. Neither is meant to change a verdict.
   - **Alternative:** leave the ownership analysis as it is, as the design says. The borrow
     analysis is then fast, but `f12` still does not finish in 60 s on a busy machine.

3. **What is known about the result of an unknown function (checkpoint B).**

   ```mml
   struct P { x: Int };
   fn store(f: P -> P, p: P): Array P =
     let r = f p;
     [r];
   ;
   ```

   - **Gap in the spec:** if `f` returns a copy, `[r]` is valid. If `f` returns `p` itself, `r` is
     a borrowed struct and `[r]` is refused. The body of `store` cannot tell. The same question
     arises when a result leaves its block or its function while it can hold a borrow.
   - **Choice:** each check that depends on such a result becomes a condition on that result, and
     is decided when `f` is known.
   - **Alternative:** the one in entry 1, where `f` is always known.
4. **Local arrays inside the results of a recursion (checkpoint B).**

   - **Gap in the spec:** numbers tell the local arrays of one condition apart. A result has one
     name for all rounds, so it cannot say which round's array it borrows.
   - **Choice:** such a result can borrow the array of any deeper round. A valid recursive program
     can be refused, as in decision 1. The compiler of `a472b33c` accepts this one:

     ```mml
     fn make(i: Int): Array String = [int_to_str i];;
     fn loop(f: Int -> Array String, k: Int): Unit =
       let r = f k;
       let s = r.[0];
       if k > 0 then loop f (k - 1); ;    // releases a different r
       println s;                         // refused
     ;
     pub fn main(): Unit = loop make 2;;
     ```

     With `make` called by name instead of through `f`, it is accepted. A second program, in which
     native code returns part of a local array, is refused in the same way. Both have a test.
   - **Alternative:** a name for each round, which would not end.

5. **A callback that lengthens its own argument (checkpoint B).** This answers open question 2 of
   the spec.

   ```mml
   struct Node { words: Array String, children: Array Node };
   fn walk(node: Node, k: Node -> Unit, n: Int): Unit =
     if n > 0 then walk node { m: Node -> k m.children.[0]; } (n - 1);
     else k node;
     ;
   ;
   ```

   - **Gap in the spec:** the path is cut where an input of the recursive call is replaced. Here
     the call passes `node` itself, and the callback adds `children.[]` in every round, so the
     summary of `walk` never stopped growing.
   - **Choice:** the same cut applies to everything that a recursive call produces, also through
     the functions that it runs. The path becomes "everything below the argument", here `node`.
   - **Effect:** valid recursive programs can be refused, as with the approved cut. The comparison
     with the previous compiler found one kind that was accepted before. With this callback in
     `walk`, each round writes only below the element that it passes on:

     ```mml
     { m: Node -> m.words.[0] = "new"; k m.children.[0]; }    // refused at m.children
     ```

     From the second round on, the element and the write are both "somewhere below `node`", so
     they cannot be told apart. Cutting at a deeper position does not help, because both are cut.
   - **Alternative:** check a callback relative to its own argument, before the argument is
     replaced by a cut path. This changes the design, so it waits for the Author.

6. **When a repeated error is hidden (checkpoint C).**

   ```mml
   fn f(src: Array String, a: Array String, b: Array String): Unit =
     let s = src.[0];
     a.[0] = "new";
     let t = s;           // refused by f xs xs ys
     b.[0] = "again";
     println t;           // refused by f xs ys xs
   ;
   ```

   - **Choice:** the words of decision 5. With both calls in `main`, only `let t = s` is reported.
     The error at `println t` appears after the first one is corrected.
   - **Alternative:** hide it for each call apart. `main` then gets both errors at once, but every
     condition has to carry the earlier writes too.

7. **What counts as an escape (checkpoint C).**

   ```mml
   fn first(~a: Array Int): Array Int = a;;
   pub fn main(): Unit = let xs = first [1]; println (int_to_str (length xs));;
   ```

   - **Choice:** `a` escapes from `first`. The array `[1]` does not escape, because `main` creates
     it and it never leaves `main`.
   - **Native code:** a value escapes when native code consumes it, except in the function that
     releases values of its type.
   - **Unknown functions:** the spec counts a value that moves to one. That does not happen today,
     because the ownership analysis lets a call consume only when the function is known.

8. **Two parts of one value (checkpoint D).**

   ```mml
   struct Halves { left: Array String, right: Array String };
   fn use(r: Halves): Unit =
     let s = r.left.[0];
     r.right.[0] = "new";
     println s;
   ;
   ```

   - **Gap in the spec:** it decides this inside `use`, because both parts have one owner. Native
     code can return a struct with one array in both fields, and `s` is then released.
   - **Choice:** the use is a condition. A caller that passes a value from native code gets the
     error. Every other caller is accepted, because MML code cannot put one array in two fields.
   - **Alternative:** trust that native code does not share arrays between fields, and record the
     case under [Metal safety](metal-safety.md).

9. **Which call an error names (checkpoint C).**

   ```mml
   fn apply(f: Array String -> Array String -> Unit, a: Array String, b: Array String): Unit =
     f a b;                       // the error names this call
   ;
   pub fn main(): Unit =
     let xs = ["a"];
     apply copy_first xs xs;      // and not this one
   ;
   ```

   - **Gap in the spec:** the call that supplies the arrays is in `main`, and the call that runs
     `copy_first` is inside `apply`. The spec does not say which one the message means.
   - **Choice:** the innermost call, `f a b`.
   - **Alternative:** the call in `main`, which is where the program has to change.

10. **Two closures of one function that own arrays (checkpoint D).**

    ```mml
    fn make(): (Array String -> Unit) -> Unit =
      let ys = ["old"];
      ~{ g: (Array String -> Unit) -> g ys; };
    ;
    fn poke(h: Holder): Unit = h.run put;;
    fn use(h: Holder, k: Holder): Unit =
      h.run { a: Array String ->
        let s = a.[0];
        poke k;            // writes another array
        println s;         // refused
      };
    ;
    pub fn main(): Unit = use (Holder (make ())) (Holder (make ()));;
    ```

    - **Gap in the spec:** it does not say how `use` names an array that a stored closure owns.
    - **Choice:** one name for each captured binding. The program is valid and is refused.
      `a472b33c` refuses it with `k.run put` in place of `poke k`. It accepts this form, and also
      the wrong program with `poke h`.
    - **Also:** `escapes` counts a value as leaving its function when it is stored in an array that
      only a local closure owns. No phase uses that answer yet.
    - **Alternative:** a name for each call of `make`. A closure in a struct or an array is found
      by its type and not by its call, so the name would only help closures that stay in variables.

11. **Replacing the slot of a closure that runs (checkpoint D).**

    ```mml
    fn count(n: Int): (Unit -> Unit) -> Unit = ~{ g: (Unit -> Unit) -> g (); println (int_to_str n); };;
    pub fn main(): Unit =
      let fs = [count 1];
      fs.[0] { fs.[0] = count 2; };    // refused at fs.[0]
    ;
    ```

    - **Gap in the spec:** it says when an element borrow ends, and not that a call uses its closure
      until the end.
    - **Choice:** refuse every call of a closure that can replace a slot of its own array, also when
      nothing is used afterwards. This program runs without an error today, because the closure
      reads `n` before the callback. Its environment is released while it runs.
    - **Cost:** a handler in an array cannot replace itself or another handler of that array.
      Functions without captures can, with the exceptions in
      [open finding 22](#open-findings), which `a472b33c` accepts.
    - **Alternative:** refuse it only if the closure uses an array or a string that it owns after the
      write. A captured number then depends on the order in which the generated code reads it.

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

These runs were made on 2026-12-28, before function summaries. The
[checks of the function summaries](#checks-of-the-function-summaries) cover the current code.
The full host run, the smoke checks, the installed compiler, the memory fixtures and the
benchmark build are for the code of `a472b33c`. The focused run, the language
server checks and every bullet after the benchmark build were made on an earlier build.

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
`sbtn "scalafmtAll; scalafixAll; testFull"` passed 3,704 library tests and 9 driver
tests on 2026-12-28. `./tests/smoke/run.sh all` passed all eight checks.
`sbtn mmlcPublishLocal` installed the compiler built from the working copy.

The installed language server accepted 42 programs and rejected 67 as expected.
Go to Definition found the expected parameter at all 50 cursor positions across
checked and unchecked reads and writes, nested indexes and calls inside brackets.
The positions include the argument to `length` inside a literal.

- `./tests/mem/run.sh all` passed all 54 fixtures with AddressSanitizer and
  LeakSanitizer enabled.
- `make -C benchmark clean` followed by `make -C benchmark mml` built 27 targets.
  Checked and unchecked sieve, quicksort, matrix multiplication and n-body programs
  agreed. All six matrix variants returned `-286176` and 12-queens returned 14200.
  The sieves found 664,579 primes and the quicksorts returned the median checksum 32767.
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

Both runs are for the code of `a472b33c` and were made on 2026-12-28. Native Linux
AArch64 passed all 690 selected tests. Emulated Linux x86-64 passed the same 690 in batches of
421, 54, 26, 60, 45 and 84.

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

- **Status:** finished, not clean. Twenty findings are confirmed. The branch corrects
  fifteen. Tests in the working copy cover one more. Four are open.

The review covered the changes to callback, recursion and native struct handling since the
preceding review. Six specialists read the change. A separate reviewer tested each claim on
the reviewed build and on the build before the change. The corrections had an independent
[review of their own](#review-of-the-corrections), which reopened two rows. Both are fixed.

| Finding | Effect | State |
|---|---|---|
| A helper that receives a merged closure loses the closure's writes | Reads a freed element | Corrected. Test "a helper that calls a closure nested by recursion keeps the closure's writes" |
| A second merge drops the closures of an earlier merge | Reads a freed element | Corrected. Test "a second recursion keeps the writes of a closure nested by the first" |
| A call through a function field of a native struct loses the function's writes to module arrays | Reads a freed element | Corrected. Tests "a function in a native struct field writes to a module array when called ..." |
| Two callbacks that capture each other overflow the compiler's stack when a helper receives one | Compiler crash | Corrected. Test "a helper can call one of two callbacks that capture each other" |
| A closure that captures an element is taken for a function read from a slot | Valid program rejected | Corrected. Test "a closure that captures an element is not itself read from an array" |
| A native call that receives functions in a struct or array applies the writes of every function of that type | Valid program rejected | Narrowed to the functions that the module uses as values. Test "a native call runs only functions that the module uses as values" |
| The rest of a block counts as a function that a native argument can hold | Valid program rejected | Corrected. The review of the corrections found the same error for generated bindings. Tests "a native call does not run the scope of a generated binding" and the previous one |
| Native calls that receive tables of functions make the analysis grow factorially | Compile time | Corrected. The review of the corrections found the same growth when a registered function makes a native call itself. Seven such functions are checked in 2 s. Tests "6 functions registered with native code in one function are analyzed in time" and "7 functions registered with native code by each other are analyzed in time" |
| A chain of conditionals over one merged callback doubles the work per line | Compile time | Corrected. Ten lines are checked in 2.1 s, as before the change. Test "a chain of ten conditionals over one nested callback is analyzed in time" |
| The documents say that native code runs only the functions it receives | Wording | Corrected in the memory model and the compiler design |
| The documents say that a raw pointer in a returned struct is never tracked | Wording | Corrected in both documents. [Metal safety](metal-safety.md) lists the case |
| The comment on merged closures says that a nested call always takes the effects of the active call | Wording | Corrected |
| The header of the third ray tracer describes several row arrays written in `main` | Wording | Corrected, with the header of the fused variant |
| No test notices a conditional that loses a merged callback | Test gap | Tests "a conditional keeps a nested callback in its ... branch" added. Each fails when the conditional keeps the merged closures of only its other branch |
| The test named for the cost of callbacks that capture each other asserts no cost | Test gap | Renamed "a recursion keeps the writes of callbacks that capture each other" |
| The analysis never ends when a callback that captures an array, an element of it and another variable goes to a recursive helper | No result; such programs compiled before the analysis followed local recursive functions | [Open finding 13](#open-findings) |
| The analysis never ends when recursion moves storage between two owners with an extra step | No result | Open finding 13 |
| A recursion that passes an array of functions along and calls its elements is rejected | Valid program rejected | Open finding 14 |
| A module that reaches non-scalar slots only through function values from native code is not analyzed | An expired borrow goes unreported | Comment corrected. Behavior: open finding 15 |
| No test covers the rule that a function stays unknown when one of its alternatives is unknown | Test gap | Five tests added |

A build of the corrected analysis gave the intended
verdict on the 126 programs of the seven behavior findings it corrects. Of 900
generated programs with recursion, callbacks and borrows held across calls, the build accepted
286. The 237 of them that were run finished without a report from AddressSanitizer or
LeakSanitizer. The generator has not reproduced a known defect of the reviewed build, so this
is weak evidence.

The review records, their programs, the batch checker and the program generator are under
`tmp/claude-array-review/`, which is untracked.

#### Tests added after the review

Seven tests in `ArrayBorrowTests` cover the gaps that the review found.

- Two tests pass a function chosen by a conditional to `array_init`, with a public parameter
  in either branch. Three tests call a function chosen by a conditional, where a cloned
  array of structs supplies the function in either branch or supplies the struct that holds
  it. Each test rejects the unknown alternative and accepts the same program with known
  alternatives.
- Seven changes to the analysis each make at least one of the 211 tests fail: keeping the
  unknown mark of only one side of a conditional (two changes), ignoring the mark at a call,
  ignoring it at `array_init`, setting it only for a function without a target, and keeping
  the merged closures of only one side of a conditional (two changes). The last two fail the
  tests for a conditional with a nested callback, one branch each.
- The programs of the two compile-time tests take more than 60 s on the reviewed build and
  2 to 4 s on the corrected build.
- The chain of conditionals still costs more per line on the corrected build: ownership
  analysis takes 2.2 s for ten lines and 12 s for twelve. Open finding 5 covers it.

The mutation tool and the test programs are under `tmp/subtask-3-3-probes/`, and the Linux
logs under `tmp/linux-runs/`. Both are untracked.

### Review of the corrections

- **Status:** finished. The findings of this review and of the reviews of its fixes are fixed,
  withdrawn or listed as open.

The review confirmed 47 of 49 claims about the corrections and the added tests. Most are
comments, names and missing tests, which the working copy corrects. The others changed what
the compiler does:

| Finding | Effect | Fix |
|---|---|---|
| A function in a native struct that is read from an array was called with no effects | Reads a freed element | The analysis marks every value that can be part of an array slot, and tests that mark at the call |
| A closure handed through a helper twice before it re-enters a recursion | Compiler crash, or no result | Merged closures are kept in one form. A crash on a harder program is [open finding 13](#open-findings) |
| Registered functions that make native calls themselves | Compile time: 70 s for six functions | The writes of stored functions are computed once per type. Six functions take 2 s |
| The scope of a generated binding, or a local function that is only called and released, counted as a function that native code can run | Valid program rejected | Only functions used as a value count |

The 986 review programs were compiled with the committed code and with the working copy, with
limits of 6 s and 10 s for each. 19 programs that had no result have one: 17 are accepted,
and two that replace a borrowed element are rejected. One valid program that was rejected is
accepted. The other verdicts agree. 34 programs still reach the limit.

Of 700 generated programs that mix array elements with new values, 339 are accepted and run
without an AddressSanitizer report. The other 361 are rejected. At least 222 of those are valid
and are refused only because of [open finding 19](#open-findings).

Each rule in the analysis that the review questioned or the fixes added was removed on its
own, to see whether a test notices. Removing a rule that marks a slot, keeps a function
unknown or decides which functions native code can run makes a test fail or never end. Eight
removals go unnoticed:

- Six concern merged closures. Four of them were also run on 963 review programs, and no
  verdict changed, although three to eight programs reached the time limit. Function
  summaries remove this code.
- One keeps only writes to module and native storage from a function in a slot.
- One leaves out the scope of a binding, which only saves time.

The fixes then had an independent review of their own. It confirmed 15 findings:

- Four were caused by the fixes. A small valid recursion took more than 60 s, an earlier
  rejected statement hid an escaping element, a type parameter that no operand could supply
  lost its error, and an escape from a function also refused the calls on its result.
- Three were older and near the fixes. A closure that owns a value and is only called
  counted as a function that native code can run, a partial application of a borrowed element
  gave two errors, and so did an undefined name in a generic call.
- One is the crash in [open finding 13](#open-findings).
- Seven concern tests, repeated code and comments.

All but the crash are fixed, and each behavior has a test. Five more reviews
followed, each limited to the edits since the one before:

- The second found that a partial application could take a borrowed function out of an array,
  so that its environment was released twice. The corrections had caused it. The borrow
  analysis now reports the escape itself, and the first review's other corrections stand.
- The second also found the false rejection of [open finding 19](#open-findings), which is
  older. A fix for it accepted programs that read freed memory. The third review found one
  form and the fourth another, and the last version took a small recursion from 7 s to more
  than 60 s. **That fix is withdrawn.** The programs that read freed memory are now tests.
- The fifth, of the withdrawal, found an older error:

  ```mml
  let r = (let ys = if b then supply (); else [int_to_str 1];; ys.[0]);   // supply is native
  println r;      // read freed memory when b is false; now rejected
  ```

  The analysis knew `ys` only as native storage, which never expires. Such a variable now also
  counts as storage of its own. Of 108 enumerated programs of this kind, the build without the
  fix accepts 34 that read freed memory, and the fixed build accepts none.
- The sixth found no error in that fix. It found an older one at the native boundary, which is
  number 19 in the [Metal safety inventory](metal-safety.md#accepted-and-can-read-freed-memory).
- The remaining findings concern tests, names and comments, and are fixed.

### Open findings fixed

The working copy fixes these open findings, each with a test unless noted.

- **4:** a function and a top-level `let` with one name are a duplicate definition, also when
  the function is a standard one.
- **7:** a borrowed element given to a consuming parameter and a wrong argument inside an
  array operand give one error each, at the operand.
- **8:** `[] == [1]` reports the mismatch only.
- **9:** not a defect. After `let y = x`, where `x` is expired, the error is at `x`. Using
  `y` repeats nothing.
- **11:** works in the four forms that were tried. One is a test.
- **17:** the memory model says that an array of plain functions cannot be cloned. The other
  part is [still open](#open-findings).
- **18:** the four unused emitter functions and the type checker guard are removed. The
  operator example in the style guide uses `and`, which is defined for every operand. The
  name kept for array clones has a purpose: the editor resolves the written operator with it.

## Risks / Notes

### Open findings

No finding below reads or writes invalid memory in MML code alone. Finding 15 depends on
what native code does. Findings 13, 14 and 17 describe the compiler of `a472b33c`. They are
corrected with [function summaries](#function-summaries-for-the-borrow-analysis), and
the part of finding 5 that concerns calls and recursions.

Findings that predate the array work are [QA misses](qa-misses.md).

1. **A call through an array element can be refused because of another array.**

   Two functions can have the same type and different rules:

   ```mml
   fn plus1(x: Int): Int = x + 1;;      // can be called any number of times
   ~{ x: Int -> (take s) + x }           // can be called once: the call uses up s
   ```

   Both are `Int -> Int`. The type does not say which kind a value is. So for a call
   through a slot, the compiler finds out which functions the slot can hold. It does not
   track each array. It takes every function that the module puts into any array of that
   element type.

   ```mml
   fn take(~s: String): Int = println s; 1;;
   fn plus1(x: Int): Int = x + 1;;
   fn stash(~s: String): Unit =
     let ys = [~{ x: Int -> (take s) + x }];   // a once-only closure, never called
     println "stashed";
   ;
   pub fn main(): Int =
     let xs = [plus1];
     println (int_to_str (xs.[0] 1));          // refused
     0;
   ;
   ```

   `xs` only holds `plus1`, so the call is valid. The compiler refuses it with "Calling this
   function consumes its environment and requires ownership", because `ys` has the same
   element type. Without `stash` the program compiles. The limit never accepts an invalid
   program.
   **Accepted and shelved.** No fix in this task. The
   [memory model](../../docs/memory-model.md#array-element-borrows) lists the limit. The
   `many` and `once` call modes planned in the
   [memory model evolution](../../docs/brainstorming/mem/types-modes-effects-discussion.md)
   remove the lookup by element type.
2. **A function read from a cloned array cannot be called.**

   The compiler knows which functions an array holds from the code that fills it. It does
   not look inside `Clone` instances, so it does not know what a cloned array holds.

   ```mml
   struct Holder { run: Unit -> Unit };
   fn hello(): Unit = println "hello";;
   instance Clone Holder =
     op ^(h) = Holder hello;;
   ;
   pub fn main(): Unit =
     let hs = [Holder hello];
     let gs = ^hs;                 // gs is a clone of hs
     let f = gs.[0].run;
     f ();                         // refused
   ;
   ```

   The error is "Callable alternatives must agree on consuming parameters". Two changes
   each make the program compile:

   ```mml
   let f = hs.[0].run;                                          // read the original
   let gs = array_init (length hs) { i: Int -> ^(hs.[i]); };    // clone slot by slot
   ```

   The [memory model](../../docs/memory-model.md#implementation-limitations) documents the
   limit and the second change, at the end of "Array element borrows".
   **Accepted** as a known limit.
3. **Releasing one closure can end a borrow that only another closure affects.**

   Releasing a closure releases what it captured. A captured value can have a destructor
   that writes to a global array:

   ```mml
   let words = ["old"];
   type Item = @metal:repr[mem=heap, free=drop_item] { tag: Int };
   fn drop_item(item: Item): Unit = words.[0] = "chan" ++ "ged";;   // writes to words
   ```

   A closure that captures an `Item` therefore writes to `words` when it is released. For
   a closure held in a struct field or an array slot, the compiler does not look up which
   closure it is. It assumes the destructors of every such closure in the module.

   ```mml
   fn other(): Unit =
     let it = Item 1;
     let f = ~{ println (int_to_str it.tag); };   // captures an Item
     f ();
   ;
   struct H { f: Unit -> Unit };
   fn use(): Unit =
     let s = "a" ++ "b";
     let h = H ~{ println s; };                   // captures only a String
     h.f ();
   ;
   pub fn main(): Unit =
     other ();
     let old = words.[0];
     use ();                                      // releases h and its closure
     println old;                                 // refused
   ;
   ```

   Releasing `h` cannot write to `words`: its closure holds only a string. The compiler
   refuses `println old` with "This array element borrow expired", because the closure in
   `other` captures an `Item`. With `println (int_to_str it.tag);` in place of that closure,
   the program compiles. The
   [memory model](../../docs/memory-model.md#implementation-limitations) states the rule
   in the paragraph that starts "Releasing a closure runs the destructors".
   **Accepted** as a known limit.
4. Fixed. See [open findings fixed](#open-findings-fixed).
5. **Ownership analysis can take exponential time.** Each function here calls the one before
   it four times, with its two arrays in a different order:

   ```mml
   fn f0(a: Array String, b: Array String): Unit = a.[0] = "new";;
   fn f1(a: Array String, b: Array String): Unit = f0 a b; f0 b a; f0 a a; f0 b b;;
   fn f2(a: Array String, b: Array String): Unit = f1 a b; f1 b a; f1 a a; f1 b b;;
   // and so on
   ```

   The compiler takes 3 s for `f7`, 5 s for `f8` and 46 s for `f10`. The analysis goes
   through the body of `f0` again for every way to reach it. A recursion with four or more
   borrowed arrays, or with three or more callbacks that capture each other, grows in the
   same way. An error inside nested array literals and reads doubles the time per level.
   [Function summaries](#function-summaries-for-the-borrow-analysis) analyze each body once,
   which removes the call and recursion causes. A chain of functions that wraps a callback twice
   per level stays exponential, by decision 6 of the
   [spec](../../docs/brainstorming/language/array-borrow-checker.md#decisions). Two more causes
   stay:

   - An error inside nested array literals: `let a = [[[ ... [not 1] ... ]]];` with 20 levels takes
     more than 60 s.
   - A chain such as `let k2 = if x > 0 then k1; else k1;;` over one callback. Each line doubles
     the time. Ownership analysis of ten lines takes 3.4 s, and 2.2 s in `a472b33c`. Samples show `ReturnOwnershipAnalysis` and `CallableValues.Origin.hashCode`,
     which goes through the same nested values again and again. The borrow analysis now spends
     more time in the second one.

   **Accepted** by the Author. These causes stay here as a note, with no correction in this task.
6. Moved to [QA-016](qa-misses.md#qa-016-a-partially-applied-lambda-literal-takes-an-argument-it-only-borrows).
7. Fixed. See [open findings fixed](#open-findings-fixed).
8. Fixed. See [open findings fixed](#open-findings-fixed).
9. Not a defect. See [open findings fixed](#open-findings-fixed).
10. Moved to [QA-018](qa-misses.md#qa-018-the-editor-finds-no-type-written-after-a-bare-name-or-a-literal).
11. Not a defect. See [open findings fixed](#open-findings-fixed).
12. Moved to [QA-019](qa-misses.md#qa-019-a-module-named-mml-can-collide-with-runtime-link-names).
13. **The analysis does not end, or the compiler crashes,** on some valid programs. When it
    does not end, the compiler prints nothing.

    ```mml
    struct Box { items: Array String, name: String };
    fn rep(f: Unit -> Unit, k: Int): Unit =
      if k > 0 then f (); rep f (k - 1); println "r";;
    ;
    pub fn main(): Unit =
      let box = Box [to_str 1] (to_str 2);
      let items = box.items;
      let n = length items;
      rep { items.[0] = to_str n; println box.name; } 2;
    ;
    ```

    `rep` calls itself with the callback. At each such call the compiler works out which of
    the callback's captured values the call can change. It pairs every captured value with
    every other one, so `items`, which is part of `box`, is also tried as an owner of `box`.
    The path to the storage gets one step longer each time and never repeats. Three kinds of
    program are confirmed: this one, a recursion that exchanges two structs while it descends
    one, and a tree walk whose continuation writes the node. Two more programs can belong
    here, because neither ends within the limits tried: a function that swaps two trees at
    each call (45 s), and a recursion that swaps two arrays and passes a closure through a
    helper twice (120 s).

    A recursion with two callbacks that are swapped and wrapped at each call can also crash
    the compiler with a stack overflow:

    ```mml
    fn run(f: Unit -> Unit): Unit = f ();;
    fn loop(n: Int, a: Unit -> Unit, b: Unit -> Unit): Unit =
      if n > 0 then
        loop (n - 1) { run { loop 0 b a; }; } { run { run { loop 0 a a; b (); }; }; };
        println "b";
      else a (); b ();
      ;
    ;
    pub fn main(): Unit =
      let xs = [int_to_str 11];
      loop 2 { xs.[0] = "new"; } { println "q"; };
    ;
    ```

    The analysis enters `loop` again for every new way in which the callbacks contain each
    other, one level deeper in its own stack each time. Merging the inputs of a call with
    those of the active calls after a few levels was tried. It does not end the analysis on
    these programs, and it changes the result of existing tests.
    [Function summaries](#function-summaries-for-the-borrow-analysis) remove the cause of both.
14. **A recursive function cannot call the functions in an array parameter.**

    ```mml
    fn run_all(fs: Array (Unit -> Unit), i: Int): Unit =
      if i < length fs then
        fs.[i] ();                 // refused
        run_all fs (i + 1);
      ;
    ;
    fn hello(): Unit = println "hello";;
    pub fn main(): Unit = run_all [hello] 0;;
    ```

    The error is "Callable alternatives must agree on consuming parameters". To know what
    `fs` holds, the compiler looks at every call of `run_all`. One of them is inside
    `run_all` and passes `fs` itself, and the compiler counts that as an unknown array. An
    inner recursive function that captures `fs` compiles:

    ```mml
    fn run_all(fs: Array (Unit -> Unit)): Unit =
      fn go(i: Int): Unit =
        if i < length fs then
          fs.[i] ();
          go (i + 1);
        ;
      ;
      go 0;
    ;
    ```

    Function summaries include the correction.
15. **A module is not analyzed** when it reaches its array elements only through functions
    that native code supplies.

    ```mml
    fn first(): Array (Int -> Int) -> String = @metal:ffi;;
    fn toucher(): Array (Int -> Int) -> Unit = @metal:ffi;;
    fn stored(): Array (Int -> Int) = @metal:ffi;;
    pub fn main(): Unit =
      let fs = stored ();
      let g = first ();
      let t = toucher ();
      let s = g fs;        // s can be part of an element of fs
      t fs;                // can replace that element
      println s;           // accepted, and should be refused
    ;
    ```

    The compiler first looks for a function in the module that can read or replace an array
    element, and skips the analysis if there is none. `g` and `t` are values from native
    code, so it finds none. With one unrelated native function that takes such an array, the
    same `main` is refused. The program was compiled only, not linked or run. This affects
    arrays of functions, of structs that hold functions and nested arrays of functions.
    [Metal safety](metal-safety.md) lists the case.
16. Fixed by five of the [tests added after the review](#tests-added-after-the-review).
17. **A refused write between arrays of functions gives a second error at a later call.**

    ```mml
    let fs = [hello];
    let gs = [bye];
    gs.[0] = fs.[0];       // refused: a borrowed element cannot be stored
    gs.[0] ();             // also refused, because of the line above
    ```

    The first error is right: "A borrowed array element cannot escape or supply ownership".
    The second, "Callable alternatives must agree on consuming parameters", disappears when
    the first is corrected. The call lookup is the one of finding 14, and function summaries
    replace it.
18. **The name `IntrinsicImpl`** marks the bodies that the compiler supplies, and only arrays
    use it. **Decided:** the name stays.
19. **A value that is an array element in one branch and a new value in the other is refused.**

    ```mml
    fn test(xs: Array String, b: Bool): Unit =
      let y = if b then xs.[0]; else int_to_str 1;;
      println y;      // refused, but valid
    ;
    ```

    When `b` is true, `y` borrows the element. When `b` is false, `y` owns a new string, which
    is released at the end only in that case. The analysis does not see that condition. It
    takes the release for an attempt to release the borrowed element and reports "A borrowed
    array element cannot escape or supply ownership". The limit never accepts an invalid
    program. Cloning works: `if b then ^xs.[0]; else int_to_str 1;`.

    A whole array has a milder form of the same limit. Releasing `ys` also ends the borrow `w`,
    because `ys` can be `words`:

    ```mml
    let w = words.[0];
    let n = (let ys = if b then words; else [int_to_str 1];; println ys.[0]; 1);
    println w;        // refused, but valid
    ```

    A correct fix records, for each branch, which storage the value owns there, and keeps that
    through moves. Dropping only the error is not enough: the element could then be used after
    the new value is released. **Decided:** the program stays refused in the function summaries
    work. The [tracker](../tracker.md#future-task-candidates) lists it as a future task.

20. **A module whose file name starts with a digit does not build.** Out of scope: it has nothing
    to do with arrays. `pub fn main(): Unit = println "x";;` in `1st.mml` passes every compiler
    phase, and then LLVM stops:

    ```
    llvm-as: 1st-arm64-apple-macosx.ll:71:24: error: expected '(' in function argument list
    define internal void @1st_op.write.2(i8* %0, %struct.String %1) #0 {
    ```

    The module name is the start of each symbol, and an LLVM name without quotes cannot start with
    a digit. The same text in `st1.mml` builds.
21. **`array_new` refuses a valid closure because of another call.** Out of scope: `a472b33c`
    refuses it too, so function summaries did not cause it.

    ```mml
    fn inc(x: Int): Int = x + 1;;
    fn other(): Array (Int -> Int) = array_new 2 inc;;
    fn make(n: Int): Array (Int -> Int) = array_new 2 ~{ x: Int -> x + n; };;    // refused
    ```

    The error is "An array initializer must be reusable and supply an independent owned value for
    each slot". Without `other`, `make` compiles. It also compiles with
    `array_init 2 { i: Int -> ~{ x: Int -> x + n; }; }`. Suspected cause: `array_new` receives a
    function without captures in one call and a closure that owns its captures in the other, and
    the compiler asks for one kind.
22. **Valid programs that `a472b33c` accepts and the function summaries refuse.** All give "This
    array element borrow expired". The limit never accepts a wrong program. The programs are in the
    [choices](#choices-for-the-author):

    | Program | Why it is refused | Choice |
    |---|---|---|
    | A recursion borrows from an array that a supplied function returns, calls itself, and then uses the borrow | The results of all rounds have one name, so the release of a deeper round's array counts for this one | 4 |
    | A recursion passes a callback that writes `m.words` and then goes to `m.children` | From the second round on, both are "somewhere below `node`" | 5 |
    | Two closures made by one function each own an array. A write to one array ends a borrow from the other | Both arrays have one name | 10 |
    | `fs.[0] { fs.[0] = count 2; }`: a closure in an array replaces its own slot, or another slot, and does not use its captures afterwards | A call uses its closure until it returns | 11 |

    Choice 11 also refuses functions without captures in three cases. `table.[0] 1` alone compiles:

    ```mml
    let table: Array (Int -> Unit) = [first];
    fn second(n: Int): Unit = println (int_to_str n);;
    fn first(n: Int): Unit = table.[0] = second; println (int_to_str n);;
    fn dispatch(f: Int -> Unit, n: Int): Unit = f n;;
    pub fn main(): Unit = dispatch table.[0] 1;;    // refused: `f` counts as unknown
    ```

    ```mml
    fn other(k: Int): Unit =
      let fs = [~{ n: Int -> println (int_to_str (n + k)); }];    // same element type
      println "other";
    ;
    pub fn main(): Unit = table.[0] 1; other 2;;    // refused: `table` could hold that closure
    ```

    ```mml
    let h = fs.[0];                          // fs = [plain], and `plain` has no captures
    h { fs.[0] = other; };                   // accepted
    let run = { h { fs.[0] = other; }; };    // refused: a captured `h` counts as unknown
    ```

    **Accepted** by the Author, as tracked limits.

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

- Workstream signoff: granted for checklist steps 3 and 4. Pending for the rest.
- Tracked item completion: pending.
- Commit authorization: granted for checklist step 4. Not granted for the remaining steps.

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

The findings of the [last review](#review-of-the-callback-recursion-and-native-struct-checks)
that belong to this step, those of the [review of the corrections](#review-of-the-corrections)
and the [open findings](#open-findings-fixed) of step 3 are fixed in commit
`a472b33c`. The host, smoke, memory, benchmark and Linux checks pass on it.

The Author accepted findings 2, 3, 5 and 22 as known limits, kept the name in 18, and left 19 for
a later task. Findings 20 and 21 are out of scope and only tracked. The
[function summaries](#function-summaries-for-the-borrow-analysis) are finished and signed off.
[Choices](#choices-for-the-author) 1 to 11 are open for discussion. The next action is the
Author's choice between steps 1, 2 and 5. Storage placement needs a separate plan.
