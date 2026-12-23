# MML benchmark report, December 2026

Apple M5, arm64 macOS · December 23, 2026 · [October report](report-2026-10-04-aarch.md)

October gave MML a 32-bit `Int` and a new calling convention for native code.
December's question is what happened when ordinary programs started using protocols.
In a matrix multiply, `a * b + c` now uses `Num Int`. When a program prints its
answer, `to_str` selects the integer implementation of `ToString`. MML also gained
generic functions. The compiler changed how it calls local functions and passes
their captured values. The benchmark builds now request the host CPU explicitly.
[Compiler changes](../../context/changelog.md)

The suite changed in two places that matter for comparison. Sieve searches ten
times as far. FizzBuzz, recorded for the first time, prints ten million lines.
The other programs each print one answer. FizzBuzz gives the integer formatter
and the output buffer enough work to measure. [Benchmark guide](../Readme.md)

## Gains, losses, and standings

- Ackermann was MML's largest gain against C on an unchanged workload.
  MML's lead grew by 3.58 percentage points using means and 2.65 using medians.
  Extended Euclidean's mean swung 2.19 points toward C. The runs are too
  variable to establish a winner in either month.
- MML held its lead on unchecked quicksort and N-Queens. Those leads narrowed by
  0.42 and 0.38 points, respectively. Row-wise matmul moved just 0.08 points and
  finished effectively level with C in both runs.
- Checked quicksort closed 0.52 points of its gap to checked C. Checked column-wise
  matmul took 85.97% longer than checked C in December. This is the first run with
  that C variant. October has no checked-C reference for this comparison.
- Sieve's limit grew tenfold. Unchecked MML went from 5.24% behind C at one
  million to 10.13% behind at ten million. Checked MML beat unchecked MML
  by both mean and median. Its position against C depends on which one you use.
- In the first FizzBuzz run, ordinary MML took 52.63% less time than ordinary
  C. With explicit buffering, MML took 39.12% longer. The extra time was in
  user space.

## Benchmark results

Times are mean elapsed milliseconds. The ± value
is the December sample standard deviation.

**Oct vs C** and **Dec vs C** compare the implementation with C in the same run using
`100 × (implementation mean / C mean − 1)`. A negative gap means the program
finished ahead of C. **Δ pp** is the December gap minus the October gap, in
percentage points. Negative means ground gained against C. Positive means ground
lost. All calculations use unrounded means. A dash means the implementation or
its C reference was absent. These are changes in measured means.
[December results](2026-12-23/) · [October ABI + Int32 baseline](2026-10-04-int32-and-abi/)

### Sieve

October counted primes through one million. December went to ten million,
using five million slots for odd numbers. All seven programs found 664,579 primes.
Every row uses ordinary C as the reference, including checked MML. There is no
checked C sieve. The change column compares standings at two different sizes.

| Executable         | Oct ms |  Dec ms ± SD |   Oct vs C | Dec vs C |      Δ pp |
| ------------------ | -----: | -----------: | ---------: | -------: | --------: |
| sieve-c            |   1.52 |  7.64 ± 0.73 |      0.00% |    0.00% |      0.00 |
| sieve-mml          |   1.60 |  8.41 ± 0.36 |     +5.24% |  +10.13% |     +4.89 |
| sieve-safe-mml     |      — |  7.57 ± 0.45 |          — |   −0.88% |         — |
| sieve-rs           |   1.65 |  7.62 ± 0.34 |     +8.42% |   −0.23% |     −8.65 |
| sieve-go           |   2.35 | 10.84 ± 0.28 |    +54.71% |  +41.86% |    −12.84 |
| java -cp bin Sieve |  32.58 | 45.91 ± 1.54 | +2,041.89% | +500.86% | −1,541.03 |
| sieve-java-native  |   3.63 | 14.20 ± 0.72 |   +138.63% |  +85.85% |    −52.78 |

December timed C first. Its first 40 samples averaged 8.87 ms and its next
160 averaged 7.33 ms. That pulls the C mean up to 7.64 ms. Its median was
7.38 ms. Checked MML and Rust both edge out C on means. On medians, checked
MML took 0.50% longer than C and Rust took 2.03% longer.

Unchecked MML trails C either way. Across the two sizes its mean deficit
grew by 4.89 points. Its median deficit grew by 7.11 points, from 5.38%
to 12.49%. At ten million, checked MML took 10.67% less time than unchecked
MML by median. The checked binary fills 16 integers per iteration, the
unchecked binary one. The timings cover the whole sieve.

With ten times the input, elapsed time grew 5.02× for C and 5.26× for
unchecked MML. At October's one-million limit, the December MML binary
found 78,498 primes in 1.65 ± 0.10 ms (20 warmups, 200 measured runs).
That's 3.00% longer than October's 1.60 ms. This separate run timed
only MML at one million.
[One-million samples](2026-12-23/verification/sieve-1m.json) ·
[December samples](2026-12-23/sieve.json) · [October samples](2026-10-04-int32-and-abi/sieve.json)

### Quicksort

