"""Measure the binaries selected by the benchmark Makefile, with bounded executions."""

import json
import os
from pathlib import Path
import shlex
import sys

from process import run_command

RUNS = 10
SECONDS_PER_RUN = 300
DEFAULT_WARMUPS = 2
NBODY_WARMUPS = 3


def measure(output_dir, binaries):
    output_dir.mkdir(parents=True, exist_ok=True)
    failures = []
    for binary in binaries:
        name = Path(binary).name
        arguments = []
        warmups = DEFAULT_WARMUPS
        if name.startswith("sieve-"):
            arguments = ["100000" if name.endswith("-no-tco") else "10000000"]
        elif name.startswith("nbody-"):
            arguments = ["50000000"]
            warmups = NBODY_WARMUPS
        command = shlex.join(["timeout", "--signal=KILL", str(SECONDS_PER_RUN), binary, *arguments])
        if not Path(binary).is_file() or not os.access(binary, os.X_OK):
            message = f"Missing or non-executable benchmark binary: {binary}"
            print(message, flush=True)
            (output_dir / f"{name}.hyperfine.log").write_text(message + "\n")
            code = 127
        else:
            # Allow every invocation its full limit plus 100 seconds for Hyperfine overhead.
            deadline = (warmups + RUNS) * SECONDS_PER_RUN + 100
            code, _ = run_command([
                "hyperfine", "-N", "--warmup", str(warmups), "--runs", str(RUNS),
                "--command-name", shlex.join([name, *arguments]),
                "--output", str(output_dir / f"{name}.output.log"),
                "--export-json", str(output_dir / f"{name}.json"),
                "--export-csv", str(output_dir / f"{name}.csv"), command,
            ], output_dir / f"{name}.hyperfine.log", deadline)
        failures.append({"binary": name, "arguments": arguments, "exit_code": code})
        (output_dir / "status.json").write_text(json.dumps(failures, indent=2) + "\n")
        print(f"{name}: {'pass' if code == 0 else 'FAIL'}", flush=True)
    return int(any(result["exit_code"] for result in failures))


if __name__ == "__main__":
    sys.exit(measure(Path(sys.argv[1]).resolve(), sys.argv[2:]))
