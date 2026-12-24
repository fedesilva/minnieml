# Double arithmetic, DoubleArray, and the n-body benchmark

## Metadata

- **Owner:** The Author
- **Status:** complete
- **Kind:** feature
- **Priority:** HIGH
- **Created:** 2026-12-23
- **Target Branch:** `dev/double-and-n-body`
- **External Reference (optional):** none

## Execution Checklist

1. [x] **complete** — Settle the [decisions](#decisions).
2. [x] **complete** — Stage 1 (a): Double literals `X.XD` and `.XD`, and `Num Double`.
3. [x] **complete** — Stage 1 (b): `FloatingPointMath`, `ToFixedString`, and the numeric
   converters.
4. [x] **complete** — Stage 2: `DoubleArray` native type and runtime functions, with
   ownership and memory tests.
5. [x] **complete** — Stage 3: [six n-body benchmarks](#stage-3-n-body),
   [executable optimization](#executable-internalization-before-optimization) and
   [module value emission](#module-value-linkage-and-storage).
6. [x] **complete** — [Double literal highlighting](#editor-highlighting)
   in Zed, Chrome, VS Code and Neovim.
7. [x] **complete** — Stage 1 (c):
   [prelude mirror and language reference](#prelude-and-language-reference).
8. [x] **complete** — [Move stdlib injection into `semantic.stdlib`](#stdlib-subpackage).
9. [x] **complete** — Review the [nine findings](#risks--notes) and settle their follow-up.

## Tags

- language
- codegen
- runtime
- benchmark

## Problem

`Float` and `FloatArray` use 32-bit values. N-body needs 64-bit arithmetic and storage
to reproduce the reference energies of −0.169075164 initially and −0.169059907 after
50,000,000 steps.

## Outcome

MML programs compute in Double: literals, arithmetic, comparisons, negation, math
functions, conversions, a monomorphic `DoubleArray`, and fixed-precision output.
The benchmark suite includes n-body in MML, C, Rust, and Go, all printing the
reference energies.

## Scope

- In scope:
  - Internalize linked executable definitions before the selected LLVM optimization
    pipeline. Preserve the library pipeline and run AddressSanitizer last when enabled.
  - Give non-public module values internal linkage and mark statically initialized
    values as LLVM constants. Leave constant folding to LLVM.
  - Double literals `X.XD` and `.XD`, such as `4.84143144246472090D` and `.01D`.
  - `Num Double`: `+ - * /`, comparisons, and unary negation.
  - A math protocol with `sqrt` and `fabs` for `Float` and `Double`.
  - Conversions to and from `Int` and `Float`.
  - Double output through `to_str` and a fixed-precision protocol for `Float` and `Double`.
  - `DoubleArray` with checked and unchecked get and set, length, destruction, and Clone,
    following `FloatArray`.
  - Language reference updates for the above.
  - [Standard library injection](#stdlib-subpackage) and its converter and math suites
    in `semantic.stdlib`.
  - Editor grammars that highlight Double literals: tree-sitter (Zed and the Chrome
    highlighter), VS Code, and nvim.
  - N-body programs listed in [Decisions](#decisions): 5 bodies, `dt = 0.01`,
    50,000,000 steps, energy printed before and after with 9 decimals.
  - Makefile build and timing targets for n-body, and an entry in the benchmark guide.
- Out of scope:
  - A polymorphic array type. [Intrinsic arrays](intrinsic-arrays.md) will replace the
    monomorphic families, including `DoubleArray`.
  - Exponent literal syntax. The n-body constants can be written in decimal form.
  - Implicit conversions between `Int`, `Float`, and `Double`.
  - Changes to `Float` semantics.
  - Running and reporting the comparison with Blood's
    [n-body](https://github.com/jkindrix/blood/blob/main/benchmarks/clbg/blood/nbody.blood).

## Decisions

1. **Math functions.** `sqrt` and `fabs` become members of a protocol with `Float` and
   `Double` instances. The `Float` instance keeps the current `llvm.sqrt.f32` and
   `llvm.fabs.f32` templates; the `Double` instance uses the `f64` intrinsics.
   Protocol name: `FloatingPointMath`.
2. **Fixed-precision output.** A protocol member `to_str_fixed(value: 'T, digits: Int): String`
   with `Float` and `Double` instances, backed by runtime functions that format with a
   given number of decimals. `to_str_fixed e 9` prints `-0.169075164`. A negative digit
   count is a runtime panic with a message: a panic is the only way MML reports this kind of
   error until enums arrive, at which point this becomes a returned error.
   Protocol name: `ToFixedString`.
3. **Conversions.** `int_to_double`, `double_to_int`, `float_to_double`, and
   `double_to_float`, matching `int_to_float` and `float_to_int`.
4. **N-body programs.** MML stores the bodies in one `DoubleArray` with seven fields per
   body, matching the array-of-structs C program. MML and C each have an unchecked and
   a checked version: `nbody.mml`, `nbody-safe.mml`, `nbody.c`, and `nbody-safe.c`.
   Rust and Go have one version each.
5. **Timing.** 3 warmups and 10 measured runs per program.
6. **Literal representation.** `LiteralDouble(value: Double)` is a separate node beside
   `LiteralFloat(value: Float)`; each literal node has one type.
7. **Buffer writes.** No Double-specific `Buffer` functions. `to_str` and `to_str_fixed`
   results can be written with the existing String operations.

## Stdlib subpackage

The compiler builds the standard library in
[`mml.mmlclib.semantic.stdlib`](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib).
The move preserves the injector names, declaration order, IDs, templates and ownership annotations.

| File | Declarations |
|---|---|
| `Types.scala` | `injectBasicTypes`, `stdlibTypeId` and `standardType` |
| `CommonFunctions.scala` | `injectCommonFunctions`, function builders and wrapper operators |
| `NumericConverters.scala` | Seven numeric conversions, including `int_to_int64` |
| `StringConverters.scala` | `int_to_str`, `float_to_str`, `int64_to_str`, `str_to_int`, `ToString` and `ToFixedString` |
| `Operators.scala` | `Num` and the free integer and Boolean operators |
| `Clones.scala` | `Clone`, its native helpers and instances |
| `Math.scala` | `FloatingPointMath` and its Float and Double instances |
| `ProtocolBuilders.scala` | Shared builders for protocols, signatures and instances |

The ownership phases use `semantic.CloneTargets` to look up Clone members.
The [converter and math suites](../../modules/mmlc-lib/src/test/scala/mml/mmlclib/semantic/stdlib)
use the same package as the injectors.

## Plan (Approval Gate)

The approved [execution checklist](#execution-checklist) covers Stages 1–3, editor
grammar support and the stdlib subpackage. Each stage and Stage 1 checkpoint has signoff.

## Verification

Stage 2 follows the [compiler checks](../coding-rules.md).

- macOS arm64, Clang and LLVM 23.1.1. `sbtn scalafmtAll` and `sbtn scalafixAll` pass.
  Eight focused suites pass 116 tests, including field access and construction for all
  four array types, 24 index failures and a separate missing-storage case.
  `./tests/smoke/run.sh all` passes 8/8. `sbtn testFull` passes 3,082 library and 9 CLI
  tests with no failures, errors or skips.
- At O0 and O3, constructing each array from the `length` and `data` of an empty array
  created with `ar_*_new 0` produced length zero in all four cases. AddressSanitizer and
  leak detection reported no errors. This check used only null pointers.
- Linux ABI verification for the Stage 2 runtime ran before the field access and constructor
  changes. Linux arm64 (native) and Linux amd64 (emulated on arm64) each passed 49 tests
  with Ubuntu Clang and LLVM 20.1.8. Both ran the C aggregate fixtures at O0 and O2,
  the sanitized clone and DoubleArray programs at O0 and O3, and the bounds failures.
  Run the following for each builder, setting `arch` to `arm64` or `amd64`.

  ```sh
  docker compose exec -T "mml-linux-$arch" sbtn "testOnly \
    mml.mmlclib.codegen.AggregateAbiTests mml.mmlclib.codegen.AggregateAbiNativeTests \
    mml.mmlclib.codegen.DoubleArrayExecutionTests mml.mmlclib.codegen.CloneExecutionTests \
    mml.mmlclib.codegen.ArrayBoundsExecutionTests"
  ```

- Both `sbtn "run run -s tests/mem/double-array.mml"` and `mmlc run -s` after
  `sbtn mmlcPublishLocal` print `16777217.5` for the [memory fixture](../../tests/mem/double-array.mml).
- `./tests/mem/run.sh all` passes 53/53 with AddressSanitizer and leak detection.
- `make -C benchmark clean` and `make -C benchmark mml` with separate output directories
  build 37 binaries. Checked and unchecked matrix multiplication give the same trace
  (`-286176`). Both quicksort versions give the same median checksum (`32767`).
  No performance timings were taken.

### Stage 3 n-body

The baseline uses the compiler at `e4386af3` on macOS arm64 (Apple M5, LLVM 23.1.1).
The Stage 2 installation reported the build-time revision `d85de4c0` and produced a
byte-identical checked MML executable with `--cpu native -O3 -I`.
All 28 planetary inputs match the decimal values in the
[Java reference](https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-javavm-2.html).
The force calculation uses `dt / (d2 * sqrt d2)` to preserve Java's rounding order.

`make -C benchmark check-nbody` passes both workloads for checked and unchecked MML and C,
Rust and Go. All six print the same energies to nine decimal places.

| Steps | Initial energy | Final energy |
|---:|---:|---:|
| 1,000 | `-0.169075164` | `-0.169087605` |
| 50,000,000 | `-0.169075164` | `-0.169059907` |

For checked MML, zero steps prints the initial energy twice. Missing, extra and negative
arguments produce usage text and exit status 1. The 1,000-step run also passes at `-O0 -s` with
AddressSanitizer and leak detection.

At baseline, optimized checked MML LLVM IR inlines the simulation into `main`. The step,
body, pair and position loops branch back without recursive calls. The simulation has no
heap or stack allocations.
The body buffer is allocated once before initialization. Formatting runs outside the loop.

### Stage 3 performance

#### Baseline with internalization after optimization

`make -C benchmark bench-nbody` on Apple M5, macOS arm64, after a clean rebuild.
Hyperfine ran 50,000,000 steps per invocation with three warmups and ten measured
runs per executable. Times are means and sample standard deviations.

| Program | Time (ms) |
|---|---:|
| Rust | 819.3 ± 6.0 |
| C | 887.1 ± 8.6 |
| Checked C | 888.7 ± 6.9 |
| MML | 1,516 ± 12 |
| Checked MML | 1,522 ± 8 |
| Go | 1,580 ± 5 |

Hyperfine flagged outliers in C and Rust and a slower first run in checked C.
Both C executables have identical disassembled instructions. In MML the 6 ms
difference between the two means is smaller than the run-to-run variation.

In the simulation loop, C expands all ten pairs into straight-line code. Rust does
the same and computes eight of the ten square roots in pairs with four `fsqrt.2d`
instructions. MML and Go retain a loop with one scalar square root per pair.

A separate Hyperfine run used the same workload, warmups and run count. Each diagnostic
build passed both reference workloads. The MML tests substituted `35` for every use of
`size` and `7` for every use of `stride`, omitting their declarations and keeping `dt`
unchanged. The C and Rust tests added one flag each to the Makefile build commands.

| Diagnostic build | Time (ms) | Simulation code |
|---|---:|---|
| Unchecked MML, unchanged | 1,593 ± 6 | Nested loops |
| Unchecked MML, literal bounds | 934.7 ± 8.2 | All pairs expanded, vector square roots |
| Checked MML, literal bounds | 3,116 ± 18 | Inner loop expanded, outer loop and checks remain |
| C with `-fno-unroll-loops` | 1,410 ± 4 | Nested loops |
| Rust with `-C no-vectorize-slp` | 1,204 ± 5 | All pairs expanded, ten scalar square roots |

Exposing fixed bounds cut unchecked MML time by 41% in the second run. C slowed down
when built without loop unrolling. Rust slowed down when the compiler stopped packing
independent scalar operations into vectors.
These changes affect instruction scheduling and memory access as well as loop control.

In the baseline, both MML simulations loaded `size`, `stride` and `dt` before the step loop.
The checked build retained four bounds branches for the first body outside the inner loop,
four for the second body per pair and four per body in the position pass.

#### Executable internalization before optimization

The [pipeline](../../docs/design/compiler-design.md#llvm-optimization) gives LLVM local
linkage information before the default passes run. The original O3 regression test compiled
`let stride = 7; let size = 5 * stride; pub fn main(): Int = size;;`.
At baseline, the entry point loaded `size` from memory. With early internalization,
the entry point returns the constant 35 and the executable exits with that value.

With the named dimensions, optimized LLVM IR for each MML simulation expands all ten
pairs. Neither step loop contains array loads, stores, bounds checks, allocations or
recursive calls. The only conditional branch tests the remaining step count. The
unchecked loop uses vector square roots and the checked loop uses scalar square roots.
These observations apply to the IR on Apple M5. Machine code can spill registers to memory.

Hyperfine compared the Stage 2 and early-internalization builds of each unchanged MML
source in succession, with `--cpu native -O3`, three warmups and ten measured runs each.
The Stage 2 n-body executables were byte-identical to the six-program comparison binaries.
The table uses the fresh baseline from this comparison. Hyperfine flagged the first
unchecked baseline run as slow.
The unchecked comparison overlapped another benchmark run on the same host.

| 50,000,000 steps | Stage 2 (ms) | Early internalization (ms) | Time reduction |
|---|---:|---:|---:|
| Unchecked MML | 1,633.0 ± 7.0 | 975.4 ± 2.6 | 40.3% |
| Checked MML | 1,551.1 ± 2.5 | 1,145.9 ± 2.4 | 26.1% |

Across the other 13 regular MML targets the changes ranged from 2.7% faster to 1.9%
slower. Repeating the three largest differences in reverse build order gave 23.7 vs
23.6 ms for matrix multiplication, 23.7 vs 23.7 ms for nested matrix multiplication
and 50.8 vs 52.0 ms for checked quicksort (new vs baseline).

The six-program comparison below uses the same 50,000,000 steps, warmups and run
count with early internalization. The last two columns divide the process totals
from a separate `make -C benchmark bench-nbody-time` run by the step count. They
include startup and printing. The runs overlapped, and Hyperfine flagged outliers
in Rust and unchecked MML.

| Program | Mean ± SD (ms) | Instructions per step | Cycles per step |
|---|---:|---:|---:|
| Rust | 847.0 ± 17.1 | 237.3 | 72.5 |
| C | 914.1 ± 3.7 | 286.3 | 78.9 |
| Checked C | 918.2 ± 9.4 | 286.3 | 79.1 |
| MML | 979.8 ± 11.0 | 271.3 | 84.0 |
| Checked MML | 1,146.2 ± 4.0 | 402.3 | 99.0 |
| Go | 1,602.8 ± 10.0 | 801.5 | 137.4 |

Unchecked MML retired fewer instructions than C but used more cycles. In the arm64
step loop, `llvm-objdump -d` shows eight two-lane divides in unchecked MML for ten
body pairs. Rust uses four two-lane divides and two scalar divides. Checked MML
performs all the arithmetic one double at a time. These differences suggest where
to investigate the remaining gap. The measurements do not isolate their cost.

`sbtn scalafmtAll`, `sbtn scalafixAll`, 16 focused tests and `./tests/smoke/run.sh all`
(8/8) passed. `sbtn testFull` passed 3,083 library and 9 CLI tests. After
`sbtn mmlcPublishLocal`, a clean `make -C benchmark mml` built all 39 binaries.
`./tests/mem/run.sh all` passed 53/53 with AddressSanitizer and leak detection.
`make -C benchmark check-nbody` passed for all six programs at both step counts.
Comparing all 39 MML outputs with the baseline gave 37 matches at the default stack
limit and two more with the larger stack described below.

#### Module value linkage and storage

The emitter gives private and protected bindings internal linkage. Direct Int, Bool
and String values are read-only constants. Initializer functions still store computed
values in writable globals. In both MML n-body programs the unoptimized IR declares
`stride` as `internal constant i32 7`, `size` as `internal global i32 0` and `dt` as an
`internal global double`. The optimized IR matches the early-internalization build
apart from the module path. Both executables are byte-identical on Apple M5.

The O3 regression test declares `pub let size = 5 * stride;` so the executable pass
still has to internalize it before optimization. The library test links a C caller
that reads both a public constant and a public computed value. Raw IR tests check
typed stores to the exact destinations for computed Int values and Float and Double
literals.

On macOS arm64, the compiler was published with `sbtn mmlcPublishLocal` before
validation for immediate benchmarking. Smoke passed 8/8, formatting and lint
passed, and `sbtn testFull` passed 3,084 library and 9 CLI tests. The memory harness
passed 53/53 with AddressSanitizer and leak detection. A clean build produced 39 MML
binaries. All six n-body programs passed both reference workloads.
After the two initializer paths were combined, the host checks passed again and
the compiler was republished. All 39 MML executables were byte-identical across
that refactor. Unoptimized IR matched apart from the module and source paths.

The same 62 focused tests passed on macOS arm64 with LLVM 23.1.1, native Linux
arm64 and emulated Linux amd64. Both Linux builders used Ubuntu Clang and LLVM
20.1.8. Each ran the C library caller and the O3 executable. The aggregate ABI
fixtures ran at O0 and O2. The host ran `sbtn` directly. The Linux builders ran
sequentially with `arch=arm64` and then `arch=amd64`, starting each service in turn.

```sh
docker compose exec -T "mml-linux-$arch" sbtn "testOnly \
  mml.mmlclib.codegen.ToolchainOptimizationTests mml.mmlclib.codegen.ToolchainPathTests \
  mml.mmlclib.codegen.FunctionSignatureTest mml.mmlclib.codegen.NativeTypeEmissionTest \
  mml.mmlclib.codegen.StringLiteralEncodingTests mml.mmlclib.codegen.AggregateAbiTests \
  mml.mmlclib.codegen.AggregateAbiNativeTests"
```

### Editor highlighting

Tree-sitter recognizes the decimal and its optional uppercase `D` in one scan.
The suffix must touch the fractional digits and end at a word boundary. Zed and
the Chrome worker share the `@number` query. VS Code and Neovim distinguish
Double from Float and give both priority over an integer prefix.

- `bash tooling/zed/test.sh` with Tree-sitter 0.27.0 passed 23 corpus cases and
  four highlight assertions, parsed both n-body programs and checked the Zed queries.
- `npm --prefix tooling/vscode test` passed eight tests. The three syntax tests
  also passed against the grammar packaged by `vsce` 3.9.1.
  `NVIM_LOG_FILE=/dev/null nvim --headless -u NONE -i NONE -l tooling/nvim-syntax/test/syntax.lua`
  passed the numeric and contextual keyword checks. Both engines captured
  `0.01D` and `.5D` as whole literals and rejected the Double suffix in
  `1.5Dx`, `.5D0`, `1.0D_`, `3D`, `.5d` and `1.5 D`. The regression tests
  reproduced the failure on `f.5D` before the fix. Both engines preserve the
  identifier and the whole decimal in `f.5D`, `f.5`, `id2.5D` and `id2.5`.
- `bash tooling/chrome/build.sh` built the WebAssembly parser with Zig 0.13.0.
  The Chrome worker under Node, VS Code's TextMate grammar and Neovim's syntax
  engine each captured all 44 Double literals in each n-body source, including
  the suffix. These checks exercise the engines without launching the editor or browser UI.

### Prelude and language reference

- The compiler injects the standard library directly. A separate check parsed
  `Num`, the numeric converters and `FloatingPointMath` from
  [the prelude](../../modules/mmlc-lib/src/main/resources/prelude.mml).
  All 13 signatures, 37 instance members and six converters matched the declarations
  from `injectStandardOperators` and `injectCommonFunctions`. The check compared types,
  precedence, associativity, parameter names and native templates. It detected deliberate
  changes to the Double inequality predicate, square root intrinsic and `int_to_double`
  parameter type.
- Seven suites passed 145 tests with `sbtn testOnly` on macOS arm64. These were
  `MemberSourceSpanTests`, `NumSelectionTests`, `StandardMathTests`, `StringConverterTests`,
  `NumExecutionTests`, `NumericConverterExecutionTests` and `DoubleArrayExecutionTests`.
- At O0 and O3, the [fixed-precision example](../../docs/language-reference.md#fixed-precision-output)
  printed `1.500`, `3` and `-0.169075164`. The
  [array example](../../docs/language-reference.md#array-operations) printed `0.5` after
  the original array changed. A conversion check printed `0.10000000149011612` for
  `to_str (float_to_double 0.1)` and `-2` for `double_to_int (-2.9D)`. All three programs
  produced the same output under AddressSanitizer at both levels without diagnostics.
  The compiler rejected mixed Float and Double addition, `sqrt 4` and an unannotated
  module-level `let root = sqrt;`. It treated `Dx` in `1.5Dx` as a separate name.

### Stdlib verification

- On macOS arm64 with LLVM 23.1.1, a clean build passed formatting, lint and 179 tests
  in nine focused suites. The three moved suites ran all 39 tests under their new package
  names. The expanded run passed 315 tests in 14 suites, including the four suites that
  share the injection helper and the protocol test that omits standard operators.
  `./tests/smoke/run.sh all` passed 8/8. `sbtn testFull` passed 3,084 library and 9 CLI
  tests with no failures, errors or skips. `sbtn mmlcPublishLocal` installed the compiler.
- For an empty module and one declaring `let local = 1;` and a `main` that prints
  `to_str local`, the original and moved injectors produced equal modules, ordered
  members, definition indexes and type indexes. The seven comparisons per input covered
  types, types with operators, all three stages, common functions with types alone,
  and the string conversion, math and Clone injectors individually. Full injection into
  the empty module produced 153 members, 173 indexed definitions and 28 indexed types.
- A clean `make -C benchmark mml` built 39 executables. For each MML n-body program
  at `--cpu native -O3`, the original and updated compilers produced byte-identical
  unoptimized IR, optimized IR, assembly and executables. `opt -passes=verify` accepted
  all four IR files. `make -C benchmark check-nbody` confirmed the
  [reference energies](#stage-3-n-body) for all six programs at both workloads.
- `./tests/mem/run.sh all` passed 53/53 under AddressSanitizer and LeakSanitizer.
- The final edit clarified declaration order in a comment. Formatting, lint and 100
  converter, math and protocol tests passed. Both `CommonFunctions` classes had the same
  JVM instructions and signatures as the installed compiler. A one-off check of the empty
  and user modules, with and without standard operators, confirmed all seven Clone
  helper and instance pairs, all 114 prepended members and the original member order.

## Risks / Notes

- **Native linkage.** Exporting only public definitions and keeping public static
  constants read-only is intentional. No follow-up is needed.
- **[Matrix benchmark stack limit](matmul-no-tco-stack.md).** `matmul-mml-O0-no-tco` and
  `matmul-opt-mml-O0-no-tco` exit with SIGSEGV on both compilers at the host's
  8,176 KiB stack limit. Both versions print `Trace Checksum: -286176` with
  `ulimit -S -s 65520`. The initializer recurses over 250,000 elements.
  With tail-call optimization disabled, the ordinary matrix build uses 64 bytes
  per recursive call on this host. The default collection at `ff471ff5` includes both builds.
  **Resolved.** The collection excludes the no-TCO variants for sieve and both
  matrix programs and keeps the O0–O3 comparisons at their standard workloads.
- The [baseline experiment](#stage-3-performance) with literal bounds exposed the
  [known array length issue](array-bounds-check-freeze.md). Checked MML extracted
  the length from `freeze %struct.StringArray { i32 35, ptr poison }` and retained
  bounds checks in its partially expanded loop. The exact cost of those checks
  in isolation is unknown. With [early internalization](#executable-internalization-before-optimization)
  and named dimensions, both n-body step loops were free of bounds checks on Apple M5.
  **Decision.** Keep the existing bounds-check investigation at low priority.
- The compiler emits Double constants as hexadecimal bit patterns so each decimal
  literal is rounded once.
- **[Numeric token boundaries](numeric-literal-boundaries.md).** The parser splits
  `1.5Dx`, `1.5x` and `1coco` into a number and a name.
  **Decision.** Scan to whitespace, a valid delimiter or end of input before
  classifying a number. Reject each malformed token as a whole. Operators can
  separate literals without spaces, as in `1.5D+2.0D`. Implementation is pending.
- **[Floating-point literal overflow](floating-point-literal-overflow.md).** A Float or
  Double literal can round to infinity without a diagnostic.
  **Decision.** Reject such literals at compile time using the literal's own precision.
  Arithmetic overflow is unchanged. Implementation is pending.
- Protocol members can take a concrete parameter after `'T`: the `Measure` protocol in
  `ProtocolPrerequisiteExecutionTests` runs one, and `StringConverterTests` resolves and
  runs the two-parameter native `ToFixedString` members.
- **[Conversions outside the Int range](float-to-int-range.md).** `float_to_int` and
  `double_to_int` use `fptosi`, which yields poison out of range.
  In a test that converts the square of `1000000000000.0D` to `Int`
  and branches on the result, O3 compiles `main` to `unreachable` and the binary exits
  with status 133. At O0 it prints `2147483647`.
  **Decision.** Both conversions must panic with a diagnostic for NaN, either infinity
  or a value that falls outside the signed 32-bit range after truncation toward zero.
  Implementation is pending.

### Native array ownership

Duplicate ownership and escaping pointers are deferred. Both are
[design cases for intrinsic arrays](intrinsic-arrays.md#native-array-ownership-failures).
The two proposed solutions are [pointer ownership](pointer-ownership.md) and
[field access qualifiers](field-access-qualifiers.md).
All four native arrays use ordinary struct fields and constructors. The planned
[intrinsic array type](../../docs/brainstorming/language/intrinsic-arrays.md) replaces them.

- **Duplicate owners.**
  The [field constructor](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/ConstructorGenerator.scala)
  accepts `FloatArray values.length values.data`. The generated LLVM IR contains two
  [releases](../../modules/mmlc-lib/src/main/resources/mml_runtime.c) for one allocation.
  `IntArray`, `StringArray`, `DoubleArray` and `String` have the same field pattern by inspection.
  A repair needs to account for constructors used as values and user-defined native structs
  that consume owned fields.
- **Pointers that outlive their arrays.**
  The [type checker](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/TypeChecker.scala)
  accepts `let values = ar_float_new 1; values.data;` in a function returning `FloatPtr`.
  The generated LLVM IR extracts the pointer, frees the array and then returns the pointer
  to freed storage. Other [native types](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/Types.scala)
  with public pointer fields need the same check.
- **[Unchecked length](../../docs/brainstorming/language/intrinsic-arrays.md#native-array-failures-to-avoid).**
  The [constructor](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/codegen/emitter/FunctionEmitter.scala)
  stores the supplied length and pointer independently. By inspection,
  [`check_array_index`](../../modules/mmlc-lib/src/main/resources/mml_runtime.c) rejects null
  pointers and indices outside the declared length. If the length exceeds the allocation,
  a checked access can still go past the end of the buffer.
  **Decision.** Leave the monomorphic arrays unchanged. Intrinsic arrays must use
  the same element count for allocation and length, and initialize every slot.

## Signoff

- All eight design and implementation steps have signoff.
- The Author acknowledged all nine findings. [Risks / Notes](#risks--notes) records
  the decisions and links to the follow-up work.
- Task closure: granted.

## Task Working Memory

**Delivery**

Commit `ff471ff5` on `main` contains the complete implementation. All six n-body
programs match both [reference workloads](#stage-3-n-body). The
[final verification](#stdlib-verification) covers the compiler, benchmark outputs
and memory tests. The checkpoints below describe the individual stages.

**Checkpoint (a): committed**

- `LiteralDouble` node and `D`-suffixed literal parsing.
- Literal type errors in codegen (`MissingLiteralType`).
- `Num Double`, sharing the floating-point templates.
- Evidence: `testFull` 3032 + 9, smoke 8/8, a Double sample prints at full precision.

**Checkpoint (b): committed in `b45f7ab0`**

| File | Change |
|---|---|
| `StandardProtocolBuilders.scala` | Shared builders; Num, Clone, ToString, ToFixedString, and FloatingPointMath use them |
| `StringConverters.scala` | `ToString` and `ToFixedString` |
| `StandardMath.scala` | `FloatingPointMath`; replaces the plain Float `sqrt` and `fabs` |
| `package.scala` | `int_to_double`, `double_to_int`, `float_to_double`, `double_to_float` |
| `BindingIds.scala` | `instanceMember`, shared by `IdAssigner` and the stdlib builders |
| `mml_runtime.c` | `double_to_str_fixed`, `float_to_str_fixed`; panic on negative or oversized digits |

- Evidence: `testFull` 3049 + 9, smoke 8/8, the installed `mmlc` sample prints the expected
  fixed, math, and converter values.
- Review: six rounds; rounds 4-6 found only wording, and the handoff stopped at diminishing
  returns. Behavior changes from review: the digit bound is `INT32_MAX - 312`, and the
  ToFixedString boundary tests cover the smallest rejected, INT32_MAX, and largest accepted
  digit counts.
- Checkpoint (b) has signoff.

**Stage 2: signed off and committed in `e4386af3`**

- `DoubleArray` owns its buffer and supports explicit Clone. All eight checked array
  accessors use `check_array_index`. All four arrays expose `length`, `data` and a field
  constructor. See [Native array ownership](#native-array-ownership) for the ownership
  and length risks.
- The regression tests check field access and construction, clone contents and lengths,
  precision, bounds diagnostics and cleanup before the next loop iteration.
  See [verification](#verification) for current results.
- All six reviewers covered the field and constructor changes. The last round found only
  documentation issues. The four corrections cover storage capacity, lifetime, double
  frees and alias resolution.

**Stage 3: signed off and committed in `025887f0`**

- All six [n-body programs](../../benchmark/Readme.md#n-body) build and pass
  [both workloads](#stage-3-n-body). Both MML benchmarks retain the named dimensions.
- Early executable internalization lets LLVM fold the dimensions and expand the ten
  body pairs. [Module value emission](#module-value-linkage-and-storage) preserves
  both optimized binaries. Independent review found no outstanding issues.

**Editor grammars: signed off and committed in `970580d4`**

- [Double highlighting](#editor-highlighting) covers both `1.5D` and `.5D`.
  Regenerating the parser, grammar and node types reproduced all three files byte for byte.
  All six `code-review` specialists reviewed the editor changes. Independent verifiers
  confirmed 13 findings across decimal matching, tests, scanner comments and editor
  guides. Six fresh specialists reviewed the fixes and found no outstanding issues.

**Checkpoint (c): signed off and committed in `ef1c579d`**

- The prelude mirrors `Num Double`, the four Double conversions and both
  `FloatingPointMath` instances. The language reference covers Double literals,
  operators, math, conversions including `fptosi`, formatting and array access.
- [Verification](#prelude-and-language-reference) passed. All six `code-review` specialists
  reviewed the prelude. Separate verifiers checked both claims and confirmed one missing
  explanation of the input limits for conversions to `Int`. Six fresh specialists reviewed
  the note on truncation and LLVM poison and found no outstanding issues.

**Stdlib subpackage: signed off**

- The injectors and their converter and math suites use [`semantic.stdlib`](#stdlib-subpackage).
  `CloneTargets` lives in `semantic`.
- [Compiler, benchmark and memory checks](#stdlib-verification) passed. Four suites share
  the full injection setup in `BaseEffFunSuite`. The wrapper builder's name describes
  the operator it creates. Comments explain ownership, IDs and declaration order.
- All six `code-review` specialists reviewed the move. Fourteen independent verifiers
  confirmed nine maintainability findings. Six fresh specialists reviewed the fixes.
  One further verifier confirmed a wording issue about the order of Clone declarations.
  The comment places each `clone_*` helper immediately before its instance. Six fresh
  specialists checked that correction and found no outstanding issues.

**Build note**

- Post-task benchmark builds use `BINDIR`/`BUILDDIR` under `./build`, so `benchmark/bin` keeps
  the measured binaries.