All entries sorted one million Int32 values and returned the median checksum
32,767. MML improved from 41.03 to 39.61 ms, while C improved from 41.81 to
40.19 ms. MML's lead narrowed from 1.86% to 1.44%. Rust finished within
0.04% of C in December.

The two explicitly checked entries use `quicksort-safe-c` as their reference.
The other entries use `quicksort-c`.

| Executable             | Oct ms |  Dec ms ± SD | Oct vs C | Dec vs C |  Δ pp |
| ---------------------- | -----: | -----------: | -------: | -------: | ----: |
| quicksort-c            |  41.81 | 40.19 ± 0.77 |    0.00% |    0.00% |  0.00 |
| quicksort-safe-c       |  45.76 | 44.32 ± 0.77 |    0.00% |    0.00% |  0.00 |
| quicksort-mml          |  41.03 | 39.61 ± 0.77 |   −1.86% |   −1.44% | +0.42 |
| quicksort-safe-mml     |  49.99 | 48.18 ± 0.77 |   +9.23% |   +8.71% | −0.52 |
| quicksort-rs           |  42.27 | 40.18 ± 1.04 |   +1.10% |   −0.04% | −1.14 |
| quicksort-go           |  48.19 | 45.96 ± 1.10 |  +15.27% |  +14.36% | −0.91 |
| java -cp bin Quicksort |  80.73 | 78.77 ± 1.20 |  +93.08% |  +95.99% | +2.91 |
| quicksort-java-native  |  48.12 | 46.36 ± 0.97 |  +15.09% |  +15.36% | +0.27 |

Bounds checks cost MML about 22% in both runs. In December the checked MML
sort took 8.71% longer than checked C, down from 9.23% in October. Appendix B
shows the extra work in the partition scan and swap.
[December samples](2026-12-23/quicksort.json) · [October samples](2026-10-04-int32-and-abi/quicksort.json)

### Matrix multiplication

Each program multiplies two 500×500 matrices. All 17 returned the same trace,
−286,176. The ordinary i-j-k loop walks down a column of B. Swap the inner
two loops to i-k-j and it walks across rows of B and C. That change alone
takes unchecked MML from 23.71 to 8.65 ms, a 2.74× speedup.

Column-wise entries use `matmul-c`. The explicitly checked column-wise pair
uses `matmul-safe-c`, added in December. All row-wise entries (the `-opt-`
rows) use `matmul-opt-c`, including checked MML. There is no checked row-wise C
entry. Each historical comparison uses the same C variant in both months.

| Executable            | Oct ms |  Dec ms ± SD | Oct vs C | Dec vs C |  Δ pp |
| --------------------- | -----: | -----------: | -------: | -------: | ----: |
| matmul-c              |  25.93 | 25.62 ± 0.34 |    0.00% |    0.00% |  0.00 |
| matmul-safe-c         |      — | 24.17 ± 0.12 |        — |    0.00% |     — |
| matmul-opt-c          |   8.70 |  8.65 ± 0.06 |    0.00% |    0.00% |  0.00 |
| matmul-restricted-c   |  26.21 | 25.32 ± 0.13 |   +1.11% |   −1.17% | −2.29 |
| matmul-mml            |  23.84 | 23.71 ± 0.13 |   −8.04% |   −7.48% | +0.56 |
| matmul-nested-mml     |  23.68 | 23.72 ± 0.14 |   −8.65% |   −7.41% | +1.24 |
| matmul-safe-mml       |  45.07 | 44.95 ± 0.80 |        — |  +85.97% |     — |
| matmul-opt-mml        |   8.69 |  8.65 ± 0.06 |   −0.03% |   +0.05% | +0.08 |
| matmul-opt-nested-mml |   8.66 |  8.65 ± 0.06 |   −0.47% |   −0.03% | +0.44 |
| matmul-opt-safe-mml   |   8.98 |  8.77 ± 0.06 |   +3.31% |   +1.40% | −1.91 |
| matmul-rs             |  23.83 | 24.10 ± 0.35 |   −8.08% |   −5.93% | +2.15 |
| matmul-opt-rs         |   8.79 |  8.78 ± 0.06 |   +1.12% |   +1.50% | +0.38 |
| matmul-go             |  52.79 | 52.28 ± 0.17 | +103.62% | +104.02% | +0.40 |
| matmul-bce-go         |  53.91 | 53.60 ± 0.50 | +107.94% | +109.19% | +1.25 |
| matmul-opt-go         |  48.30 | 48.21 ± 0.51 | +455.36% | +457.38% | +2.02 |
| matmul-opt-bce-go     |  37.51 | 37.08 ± 0.12 | +331.36% | +328.73% | −2.64 |
| matmul-java-native    |  70.80 | 70.26 ± 0.17 | +173.07% | +174.22% | +1.15 |

In row order, MML went from 0.03% ahead of C to 0.05% behind. Both December
means round to 8.65 ms. Checked row-wise MML closed 1.91 points of its gap
to row-wise C, from 3.31% to 1.40%. Its December overhead against unchecked
nested MML was 1.4%.

In column order, MML's lead over C narrowed from 8.04% to 7.48%. Checked MML
took 89.5% longer than its unchecked nested counterpart in December. Against
**checked C** its deficit was 85.97%. Against **ordinary C**, which ran in both
months, its deficit grew from 73.83% to 75.44% (1.61 points).

