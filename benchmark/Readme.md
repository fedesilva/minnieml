# Benchmarks

## N-body

From the repository root, run `make -C benchmark bench-nbody`. This builds checked and
unchecked MML and C, Rust and Go, then runs each executable with 50,000,000 steps.
Hyperfine uses three warmups and ten measured runs per program. Add
`LOG_BENCH_RESULTS=1` to save JSON, CSV and Markdown under `benchmark/results/YYYY-MM-DD/`.

| Command from the repository root | Purpose |
|---|---|
| `make -C benchmark nbody` | Build all six programs |
| `make -C benchmark check-nbody` | Check both reference workloads for every program |
| `make -C benchmark bench-nbody NBODY_STEPS=100000 BENCH_RUNS=2` | Smoke-test the timing command |
| `make -C benchmark bench-nbody-time` | Show macOS resource statistics for each program |

Each program accepts one nonnegative step count. The initial energy is `-0.169075164`.
The final energy is `-0.169087605` at 1,000 steps and `-0.169059907` at 50,000,000.

The [Benchmarks Game specification](https://benchmarksgame-team.pages.debian.net/benchmarksgame/description/nbody.html)
points to the [Java algorithm](https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-javavm-2.html).
All six use its `dt / (d2 * sqrt(d2))` arithmetic order and the
[C reference](https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/nbody-gcc-1.html)
field order. MML and C both store an array of body structs. `nbody-safe.mml` and
`nbody-safe.c` check body indices. The optimizer can eliminate checks when it proves the
index is in range.
See the [Benchmarks Game license](nbody.LICENSE) for the terms of the reference code.

Run `cd benchmark` from the repository root before using the remaining commands below.

## FizzBuzz

Run `make bench-fizzbuzz` separately to compare ordinary and explicitly buffered
FizzBuzz output in C, Go, Rust, and MML. Buffered entries are named
`fizzbuzz-buffered-<language>`. Every program prints ten million lines.
The MML buffered version uses 40 KiB; C, Go, and Rust use 4 KiB. This target is
excluded from `bench` and `bench-mml`.
Use `make bench-fizzbuzz-time` on macOS for `/usr/bin/time -l` resource statistics
for all eight variants. Program output goes to `/dev/null`; timing statistics remain
visible on stderr. This target runs separately from `bench-time`.

## MML collection

Build the 27 MML binaries with `make mml` and time them with `make bench-mml`.
The build requires a published `mmlc`. Run `make clean` before measuring a changed
compiler. The timing collection requires Hyperfine and GNU `timeout` on `PATH`.

Twelve binaries compare O0 through O3 for sieve and the two matrix multiplication
programs. All four levels use self-tail-call optimization and the same input for
each program. At O0, disabling that optimization can exhaust the stack because
the sieve and matrix initializers recurse once per element.

Run the comparisons separately with
`make bench-self-sieve`, `make bench-self-matmul` or `make bench-self-matmul-opt`.
Append `-time` to any of these targets for macOS resource statistics.

Every sieve benchmark uses 10,000,000. This is also the default when running an
MML sieve binary directly. The optional limit accepts integers from 2 to 10,000,000.

```sh
bin/sieve-mml 10000000
bin/sieve-safe-mml 10000000
bin/sieve-mml-O0-tco 10000000
```

In `bench-mml`, the two n-body binaries run 50,000,000 steps with three warmups each.
Other binaries receive two warmups. All use ten measured runs with a 300-second limit per
invocation. Results include Hyperfine JSON/CSV, captured output, logs, and status JSON
with command arguments. The CI summary displays arguments beside the binary name.
Compilation duration is separate from execution timing. Measurements include process
startup, timeout-wrapper overhead, and output capture; these can dominate short runs.
Successful execution does not independently establish output correctness.
