# Elapsed calculation and existing-age classification

This investigation starts at local main, `93032cc88db3beae2ece27d69cc559cf38f78878`
(version 0.1.0.9005), on branch `optimization/elapsed-and-classification`.
The original mixed-age checkout and its untracked comparative directory are preserved.
The primary review report is [optimization_summary.md](reports/optimization_summary.md).

Run scripts from this checkout's root. Install the starting commit into an isolated
library before changing production code:

```sh
mkdir -p /tmp/agecraft-elapsed-baseline
R CMD INSTALL --preclean --library=/tmp/agecraft-elapsed-baseline .
Rscript benchmarks/elapsed_and_classification/run_all.R baseline /tmp/agecraft-elapsed-baseline
Rscript benchmarks/elapsed_and_classification/verify.R baseline /tmp/agecraft-elapsed-baseline
Rscript benchmarks/elapsed_and_classification/profiling/profile.R baseline /tmp/agecraft-elapsed-baseline
Rscript benchmarks/elapsed_and_classification/experiments/screen.R
mkdir -p /tmp/agecraft-elapsed-optimized
R CMD INSTALL --preclean --library=/tmp/agecraft-elapsed-optimized .
Rscript benchmarks/elapsed_and_classification/run_all.R optimized /tmp/agecraft-elapsed-optimized
Rscript benchmarks/elapsed_and_classification/verify.R optimized /tmp/agecraft-elapsed-optimized
```

For a new baseline after implementation, use a separate checkout at the starting
commit. The runner saves each row and resumes by operation, size, category count,
and scenario. Move existing CSVs aside for a fresh run. Do not combine different
source revisions under the same phase name. Benchmark dependencies are development
only. No package installation occurs in measurement scripts.

Always use `--preclean`: development tests can leave debug native objects that
ordinary installation reuses. The rejected debug-build pilot is preserved separately
and excluded from accepted comparisons.
