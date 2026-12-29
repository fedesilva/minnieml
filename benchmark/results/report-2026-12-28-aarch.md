# MML benchmark report, December 28, 2026

Apple M5, arm64 macOS · Intrinsic arrays checkpoint · [December 23 report](report-2026-12-23-aarch.md)

The array migration replaces native array families such as `IntArray` with
generic, heap-backed `Array Int`. The compiler emits type-specific array
operations. `xs.[i]` checks bounds, and `xs.![i]` skips that check. This round
captures execution performance while array work continues.
[Compiler design](../../docs/design/compiler-design.md#9-standard-library-injection) ·
[Array work](../../context/tasks/intrinsic-arrays.md)

The changelog also records by-name parameters, executable internalization,
`Double` and n-body, native CPU targeting for Rust, and the switch to
tail-call-enabled O0–O3 comparisons. The timing changes describe the full
checkpoint, which also defines wrapping `Int` addition and multiplication
and checks exceptional division operands in the runtime.
[Compiler changelog](../../context/changelog.md) ·
[Integer arithmetic](../../docs/language-reference.md#basic-types)

## Gains, losses, and standings

- **Checked column-wise matmul** fell from **44.95 to 23.84 ms**, a 47% drop.
  It finished within 0.05 ms of unchecked nested MML. The optimized inner
  loop keeps two scalar partial sums and drops the per-access bounds branches.
- **Checked quicksort** fell from **48.18 to 42.28 ms**. It went from 8.71%
  behind checked C to 7.67% ahead. Its overhead against unchecked MML went
  from 21.62% to 1.36%. Bounds checks still appear in the partition code.
- **Sieve** slowed in both MML variants. At the same ten-million limit,
  checked MML remained faster than unchecked MML, and both trailed C.
- **N-body** joins the suite at 50 million steps. Checked MML took **919.20 ms**,
  0.58% longer than checked C and 5.33% less time than unchecked MML.

## Benchmark results

Times are mean elapsed milliseconds. The ± value is the December 28 sample
standard deviation. **23 vs C** and **28 vs C** use each day's matching C
reference and `100 × (implementation mean / C mean − 1)`. Negative values
mean lower elapsed time. **Δ pp** is the change in that gap in percentage
points. Ratios and differences use unrounded means.
[December 23 samples](2026-12-23/) · [December 28 samples](2026-12-28/)

### Matrix multiplication

The input stays at two 500×500 Int32 matrices. The column-wise `i-j-k` loop
strides through B. The row-wise `i-k-j` loop visits consecutive elements of
B and C. Column-wise entries use `matmul-c`, except the checked pair, which
uses `matmul-safe-c`. All row-wise entries use `matmul-opt-c`.

| Executable              | Dec 23 ms | Dec 28 ms ± SD |  23 vs C |  28 vs C |   Δ pp |
| ----------------------- | --------: | -------------: | -------: | -------: | -----: |
| `matmul-c`              |     25.62 |   26.78 ± 0.82 |    0.00% |    0.00% |   0.00 |
| `matmul-safe-c`         |     24.17 |   24.53 ± 0.62 |    0.00% |    0.00% |   0.00 |
| `matmul-opt-c`          |      8.65 |    8.70 ± 0.04 |    0.00% |    0.00% |   0.00 |
| `matmul-restricted-c`   |     25.32 |   26.02 ± 0.77 |   −1.17% |   −2.82% |  −1.65 |
| `matmul-mml`            |     23.71 |   25.04 ± 1.14 |   −7.48% |   −6.48% |  +1.00 |
| `matmul-nested-mml`     |     23.72 |   23.88 ± 0.23 |   −7.41% |  −10.81% |  −3.39 |
| `matmul-safe-mml`       |     44.95 |   23.84 ± 0.15 |  +85.97% |   −2.83% | −88.80 |
| `matmul-opt-mml`        |      8.65 |    8.92 ± 0.13 |   +0.05% |   +2.59% |  +2.54 |
| `matmul-opt-nested-mml` |      8.65 |    8.70 ± 0.06 |   −0.03% |   +0.09% |  +0.12 |
| `matmul-opt-safe-mml`   |      8.77 |    8.70 ± 0.07 |   +1.40% |   +0.08% |  −1.31 |
| `matmul-rs`             |     24.10 |   24.05 ± 0.37 |   −5.93% |  −10.18% |  −4.25 |
| `matmul-opt-rs`         |      8.78 |    8.84 ± 0.06 |   +1.50% |   +1.65% |  +0.15 |
| `matmul-go`             |     52.28 |   52.85 ± 0.94 | +104.02% |  +97.38% |  −6.65 |
| `matmul-bce-go`         |     53.60 |   53.93 ± 0.61 | +109.19% | +101.41% |  −7.78 |
| `matmul-opt-go`         |     48.21 |   48.18 ± 0.16 | +457.38% | +454.05% |  −3.33 |
| `matmul-opt-bce-go`     |     37.08 |   37.55 ± 0.46 | +328.73% | +331.82% |  +3.10 |
| `matmul-java-native`    |     70.26 |   70.96 ± 0.67 | +174.22% | +165.00% |  −9.22 |

Checked column-wise MML took 89.49% longer than its unchecked nested
counterpart on December 23. On December 28 they averaged 23.84 and 23.88 ms.
The same comparison by median is 23.80 and 23.82 ms. In row order, checked MML,
unchecked nested MML, and C all round to 8.70 ms. The ordinary unchecked
column variant rose from 23.71 to 25.04 ms, and ordinary C rose from 25.62
to 26.78 ms. The unchecked nested form moved by 0.16 ms.

#### What changed in the checked column loop

The old native accessor checked the data pointer as well as the index. The
December 23 optimized IR froze an array header with a known length and an
unknown data pointer. Two bounds tests remained in each multiply-add iteration.
The new getter passes only the length and index to `__mml_array_check`, which
uses a single unsigned comparison and calls a cold failure handler on error.
LLVM can see the array length of
250,000 and the loop bound of 500. In the optimized column loop it emits four
scalar loads and two multiply-add chains, then advances by two and branches
on reaching 500. LLVM removes the array bounds branches from that loop. The
measurements capture the combined effect of this and the other code changes.
[December 23 optimized IR](2026-12-23/ir/MatMulSafe_opt.ll#L129) ·
[December 28 emitted getter](2026-12-28/ir/MatMulSafe-arm64-apple-macosx.ll#L271) ·
[December 28 optimized loop](2026-12-28/ir/MatMulSafe_opt.ll#L84)

The checked row-wise loop already updated sixteen entries per vector iteration
on December 23, followed by a scalar tail with bounds checks. The December 28
loop updates the first 496 entries in groups of sixteen and the last four in
one vector operation. LLVM eliminates the bounds branches from both parts.
[December 23 row tail](2026-12-23/ir/MatMulOptSafe_opt.ll#L245) ·
[December 28 row loop and tail](2026-12-28/ir/MatMulOptSafe_opt.ll#L99)

### Quicksort

Each entry sorts one million Int32 values. Checked MML uses checked C as its
reference. Other entries use ordinary C. Unchecked MML and C finished within
0.15 ms. Checked MML's advantage over checked C also holds by median (7.71%).

| Executable               | Dec 23 ms | Dec 28 ms ± SD | 23 vs C | 28 vs C |   Δ pp |
| ------------------------ | --------: | -------------: | ------: | ------: | -----: |
| `quicksort-c`            |     40.19 |   41.57 ± 0.39 |   0.00% |   0.00% |   0.00 |
| `quicksort-safe-c`       |     44.32 |   45.79 ± 0.42 |   0.00% |   0.00% |   0.00 |
| `quicksort-mml`          |     39.61 |   41.71 ± 0.42 |  −1.44% |  +0.35% |  +1.79 |
| `quicksort-safe-mml`     |     48.18 |   42.28 ± 0.71 |  +8.71% |  −7.67% | −16.38 |
| `quicksort-rs`           |     40.18 |   42.19 ± 0.52 |  −0.04% |  +1.50% |  +1.54 |
| `quicksort-go`           |     45.96 |   48.19 ± 0.40 | +14.36% | +15.93% |  +1.57 |
| `java -cp bin Quicksort` |     78.77 |   80.73 ± 1.30 | +95.99% | +94.22% |  −1.77 |
| `quicksort-java-native`  |     46.36 |   48.44 ± 0.80 | +15.36% | +16.53% |  +1.17 |

The December 23 checked partition called a separate swap function. The
December 28 optimized partition contains the swap loads and stores directly.
Its bounds-failure paths still cover the pivot, scan, and calculated swap
indices. The measurements time the whole sort, including initialization.
[December 23 partition](2026-12-23/ir/QuicksortSafe_opt.ll#L191) ·
[December 28 partition](2026-12-28/ir/QuicksortSafe_opt.ll#L18)

### Sieve

Both rounds count primes through ten million. Every row uses ordinary C as
its reference. Checked MML took 8.70% less time than unchecked MML in this
round and 2.25% more than C. Against C, the December 23 mean showed a 0.88%
lead for checked MML and the median showed a 0.50% deficit. The December 28
median deficit was 3.01%.

| Executable           | Dec 23 ms | Dec 28 ms ± SD |  23 vs C |  28 vs C |  Δ pp |
| -------------------- | --------: | -------------: | -------: | -------: | ----: |
| `sieve-c`            |      7.64 |    7.94 ± 0.59 |    0.00% |    0.00% |  0.00 |
| `sieve-mml`          |      8.41 |    8.89 ± 0.35 |  +10.13% |  +12.00% | +1.87 |
| `sieve-safe-mml`     |      7.57 |    8.12 ± 0.49 |   −0.88% |   +2.25% | +3.13 |
| `sieve-rs`           |      7.62 |    8.42 ± 0.71 |   −0.23% |   +6.09% | +6.32 |
| `sieve-go`           |     10.84 |   11.58 ± 0.40 |  +41.86% |  +45.91% | +4.04 |
| `java -cp bin Sieve` |     45.91 |   47.98 ± 1.40 | +500.86% | +504.42% | +3.56 |
| `sieve-java-native`  |     14.20 |   15.46 ± 1.07 |  +85.85% |  +94.72% | +8.87 |

The checked IR fills sixteen slots with four vector stores per iteration.
The unchecked IR expresses the fill as a repeated Int32 pattern. Both sum
the final flags with vectors. The saved samples measure the entire program,
so they leave the time spent in the fill undetermined.
[Checked fill](2026-12-28/ir/SieveSafe_opt.ll#L387) ·
[Unchecked fill](2026-12-28/ir/Sieve_opt.ll#L373)

In the checked marking loop, LLVM reduces both versions to one unsigned bounds
comparison before each store, plus the loop-exit test. The new bounds check
calls the shared failure handler only on the error path. In the unchecked
marking loop, the old IR advances a 64-bit index with a no-wrap increment.
The new IR advances a wrapping 32-bit index and sign-extends it for each store.
The full-program timings leave the cost of that loop change undetermined.
[Old checked loop](2026-12-23/ir/SieveSafe_opt.ll#L211) ·
[New checked loop](2026-12-28/ir/SieveSafe_opt.ll#L488) ·
[Old unchecked loop](2026-12-23/ir/Sieve_opt.ll#L143) ·
[New unchecked loop](2026-12-28/ir/Sieve_opt.ll#L433)

### N-body

This is the first six-way n-body result in the dated reports. The MML programs
store five `Body` structs in an array. Each body holds seven `Double` fields.
The emitted IR shows typed slot loads and stores. Both optimized builds use
scalar and vector square roots. The contribution of individual loop changes
to the gap between the two MML builds remains open.
[Benchmark guide](../Readme.md#n-body) ·
[Unchecked optimized IR](2026-12-28/ir/Nbody_opt.ll) ·
[Checked emitted IR](2026-12-28/ir/NbodySafe-arm64-apple-macosx.ll) ·
[Checked optimized IR](2026-12-28/ir/NbodySafe_opt.ll)

| Executable       |  Dec 28 ms ± SD | 28 vs C |
| ---------------- | --------------: | ------: |
| `nbody-c`        |   914.23 ± 3.62 |   0.00% |
| `nbody-safe-c`   |   913.88 ± 4.11 |   0.00% |
| `nbody-mml`      |   970.93 ± 5.00 |  +6.20% |
| `nbody-safe-mml` |   919.20 ± 2.06 |  +0.58% |
| `nbody-rs`       |   840.02 ± 2.68 |  −8.12% |
| `nbody-go`       | 1,597.82 ± 6.78 | +74.77% |

Checked rows use checked C. All other rows use ordinary C. Rust led the
group at 840.02 ms. An earlier five-sample MML comparison recorded 925 and
922 ms for unchecked and checked packed doubles, and 921 and 880 ms for
`Array Body`. The current series measures `Array Body` only, with ten samples
per entry. The earlier run provides context on the layout change.
[Earlier measurements](../../context/tasks/intrinsic-arrays.md#arrays-of-structs-in-programs)

### N-Queens, Euclidean, and Ackermann

N-Queens uses unchecked board accesses. Its elapsed time rose from 41.41 to
42.23 ms, and its lead over C widened by 0.94 points because C slowed more.
Extended Euclidean is short enough that process overhead matters. Its MML–C
mean gap was 0.05 ms. Ackermann's MML lead stayed near 4% by mean and median.

| Executable    | Dec 23 ms | Dec 28 ms ± SD | 23 vs C | 28 vs C |  Δ pp |
| ------------- | --------: | -------------: | ------: | ------: | ----: |
| `nqueens-c`   |     48.92 |   50.45 ± 0.14 |   0.00% |   0.00% |  0.00 |
| `nqueens-go`  |     71.87 |   74.51 ± 0.87 | +46.91% | +47.69% | +0.77 |
| `nqueens-mml` |     41.41 |   42.23 ± 0.10 | −15.35% | −16.29% | −0.94 |
| `nqueens-rs`  |     50.85 |   52.20 ± 0.14 |  +3.94% |  +3.47% | −0.47 |

| Executable          | Dec 23 ms | Dec 28 ms ± SD | 23 vs C | 28 vs C |  Δ pp |
| ------------------- | --------: | -------------: | ------: | ------: | ----: |
| `euclidean-ext-c`   |      1.69 |    1.75 ± 0.18 |   0.00% |   0.00% |  0.00 |
| `euclidean-ext-mml` |      1.71 |    1.80 ± 0.04 |  +1.23% |  +3.10% | +1.87 |
| `euclidean-ext-rs`  |      1.83 |    1.90 ± 0.16 |  +8.51% |  +8.66% | +0.16 |

| Executable           | Dec 23 ms | Dec 28 ms ± SD | 23 vs C | 28 vs C |  Δ pp |
| -------------------- | --------: | -------------: | ------: | ------: | ----: |
| `ackermann-c`        |     98.85 |   99.61 ± 0.83 |   0.00% |   0.00% |  0.00 |
| `ackermann-c-chacho` |     99.06 |   99.74 ± 1.85 |  +0.21% |  +0.13% | −0.09 |
| `ackermann-mml`      |     94.40 |   95.40 ± 1.65 |  −4.50% |  −4.23% | +0.26 |
| `ackermann-rs`       |     99.81 |  102.16 ± 3.24 |  +0.98% |  +2.56% | +1.58 |
| `ackermann-go`       |    102.43 |  103.53 ± 0.64 |  +3.62% |  +3.93% | +0.31 |

### FizzBuzz

Each implementation writes ten million lines. Ordinary rows use ordinary C
as the reference. Buffered rows use buffered C. Ordinary MML fell from
141.19 to 135.30 ms. Ordinary C's mean rose to 307.85 ms, with a 485.45 ms
maximum. The C median barely moved (296.37 to 296.81 ms). By median, ordinary
MML took 54.58% less time than C in the new round. Buffered MML took 41.26%
more time than buffered C by mean and 40.85% more by median.

| Executable              | Dec 23 ms |   Dec 28 ms ± SD |    23 vs C |    28 vs C |   Δ pp |
| ----------------------- | --------: | ---------------: | ---------: | ---------: | -----: |
| `fizzbuzz-c`            |    298.07 |   307.85 ± 42.64 |      0.00% |      0.00% |   0.00 |
| `fizzbuzz-buffered-c`   |     43.27 |     44.67 ± 0.90 |      0.00% |      0.00% |   0.00 |
| `fizzbuzz-mml`          |    141.19 |    135.30 ± 3.86 |    −52.63% |    −56.05% |  −3.42 |
| `fizzbuzz-buffered-mml` |     60.19 |     63.09 ± 1.28 |    +39.12% |    +41.26% |  +2.14 |
| `fizzbuzz-rs`           |  3,612.12 |  3,583.35 ± 7.96 | +1,111.84% | +1,063.98% | −47.86 |
| `fizzbuzz-buffered-rs`  |     67.09 |     67.79 ± 0.86 |    +55.05% |    +51.76% |  −3.28 |
| `fizzbuzz-go`           |  3,857.98 | 3,882.50 ± 27.54 | +1,194.33% | +1,161.15% | −33.18 |
| `fizzbuzz-buffered-go`  |     88.76 |     89.06 ± 0.89 |   +105.15% |    +99.39% |  −5.76 |

## MML optimization levels

Both dates use self-tail-call optimization for these comparisons. The table
shows mean milliseconds for each date and workload. Column-wise matmul still favors
O1 (19.11 ms) over O3 (23.82 ms). The saved O1 IR has four independent scalar
partial sums in the column loop. O3 has two. Row-wise matmul at O0 fell 8.2%,
from 194.18 to 178.22 ms. Row-wise O2 and O3 both finished below 8.8 ms.
[O1 column loop](2026-12-28/ir/o1-tco/MatMul_opt.ll#L91) ·
[O3 column loop](2026-12-28/ir/o3-tco/MatMul_opt.ll#L84)

| Level | Sieve 23 | Sieve 28 | Column 23 | Column 28 | Row 23 | Row 28 |
| ----- | -------: | -------: | --------: | --------: | -----: | -----: |
| O0    |    19.79 |    19.34 |    122.44 |    122.34 | 194.18 | 178.22 |
| O1    |     9.15 |     9.52 |     18.88 |     19.11 |  35.36 |  35.86 |
| O2    |     8.42 |     9.07 |     23.69 |     23.80 |   8.67 |   8.68 |
| O3    |     8.60 |     9.10 |     23.76 |     23.82 |   8.58 |   8.79 |

## Measurement and archive

The 11 Hyperfine groups contain 70 configurations and 7,250 timed executions.
Every recorded exit code is zero. Sieve, quicksort, Euclidean, and the three
optimization groups have 200 samples per configuration. Matmul has 50,
N-Queens, Ackermann, and FizzBuzz have 20, and n-body has 10. Timings include
process startup, allocation, computation, output, and cleanup. JVM timings
include VM startup. Compilation, including borrow analysis, happens before timing.

The checkout and installed `mmlc` build stamp both identify `a472b33c` on
`dev/intrinsic-arrays`. The Hyperfine exports record commands and timings.
Compiler and machine identification come from the matching build artifacts and
the local compiler stamp. The build recipes default to MML O3 with `--cpu native`
and self-tail-call optimization, C `-O3 -flto -march=native`, and Rust
`-O -C target-cpu=native`. The archived IR records `apple-m5` and Homebrew
Clang 23.1.1. December 23 used `rustc -O` without native targeting.
[Build recipes](../Makefile) · [IR target metadata](2026-12-28/ir/MatMulSafe_opt.ll#L580)

Separate runs of the existing binaries confirmed 664,579 primes, quicksort's
median of 32,767, matrix trace −286,176, 14,200 N-Queens solutions, Euclidean
checksum 50,024,579, and Ackermann's 8,189. All n-body binaries printed
`-0.169075164` initially and finished at `-0.169087605` after 1,000 steps
and `-0.169059907` after 50 million steps. Each FizzBuzz stream
contained 10,000,000 lines and 68,074,073 bytes with SHA-256
`049663924ef63e4ac6dc67fb319745b8e2122bcb2e7231928c23d4c628962bf9`.

The archive contains emitted and optimized LLVM IR for all 29 MML builds.
The 17 cross-language suite entries are at the root, and the 12 self-comparison builds
are in `o0-tco` through `o3-tco`. All come from the existing build artifacts.
The optimized files use a filename in the opening module-ID comment so the
archive carries no machine-local build paths. The timings are the saved run.
[Timing exports](2026-12-28/) · [IR archive](2026-12-28/ir/)
