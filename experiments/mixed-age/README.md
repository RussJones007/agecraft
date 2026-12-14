# Mixed-unit age experiment

This directory is an isolated experiment on `mixed-age`, created from local main
`93032cc88db3beae2ece27d69cc559cf38f78878` (package 0.1.0.9005). It does not add
production APIs, modify production source/dependencies, increment the package
version, or merge into main. Experimental functions are sourced explicitly.

The experiment compares numeric unit attributes (A), raw/integer vctrs records
(B), scalar/raw/RLE adaptive storage (C), and contextual mixed-unit boundaries
with direct native date classification (D). The baseline is the checked-in
homogeneous age vector and existing fused homogeneous classifier.

Read [the recommendation](recommendation.md) for the decision matrix;
[architecture_review.md](architecture_review.md) for the current implementation;
[representation_comparison.md](representation_comparison.md) for storage and
class relationships; [semantic_analysis.md](semantic_analysis.md) for calendar
ambiguity and precision; [functional_comparison.md](functional_comparison.md) for
vector/tidyverse behavior; and [correctness_results.md](correctness_results.md)
for tests and limits. Measured tables are in [performance_results.md](performance_results.md)
and [memory_results.md](memory_results.md).

## Reproduce from the repository root

Use the package's installed build dependencies plus devtools, bench, lobstr,
testthat, dplyr, tidyr, tibble and pillar. No dependency installation or network
access is performed by these scripts. RcppDate and a C++ compiler are required.
The exact local versions are recorded in results/session-info.txt.

```sh
Rscript experiments/mixed-age/prepare.R
Rscript experiments/mixed-age/run-tests.R > experiments/mixed-age/results/prototype-tests.log 2>&1
Rscript -e 'devtools::test()' > experiments/mixed-age/results/package-tests.log 2>&1
Rscript experiments/mixed-age/tidyverse-probes.R > experiments/mixed-age/results/tidyverse.log 2>&1
Rscript experiments/mixed-age/dispatch-probes.R > experiments/mixed-age/results/dispatch.log 2>&1
Rscript experiments/mixed-age/operation-probes.R > experiments/mixed-age/results/operations.log 2>&1
Rscript experiments/mixed-age/benchmark.R > experiments/mixed-age/results/benchmark.log 2>&1
Rscript experiments/mixed-age/supplement.R > experiments/mixed-age/results/supplement.log 2>&1
Rscript experiments/mixed-age/legacy-reporting.R > experiments/mixed-age/results/legacy-reporting.log 2>&1
Rscript experiments/mixed-age/epidemiology.R > experiments/mixed-age/results/epidemiology.log 2>&1
Rscript experiments/mixed-age/memory-audit.R > experiments/mixed-age/results/memory-audit.log 2>&1
Rscript experiments/mixed-age/refresh-native.R
Rscript experiments/mixed-age/refresh-constructors.R > experiments/mixed-age/results/constructor-refresh.log 2>&1
Rscript experiments/mixed-age/capture-environment.R
Rscript experiments/mixed-age/assemble-results.R
Rscript experiments/mixed-age/render-results.R
Rscript experiments/mixed-age/verify-results.R
```

The full grid uses 10, 100, 1,000, 10,000, 100,000, 1 million and 10 million
observations across homogeneous, 95% years, equal cyclic units, random units,
long runs and synthetic epidemiologic unit frequencies. Set `MIXED_MAX_N=10000`
for a short run of the main/memory grid. Set MIXED_RESULTS_DIR=experiments/mixed-age/results/smoke when testing the main runner to preserve existing full-grid exports; supplement runs through one million.
Generate data with fixed seeds. Input generation and C++ compilation are outside
timed expressions. Shared and observation-specific reference dates are compared.
All benchmark inputs are synthetic; frequencies are illustrative rather than
externally validated surveillance distributions.

`prepare.R` regenerates calendar-utils.h from the baseline unexported scalar
helpers. This reuses the existing anniversary implementation without changing
production source or introducing duplicate exported C++ symbols. Reproduction
against another main revision is a new experiment and must record that revision.

The initial run's trailing parser error and the successful current-runner smoke check are documented in results/provenance.txt. The full timing grid was saved and verified; final constructor and native measurements were refreshed.

## Outputs and interpretation

- timings.csv: absolute median seconds, aggregate allocated R bytes, GC and iteration counts.
- objects.csv and objects-audited.csv: final attribute-inclusive memory audit; objects-initial.csv retains the initial main-run measurements, explicitly labeled as lobstr when applicable.
- supplement.csv: exact/approximate conversion, calendar comparison, mixed staging and definition-validation timings.
- benchmark-errors.csv: unsupported operations retained as evidence.
- tidyverse.csv, operations.csv, dispatch.csv: capability/semantic probes.
- legacy-reporting.csv: current automatic reporting baseline and lossless completed-report conversion to raw records.
- epidemiology.csv: synthetic neonatal/infant/adult-shaped date workload timings.
- precision.csv: errors after 100 approximate day/year/day round trips.
- constructor-relative.csv, operation-relative.csv, date-relative.csv, memory-relative.csv: derived absolute/relative tables.
- test logs, machine/session information: validation and environment evidence.

Plots: [storage](memory.svg), [unit distributions](memory-distributions.svg), [constructor/subset time](timing.svg),
[equivalent mixed-scheme classification](date-classification.svg),
[date classification allocations](allocation.svg). SVGs are standalone artifacts.

The prototypes intentionally expose unsupported/unsafe generic fallbacks. Do not
use them in production analysis. In particular, generic numeric sorting/grouping
of A/C ignores unit semantics, and some bindings desynchronize/corrupt metadata.
B preserves field pairing but rejects chronological ordering without context;
installed dplyr grouping and joining can request that ordering. Separate value/unit
columns support reporting-key workflows. No artificial total order is asserted.
