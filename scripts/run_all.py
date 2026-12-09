import subprocess
import sys
import time

steps = [
    [sys.executable, "scripts/01_extract_sql.py"],
    ["Rscript", "scripts/02_bioc_qc_and_r_model.R"],
    ["Rscript", "scripts/03_permutation_null_benchmark.R"],
]

for cmd in steps:
    t0 = time.perf_counter()
    res = subprocess.run(cmd, check=False)
    if res.returncode != 0:
        raise RuntimeError(f"Failed running {' '.join(cmd)} (exit code {res.returncode})")
    print(f"Completed {' '.join(cmd)} in {time.perf_counter() - t0:.2f}s")
