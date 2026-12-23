| Command | Mean [ms] | Min [ms] | Max [ms] | Relative |
|:---|---:|---:|---:|---:|
| `bin/matmul-c` | 25.6 ± 0.3 | 25.1 | 26.2 | 2.96 ± 0.05 |
| `bin/matmul-safe-c` | 24.2 ± 0.1 | 24.0 | 24.4 | 2.80 ± 0.02 |
| `bin/matmul-opt-c` | 8.6 ± 0.1 | 8.5 | 8.8 | 1.00 ± 0.01 |
| `bin/matmul-restricted-c` | 25.3 ± 0.1 | 25.1 | 25.7 | 2.93 ± 0.03 |
| `bin/matmul-mml` | 23.7 ± 0.1 | 23.5 | 24.0 | 2.74 ± 0.03 |
| `bin/matmul-nested-mml` | 23.7 ± 0.1 | 23.5 | 24.0 | 2.74 ± 0.03 |
| `bin/matmul-safe-mml` | 45.0 ± 0.8 | 43.8 | 47.2 | 5.20 ± 0.10 |
| `bin/matmul-opt-mml` | 8.7 ± 0.1 | 8.5 | 8.8 | 1.00 ± 0.01 |
| `bin/matmul-opt-nested-mml` | 8.6 ± 0.1 | 8.5 | 8.8 | 1.00 |
| `bin/matmul-opt-safe-mml` | 8.8 ± 0.1 | 8.6 | 8.9 | 1.01 ± 0.01 |
| `bin/matmul-rs` | 24.1 ± 0.4 | 23.6 | 24.9 | 2.79 ± 0.05 |
| `bin/matmul-opt-rs` | 8.8 ± 0.1 | 8.6 | 8.9 | 1.02 ± 0.01 |
| `bin/matmul-go` | 52.3 ± 0.2 | 52.0 | 52.8 | 6.05 ± 0.05 |
| `bin/matmul-bce-go` | 53.6 ± 0.5 | 52.2 | 54.9 | 6.20 ± 0.07 |
| `bin/matmul-opt-go` | 48.2 ± 0.5 | 47.7 | 49.5 | 5.58 ± 0.07 |
| `bin/matmul-opt-bce-go` | 37.1 ± 0.1 | 36.9 | 37.3 | 4.29 ± 0.03 |
| `bin/matmul-java-native` | 70.3 ± 0.2 | 69.9 | 70.7 | 8.13 ± 0.06 |