Checked C itself took 5.66% less time than ordinary C (24.17 vs 25.62 ms).
Both use the same inputs and loop order. The checked program also passes
lengths with its pointers, checks allocation in `main`, and uses file-local
helpers. These two timings can't isolate the cost of a C bounds check.
[Checked C source](../matmul-safe.c) · [Ordinary C source](../matmul.c)

[December samples](2026-12-23/matmul.json) · [October samples](2026-10-04-int32-and-abi/matmul.json)

#### Why O1 beat O3 in the column loop

In the logged run, unchecked MML averaged 18.88 ms at O1 and 23.76 ms at
O3 with tail-call optimization. The measured O1 binary keeps four partial
sums as it walks down a column. Each multiply-add can proceed independently
of the other three sums. Default O3 keeps two. The C and Rust binaries also
keep two. [Logged MML timings](2026-12-23/self-matmul.csv) ·
[Inner-loop disassembly](2026-12-23/verification/loop-disassembly.txt)

A follow-up varied LLVM's **interleave count** (IC) at O3 with
`--llvm-opt-arg=-force-vector-interleave=N`. The count tells the loop
vectorizer how many copies of its loop body to schedule together. IC1 turns
off interleaving in that pass. Other passes can still unroll the loop.
[Clang's guide to interleaving](https://clang.llvm.org/docs/LanguageExtensions.html#vectorization-interleaving-and-predication)

Hyperfine ran 20 warmups and 60 measured runs per build with suite logging
off. Every build returned the trace −286,176. The archive contains all 540
elapsed times. The six rebuilds appear under their executable names.
Gaps use the unrounded C median from this follow-up.
[Raw follow-up samples](2026-12-23/verification/matmul-interleave.json)

| Build              | Column inner loop           | Median ms |     vs C |
| ------------------ | --------------------------- | --------: | -------: |
| C                  | 2 scalar partial sums       |     24.81 |    0.00% |
| MML O3, original   | 2 scalar partial sums       |     23.28 |   −6.18% |
| MML O1, original   | 4 scalar partial sums       |     18.69 |  −24.66% |
| MML O3, rebuilt    | 2 scalar partial sums       |     23.43 |   −5.58% |
| MML O1, rebuilt    | 4 scalar partial sums       |     18.67 |  −24.76% |
| MML O3, forced IC1 | 4 scalar partial sums       |     18.71 |  −24.58% |
| MML O3, forced IC2 | 2 scalar partial sums       |     23.48 |   −5.38% |
| MML O3, forced IC4 | 1 four-lane multiply-add    |     17.29 |  −30.34% |
| MML O3, forced IC8 | 2 four-lane multiply-adds   |     16.32 |  −34.23% |

The default O3 rebuild took 23.43 ms, close to both the original binary
(23.28 ms) and forced IC2 (23.48 ms). With IC1, O3 produced the same
inner-loop instructions as O1. Their medians differed by 0.04 ms. The IC1
build took 20.1% less time than default O3. Which pass produced the four-way
split is still open.

At IC4 and IC8, LLVM also changed the loads. It gathered strided elements
into four-lane vectors. IC8 cut elapsed time by 30.3% against default O3.
The flag applies to every loop in the module. A per-loop experiment would
isolate the gain in the column loop. This follow-up timed only column-wise
matmul.

### N-Queens

All four programs found 14,200 solutions on a 12×12 board. MML took 41.41 ms
and C took 48.92 ms. MML's lead narrowed by 0.38 points, from 15.73% to
15.35%. The new Rust entry finished 3.94% behind C.

| Executable  | Oct ms |  Dec ms ± SD | Oct vs C | Dec vs C |  Δ pp |
| ----------- | -----: | -----------: | -------: | -------: | ----: |
| nqueens-c   |  50.73 | 48.92 ± 0.20 |    0.00% |    0.00% |  0.00 |
| nqueens-go  |  74.94 | 71.87 ± 0.31 |  +47.72% |  +46.91% | −0.81 |
| nqueens-mml |  42.75 | 41.41 ± 0.16 |  −15.73% |  −15.35% | +0.38 |
| nqueens-rs  |      — | 50.85 ± 0.95 |        — |   +3.94% |     — |

[December samples](2026-12-23/nqueens.json) · [October samples](2026-10-04-int32-and-abi/nqueens.json)

### Extended Euclidean

All three entries returned the checksum 50,024,579. MML went from 0.96% ahead
of C to 1.23% behind. The December means differ by 0.02 ms. The estimated
change in the gap is +2.19 percentage points, with an approximate 95%
interval from −0.52 to +4.89 points if the samples are independent. These
measurements leave both a small gain and a loss plausible.

| Executable        | Oct ms | Dec ms ± SD | Oct vs C | Dec vs C |  Δ pp |
| ----------------- | -----: | ----------: | -------: | -------: | ----: |
| euclidean-ext-c   |   1.74 | 1.69 ± 0.19 |    0.00% |    0.00% |  0.00 |
| euclidean-ext-mml |   1.72 | 1.71 ± 0.17 |   −0.96% |   +1.23% | +2.19 |
| euclidean-ext-rs  |      — | 1.83 ± 0.17 |        — |   +8.51% |     — |

[December samples](2026-12-23/euclidean.json) · [October samples](2026-10-04-int32-and-abi/euclidean.json)

### Ackermann

All five entries returned 8,189 for Ackermann(3, 10). MML extended its mean
lead over ordinary C from 0.92% to 4.50%. Go closed 3.93 points of its gap
to C. Both C variants are shown relative to ordinary `ackermann-c`.

| Executable         | Oct ms |   Dec ms ± SD | Oct vs C | Dec vs C |   Δ pp |
| ------------------ | -----: | ------------: | -------: | -------: | -----: |
| ackermann-c        |  99.93 |  98.85 ± 0.23 |    0.00% |    0.00% |   0.00 |
| ackermann-c-chacho | 101.42 |  99.06 ± 0.88 |   +1.49% |   +0.21% |  −1.28 |
| ackermann-mml      |  99.01 |  94.40 ± 0.21 |   −0.92% |   −4.50% |  −3.58 |
| ackermann-rs       | 112.89 |  99.81 ± 0.60 |  +12.97% |   +0.98% | −11.99 |
| ackermann-go       | 107.48 | 102.43 ± 0.41 |   +7.56% |   +3.62% |  −3.93 |

October had some slow runs. MML's median was 97.88 ms and its slowest run
took 113.70 ms. Comparing medians, MML's lead grew from 1.81% to 4.46%.
That puts the gain at 2.65 points, against 3.58 by mean. The gain shows up
both ways. These runs don't identify which compiler change produced it.

Rust's slowest October run took 191.88 ms, against a median of 105.65 ms.
Rust closed 5.18 points of its gap to C using medians and 11.99 using means.
[December samples](2026-12-23/ackermann.json) · [October samples](2026-10-04-int32-and-abi/ackermann.json)

### FizzBuzz

Each program writes 5,333,333 decimal integers and 4,666,667 lines of Fizz,
Buzz, or FizzBuzz. Hyperfine sends stdout to `/dev/null`. The timings include
formatting, locks, copies, and writes to the kernel. The terminal and disk
are out of the picture. All eight output streams matched byte for byte.

FizzBuzz has no October baseline. The two gap columns show December standings
against ordinary C and buffered C respectively. Speedup compares the two
output modes within each language.
[Timing harness](../Makefile) · [Raw samples](2026-12-23/fizzbuzz.json)

| Language | Ordinary ms ± SD |       vs C | Buffered ms ± SD | vs buf. C | Speedup |
| -------- | ---------------: | ---------: | ---------------: | --------: | ------: |
| MML      |    141.19 ± 3.87 |    −52.63% |     60.19 ± 0.93 |   +39.12% |   2.35× |
| C        |    298.07 ± 9.20 |      0.00% |     43.27 ± 1.16 |     0.00% |   6.89× |
| Rust     |  3,612.12 ± 8.81 | +1,111.84% |     67.09 ± 1.06 |   +55.05% |  53.84× |
| Go       | 3,857.98 ± 25.47 | +1,194.33% |     88.76 ± 1.28 |  +105.15% |  43.46× |

Rust spent 2.62 seconds of its 3.61-second ordinary run in the kernel. Go
spent almost exactly as much kernel time. With explicit buffers, both fell
below 7 ms of system CPU time. C and MML already batched ordinary output.
The logs measure CPU time. They don't count writes or time each lock.
[CPU measurements](2026-12-23/fizzbuzz.csv)

| Language | Ordinary system (ms) | Buffered system (ms) | Buffered user (ms) |
| -------- | -------------------: | -------------------: | -----------------: |
| MML      |                 3.22 |                 1.18 |              58.55 |
| C        |                 2.26 |                 4.82 |              38.01 |
| Rust     |             2,619.24 |                 6.15 |              60.44 |
| Go       |             2,623.15 |                 6.64 |              83.33 |

#### Why ordinary Rust and Go take seconds

Rust's `println!` locks stdout on every call. Its stdout writer is
line-buffered, and every FizzBuzz call completes a line. Redirecting stdout
keeps that per-line write path. The buffered implementation takes the lock
once and wraps it in a 4 KiB `BufWriter`. Many lines reach stdout in each
batch. That brings Rust down to 67.09 ms.
[Ordinary Rust](../fizzbuzz.rs) · [Buffered Rust](../fizzbuzz-buffered.rs) ·
[Rust printing semantics](https://doc.rust-lang.org/std/macro.println.html) ·
[Stdout implementation](https://github.com/rust-lang/rust/blob/1.97.1/library/std/src/io/stdio.rs)

Go's `fmt.Println` formats a line and writes it to `os.Stdout` on each call.
The buffered version appends literals directly to a 4 KiB `bufio.Writer`
and uses `strconv.Itoa` for numbers. Both the formatter and the frequency
of writes change. The same job drops from 3.86 seconds to 88.76 ms.
[Ordinary Go](../fizzbuzz.go) · [Buffered Go](../fizzbuzz-buffered.go) ·
[Go print implementation](https://go.dev/src/fmt/print.go)

#### Why C and MML start faster

C's ordinary `printf` uses stdio, which buffers redirected stdout. Of its
298.07 ms, 295.12 ms was user CPU time. The explicit version converts
positive integers into decimal digits, appends them to a 4 KiB array, and
calls `write` on flush. User CPU time falls to 38.01 ms. C finishes first
among the buffered entries even though system CPU time rises from 2.26 to
4.82 ms.
[Ordinary C](../fizzbuzz.c) · [Buffered C](../fizzbuzz-buffered.c)

MML's ordinary `println` already uses an 8 KiB buffer. The expensive part
on numeric lines is `to_str`. It allocates a string that the caller prints
and frees. The explicit version writes the digits straight from stack
storage into a 40 KiB buffer. That saves over five million temporary strings.

MML takes 141.19 ms with ordinary printing and 60.19 ms with the explicit
buffer. Buffered MML spent 20.54 ms more than buffered C in user space and
3.64 ms less in the kernel. Its elapsed time was 16.92 ms longer. Both
programs convert and copy digits. The logs don't say how much of the gap
comes from either operation. MML's explicit buffer is ten times the size of C's.
[Ordinary MML](../fizzbuzz.mml) · [Buffered MML](../fizzbuzz-buffered.mml) ·
[MML runtime](../../modules/mmlc-lib/src/main/resources/mml_runtime.c)

## Which changes affected the results?

**Protocols.** Row-wise matmul's gap to C moved by just 0.08 points across
the protocol migration. The emitted IR shows why this loop pays no dispatch
cost. Integer `*` and `+` are LLVM arithmetic before optimization. Likewise,
`to_str` calls the same integer formatter as before. For those operations,
protocol selection adds no work at runtime. The suite has no dedicated
benchmark for user-defined constrained generic functions.
[Emitted arithmetic](2026-12-23/ir/MatMulSafe-arm64-apple-macosx.ll#L414) ·
[Optimized conversion](2026-12-23/ir/Fizzbuzz_opt.ll#L48)

**Local functions and CPU selection.** N-Queens kept a 15.35% lead over C
after the safety scan moved inside a local function, down from 15.73%.
LLVM inlined the scan. In each loop order, local and top-level matmul helpers
finished within 0.02 ms of each other in December. Every December MML build
requested the host CPU. The suite didn't time that flag independently.
[N-Queens solver](2026-12-23/ir/Nqueens_opt.ll#L170) · [Matrix timings](2026-12-23/matmul.csv)

**Workload changes.** Sieve's tenfold increase in input dominates the change
in elapsed time. At the old size, December MML averaged 3.00% longer in a
separate run. That check supplies no new C-relative delta at one million.
Adding checked C matmul put a number on the gap between the two checked
programs. Appendix B shows where MML keeps bounds checks inside the loop.
[Checked C](../matmul-safe.c) · [Bounds-check ticket](../../context/tasks/array-bounds-check-freeze.md)

**Output changes.** FizzBuzz puts numbers on the difference between ordinary
and explicit buffering. It's the first measurement of MML's current
32-bit decimal formatting and bounded buffer writes on this workload.
There is no October FizzBuzz run from which to estimate a historical gain.
[FizzBuzz timings](2026-12-23/fizzbuzz.csv)

## Conclusion

MML held its ground against Clang through the protocol migration. In
unchecked row-wise matmul, its gap to C moved just 0.08 percentage points.
MML kept its leads on unchecked column-wise matmul, unchecked quicksort,
and N-Queens. The emitted IR shows what these programs pay for protocol
selection. Integer addition and multiplication compile directly to LLVM
arithmetic, and `to_str` selects the integer formatter before execution.
Neither adds runtime dispatch.

Unchecked column-wise matmul beat C even with LLVM's default two scalar
partial sums. In the follow-up, O3 matched O1 when it used four scalar
sums. With four-lane arithmetic it ran faster still, taking 16.32 ms at
interleave count 8 against 23.43 ms at default O3.
[Column-loop experiment](#why-o1-beat-o3-in-the-column-loop)

Checked column-wise matmul is the first place I'd look for a speedup. It
took 89.5% longer than its unchecked MML counterpart. The inner loop still
tests two bounds on every multiply-add. In row order, the checked version
paid only 1.4%. The freeze ticket shows that changing the array accessor
let LLVM 18 remove the checks. How much time that recovers on the M5 is
still open. [Bounds-check ticket](../../context/tasks/array-bounds-check-freeze.md)

The sieve fill comes next. Unchecked MML took about 12% longer than checked
MML by median. The measured binaries show one integer written per iteration
in the unchecked fill and sixteen in the checked fill. Timing the fill on
its own would tell us how much of the gap it explains.
[Measured disassembly](2026-12-23/verification/loop-disassembly.txt)

For FizzBuzz, I'd profile the buffered output path. Ordinary MML took
141 ms to C's 298 ms. With explicit buffers, C finished in 43 ms and MML
in 60 ms. MML spent 20.54 ms more in user space and 3.64 ms less in the
kernel. Formatting and copying are the first places to look.
[FizzBuzz measurements](2026-12-23/fizzbuzz.csv)

## Measurement details

The seven main groups cover 52 configurations and 4,790 timed executions.
All recorded exit codes were zero. Each command ran 200 times for sieve,
quicksort, and Euclidean, 50 times for matmul, and 20 times for N-Queens,
Ackermann, and FizzBuzz. Four archived MML optimization-level and tail-call
groups are outside these counts and standings.

Hyperfine timed a fresh process in each sample, including startup and
shutdown. Builds were outside the timed commands. A separate output check
confirmed the numerical answers. Each FizzBuzz stream had 10,000,000 lines
and 68,074,073 bytes. Its SHA-256 digest was
`049663924ef63e4ac6dc67fb319745b8e2122bcb2e7231928c23d4c628962bf9`.
[Recorded outputs and digests](2026-12-23/verification/outputs.json) ·
[December measurements](2026-12-23/) · [October baseline](2026-10-04-int32-and-abi/)

The main MML builds used O3, frontend tail-call optimization, and `--cpu native`.
The IR identifies Apple M5 and Homebrew Clang 23.1.1. C used Clang O3, LTO,
and native targeting. Rust used `rustc -O`, which sets optimization level 3.
Its recipe requests neither a native CPU target nor cross-crate LTO. The
suite didn't vary those flags to measure their effect on Rust's standings.
Go used `go build`. GraalVM native images used O3 with native targeting.
JVM entries include VM startup. [rustc optimization flag](https://doc.rust-lang.org/rustc/command-line-arguments.html#-o-optimize-your-code)

The December checkout was `4e9a12a7` on `main`. The timing logs record the
commands and samples. A separate check of the installed `mmlc --help`
returned the build stamp `2026-11-20T17:58:34.001800Z-ae063f44`. The
benchmark harness didn't record a compiler revision at run time. Commit
`0122fb22` had already added `nsw` to integer addition and multiplication
in the history of `ae063f44`, consistent with the emitted IR.
[Build recipes](../Makefile) · [Toolchain metadata](2026-12-23/ir/MatMulSafe_opt.ll)

## Appendix A. From emitted IR to optimized IR

The emitted module contains MML's typed arithmetic and function bodies.
Local functions have entries and capture layouts. A native array call can
go through an ABI adapter that packs the array's length and pointer.

LLVM then links in the runtime. It can see the caller, adapter, and array
accessor together. In an unchecked loop, all three often fold down to an
address calculation and a load or store. A checked loop also needs a way
to report an invalid access wherever LLVM can't prove the index is valid.
Unused functions drop out of the executable.
[Compiler design](../../docs/design/compiler-design.md) · [Array runtime](../../modules/mmlc-lib/src/main/resources/mml_runtime.c)

The table lists filenames relative to the [IR archive](2026-12-23/ir/).

| Emitted LLVM IR                          | Optimized LLVM IR         |
| ---------------------------------------- | ------------------------- |
| [Ackermann-arm64-apple-macosx.ll]        | [Ackermann_opt.ll]        |
| [EuclideanExt-arm64-apple-macosx.ll]     | [EuclideanExt_opt.ll]     |
| [Fizzbuzz-arm64-apple-macosx.ll]         | [Fizzbuzz_opt.ll]         |
| [FizzbuzzBuffered-arm64-apple-macosx.ll] | [FizzbuzzBuffered_opt.ll] |
| [MatMul-arm64-apple-macosx.ll]           | [MatMul_opt.ll]           |
| [MatMulNested-arm64-apple-macosx.ll]     | [MatMulNested_opt.ll]     |
| [MatMulOpt-arm64-apple-macosx.ll]        | [MatMulOpt_opt.ll]        |
| [MatMulOptNested-arm64-apple-macosx.ll]  | [MatMulOptNested_opt.ll]  |
| [MatMulOptSafe-arm64-apple-macosx.ll]    | [MatMulOptSafe_opt.ll]    |
| [MatMulSafe-arm64-apple-macosx.ll]       | [MatMulSafe_opt.ll]       |
| [Nqueens-arm64-apple-macosx.ll]          | [Nqueens_opt.ll]          |
| [Quicksort-arm64-apple-macosx.ll]        | [Quicksort_opt.ll]        |
| [QuicksortSafe-arm64-apple-macosx.ll]    | [QuicksortSafe_opt.ll]    |
| [Sieve-arm64-apple-macosx.ll]            | [Sieve_opt.ll]            |
| [SieveSafe-arm64-apple-macosx.ll]        | [SieveSafe_opt.ll]        |

Twelve pairs came directly from the measured builds. Sieve, ordinary matmul,
and interchanged matmul share IR filenames across build configurations.
Their last original pairs are in [o3-no-tco](2026-12-23/ir/o3-no-tco/).

For those three main programs, isolated builds recovered the IR. Each
rebuild's complete Mach-O `__TEXT,__text` section matched the measured
executable byte for byte. The archive shortens the path in the introductory
module-ID comment.

## Appendix B. What LLVM did with the benchmark loops

### Matrix multiplication

The emitted row-wise helper carries the matrices and row indices in a typed
environment. Its inner loop visits adjacent elements of B and C. After
inlining, LLVM broadcasts one A element and updates four groups of four
Int32 values. On the M5 the loop issues four `mla.4s` instructions per
iteration. [Measured binary disassembly](2026-12-23/verification/loop-disassembly.txt)

In column order, successive B elements sit 2,000 bytes apart. LLVM calls the
optimized block `vector.body`, but its two multiply-add chains use scalar
`i32`. The nested versions take 8.65 ms in row order and 23.72 ms in column
order. [Emitted helper](2026-12-23/ir/MatMulOptNested-arm64-apple-macosx.ll#L425) ·
[Row loop](2026-12-23/ir/MatMulOptNested_opt.ll#L94) · [Column loop](2026-12-23/ir/MatMulNested_opt.ll#L84)

The ordinary O3 column loop carries two scalar sums in `phi i32`
instructions and advances the index by two. LLVM marked it
`llvm.loop.isvectorized` even though each multiply-add operates on one
integer. The archive has O3 IR for this loop. The O1 evidence comes from
the measured binary. Verification rebuilds reproduced O1's inner-loop bytes
at O3 with IC1 and the four-lane instructions at IC4 and IC8.
[Ordinary column IR](2026-12-23/ir/MatMul_opt.ll#L84) ·
[Disassembled loops](2026-12-23/verification/loop-disassembly.txt)

### The array bounds-check freeze

Both checked programs start with calls to checked accessors. Their index
arithmetic already has signed no-wrap flags. In optimized IR, LLVM reads
the 250,000-element length from this frozen aggregate.

```llvm
%.fr = freeze %struct.IntArray { i32 250000, ptr poison }
```

In column order, six bounds-failure exits survive in `matmulsafe_main`.
Each scalar multiply-add iteration takes two bounds tests plus the branch
that decides whether to repeat the loop.
In row order, LLVM finds a contiguous range where it can do 16 updates
per iteration. Only the remaining scalar path needs per-element checks.

On LLVM 18, removing the data-pointer null test let the optimizer recover
the unchecked loop for these known lengths. December reproduces the
symptom on the M5. The proposed change still needs verification that array
constructors and out-of-bounds accesses behave correctly. Its speedup on
this host hasn't been measured. [Freeze ticket](../../context/tasks/array-bounds-check-freeze.md) ·
[Checked column loop](2026-12-23/ir/MatMulSafe_opt.ll#L129) · [Checked row loop](2026-12-23/ir/MatMulOptSafe_opt.ll#L205)

### Quicksort and sieve

Unchecked quicksort inlines the swap into the partition scan. Checked
quicksort first compares the scan index with the array length. When an
element belongs below the pivot, the scan calls a separate checked swap.
The indices depend on the input data, so the constant-length matmul
experiment explains only part of this case.
[Unchecked partition](2026-12-23/ir/Quicksort_opt.ll#L111) · [Checked scan](2026-12-23/ir/QuicksortSafe_opt.ll#L191)

LLVM recognizes unchecked sieve initialization as a repeated Int32 fill
(`llvm.experimental.memset.pattern`). In the measured binary this becomes
one scalar store per iteration. The checked build keeps an explicit loop
and writes 16 ones per iteration. Both builds vectorize the final sum.
The fill could explain some of the 0.84 ms gap. Only the whole program was timed.
[Unchecked fill](2026-12-23/ir/Sieve_opt.ll#L80) · [Checked fill](2026-12-23/ir/SieveSafe_opt.ll#L95)
· [Measured fill loops](2026-12-23/verification/loop-disassembly.txt)

### Recursive arithmetic and search

N-Queens folds the local safety scan into the solver and expands the fixed
12-column search. It accesses the board directly and makes a recursive
call when it descends a row.

Ackermann uses the inner recursive call's result as an argument. Its outer
step becomes a loop over two integers. Euclidean inlines its arithmetic
helpers and carries remainders and coefficients around the loop. None of
these three kernels allocates a closure or calls through a function pointer
in its arithmetic path. [N-Queens](2026-12-23/ir/Nqueens_opt.ll#L170) ·
[Ackermann](2026-12-23/ir/Ackermann_opt.ll#L81) · [Euclidean](2026-12-23/ir/EuclideanExt_opt.ll#L19)

### FizzBuzz

On each numeric line, ordinary FizzBuzz calls `int_to_str`, passes the
result to `println`, and frees the string. The buffered version allocates
its output buffer once and reuses stack storage for digits. Its loop handles
copies and flushes. There is no temporary string to free.
[Ordinary numeric branch](2026-12-23/ir/Fizzbuzz_opt.ll#L48) · [Buffered loop](2026-12-23/ir/FizzbuzzBuffered_opt.ll#L49)

## Appendix C. What the protocol calls cost

For the concrete arithmetic and conversions used here, the compiler selects
the instance before execution.

With `Num Int`, the emitted IR already has `mul nsw i32` and `add nsw i32`.
Both operands are integers. There is no boxing, dictionary argument, or
operator call to inline. The October templates emitted plain add and multiply.
December's `nsw` flags let LLVM assume that the signed results fit in
32 bits. Overflow produces LLVM's poison value. Subtraction emits plain
`sub` and wraps. [Integer operator definitions](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/StandardOperators.scala#L102) ·
[MML integer semantics](../../docs/language-reference.md#basic-types) ·
[LLVM arithmetic semantics](https://llvm.org/docs/LangRef.html#add-instruction)

The matrix inputs range from −50 to 49. Even a sum of 500 products has
absolute value at most 1,250,000, well within Int32. The row loop vectorized.
The timings don't isolate any benefit from `nsw`.
[Emitted arithmetic](2026-12-23/ir/MatMulSafe-arm64-apple-macosx.ll#L414) ·
[Vector arithmetic](2026-12-23/ir/MatMulOptNested_opt.ll#L112)

FizzBuzz used to call `int_to_str` explicitly. Its current `to_str n` selects
that same implementation. In emitted IR, an ABI adapter takes the integer
and repacks the returned string descriptor. After optimization, the stack slot
is gone. The call passes one integer directly to `int_to_str`. Formatting
and allocating the owned string cost time. Instance selection adds nothing
to that path. [Instance mapping](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/StandardConversions.scala) ·
[Emitted adapter](2026-12-23/ir/Fizzbuzz-arm64-apple-macosx.ll#L347) · [Optimized call](2026-12-23/ir/Fizzbuzz_opt.ll#L48)

User-defined constrained generics and higher-order protocol members need
their own workloads. These execution timings also leave compiler time and
code growth from specialization unmeasured.

[Ackermann-arm64-apple-macosx.ll]: 2026-12-23/ir/Ackermann-arm64-apple-macosx.ll
[Ackermann_opt.ll]: 2026-12-23/ir/Ackermann_opt.ll
[EuclideanExt-arm64-apple-macosx.ll]: 2026-12-23/ir/EuclideanExt-arm64-apple-macosx.ll
[EuclideanExt_opt.ll]: 2026-12-23/ir/EuclideanExt_opt.ll
[Fizzbuzz-arm64-apple-macosx.ll]: 2026-12-23/ir/Fizzbuzz-arm64-apple-macosx.ll
[Fizzbuzz_opt.ll]: 2026-12-23/ir/Fizzbuzz_opt.ll
[FizzbuzzBuffered-arm64-apple-macosx.ll]: 2026-12-23/ir/FizzbuzzBuffered-arm64-apple-macosx.ll
[FizzbuzzBuffered_opt.ll]: 2026-12-23/ir/FizzbuzzBuffered_opt.ll
[MatMul-arm64-apple-macosx.ll]: 2026-12-23/ir/MatMul-arm64-apple-macosx.ll
[MatMul_opt.ll]: 2026-12-23/ir/MatMul_opt.ll
[MatMulNested-arm64-apple-macosx.ll]: 2026-12-23/ir/MatMulNested-arm64-apple-macosx.ll
[MatMulNested_opt.ll]: 2026-12-23/ir/MatMulNested_opt.ll
[MatMulOpt-arm64-apple-macosx.ll]: 2026-12-23/ir/MatMulOpt-arm64-apple-macosx.ll
[MatMulOpt_opt.ll]: 2026-12-23/ir/MatMulOpt_opt.ll
[MatMulOptNested-arm64-apple-macosx.ll]: 2026-12-23/ir/MatMulOptNested-arm64-apple-macosx.ll
[MatMulOptNested_opt.ll]: 2026-12-23/ir/MatMulOptNested_opt.ll
[MatMulOptSafe-arm64-apple-macosx.ll]: 2026-12-23/ir/MatMulOptSafe-arm64-apple-macosx.ll
[MatMulOptSafe_opt.ll]: 2026-12-23/ir/MatMulOptSafe_opt.ll
[MatMulSafe-arm64-apple-macosx.ll]: 2026-12-23/ir/MatMulSafe-arm64-apple-macosx.ll
[MatMulSafe_opt.ll]: 2026-12-23/ir/MatMulSafe_opt.ll
[Nqueens-arm64-apple-macosx.ll]: 2026-12-23/ir/Nqueens-arm64-apple-macosx.ll
[Nqueens_opt.ll]: 2026-12-23/ir/Nqueens_opt.ll
[Quicksort-arm64-apple-macosx.ll]: 2026-12-23/ir/Quicksort-arm64-apple-macosx.ll
[Quicksort_opt.ll]: 2026-12-23/ir/Quicksort_opt.ll
[QuicksortSafe-arm64-apple-macosx.ll]: 2026-12-23/ir/QuicksortSafe-arm64-apple-macosx.ll
[QuicksortSafe_opt.ll]: 2026-12-23/ir/QuicksortSafe_opt.ll
[Sieve-arm64-apple-macosx.ll]: 2026-12-23/ir/Sieve-arm64-apple-macosx.ll
[Sieve_opt.ll]: 2026-12-23/ir/Sieve_opt.ll
[SieveSafe-arm64-apple-macosx.ll]: 2026-12-23/ir/SieveSafe-arm64-apple-macosx.ll
[SieveSafe_opt.ll]: 2026-12-23/ir/SieveSafe_opt.ll
