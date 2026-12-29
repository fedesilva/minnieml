| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `bin/matmul-c` | 26.8 ± 0.8 | 25.3 | 28.1 | 3.08 ± 0.10 |
| `bin/matmul-safe-c` | 24.5 ± 0.6 | 24.0 | 26.6 | 2.82 ± 0.07 |
| `bin/matmul-opt-c` | 8.7 ± 0.0 | 8.6 | 8.8 | 1.00 |
| `bin/matmul-restricted-c` | 26.0 ± 0.8 | 25.3 | 29.0 | 2.99 ± 0.09 |
| `bin/matmul-mml` | 25.0 ± 1.1 | 23.9 | 30.6 | 2.88 ± 0.13 |
| `bin/matmul-nested-mml` | 23.9 ± 0.2 | 23.6 | 24.7 | 2.75 ± 0.03 |
| `bin/matmul-safe-mml` | 23.8 ± 0.2 | 23.6 | 24.3 | 2.74 ± 0.02 |
| `bin/matmul-opt-mml` | 8.9 ± 0.1 | 8.7 | 9.2 | 1.03 ± 0.02 |
| `bin/matmul-opt-nested-mml` | 8.7 ± 0.1 | 8.6 | 8.8 | 1.00 ± 0.01 |
| `bin/matmul-opt-safe-mml` | 8.7 ± 0.1 | 8.6 | 8.9 | 1.00 ± 0.01 |
| `bin/matmul-rs` | 24.1 ± 0.4 | 23.7 | 26.4 | 2.77 ± 0.04 |
| `bin/matmul-opt-rs` | 8.8 ± 0.1 | 8.7 | 9.0 | 1.02 ± 0.01 |
| `bin/matmul-go` | 52.8 ± 0.9 | 52.2 | 58.7 | 6.08 ± 0.11 |
| `bin/matmul-bce-go` | 53.9 ± 0.6 | 52.3 | 55.4 | 6.20 ± 0.08 |
| `bin/matmul-opt-go` | 48.2 ± 0.2 | 47.8 | 48.6 | 5.54 ± 0.03 |
| `bin/matmul-opt-bce-go` | 37.6 ± 0.5 | 37.0 | 38.9 | 4.32 ± 0.06 |
| `bin/matmul-java-native` | 71.0 ± 0.7 | 70.3 | 72.5 | 8.16 ± 0.09 |
