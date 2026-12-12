# Measure Agecraft performance

Run these development scripts from the repository root with `bench`, `pkgload` and `pkgbuild`
installed. They load the local package before timing and do not install dependencies.
The runner cleans local compiled artifacts and rebuilds with `debug = FALSE`
before loading; compilation is excluded from timing. This prevents stale `-O0`
development objects from distorting results. Actual build output is saved.
The entire directory is excluded from source packages by `.Rbuildignore`.

```sh
Rscript benchmarks/validate_benchmarks.R
Rscript benchmarks/run_benchmarks.R
Rscript benchmarks/benchmark_reporting_scheme.R
Rscript benchmarks/render_results.R
Rscript benchmarks/profile_workflows.R
```

The default run uses 100–1,000,000 observations and 5–1,000 categories, with five
measured iterations after three warmups. Two scaling axes vary observations at
20 categories and categories at 10,000 observations. This avoids an unnecessary
full Cartesian grid. Equal and unequal widths, gaps, overlaps, nesting, sorted
observations, exact boundaries, missing observations and an open upper bound are
included. A supplementary run uses illustrative infant/preschool/school/adult/older-adult bands, without claiming an official source. The age suite measures all seven units, scalar/vector reference dates
and both leap-day policies. Conversion timings include elapsed and explicit
approximate calendar conversions. Fixtures are synthetic; they do not assert
clinical applicability.

Override configuration through comma-separated environment variables:

```sh
AGECRAFT_BENCH_N=100,1000 AGECRAFT_BENCH_K=5,20 \
  AGECRAFT_BENCH_ITERATIONS=10 AGECRAFT_BENCH_SCENARIOS=equal,gaps \
  AGECRAFT_BENCH_OUT=benchmarks/results/local Rscript benchmarks/run_benchmarks.R
```

Ten million observations are opt-in (`AGECRAFT_BENCH_N=10000000`); allow several
GiB of working memory. Dense overlap/nesting cases with `n*k > 1e6` are skipped,
and all-membership output is also capped at that product. Pairwise comparison
APIs are measured on definition vectors and emit up to `k^2` rows. They do not
scale with the displayed observation count. Validation/metadata rows depend on
category count; construction rows depend on observations. Some rows deliberately
repeat across scenarios to expose the impact of definitions.

`results/<run>/measurements.csv` stores median, quartiles, extrema, throughput,
R-visible allocated bytes, GC counts/rate and measured iterations. Environment
RDS/text files record source commit, dirty status, seed, configuration, hardware,
R, compiler and dependency versions. Preserve these files together. Allocation
counts are cumulative per evaluation, not peak resident memory; native C++ heap
allocation and process peak memory are not measured. GC is included in timing.
Small timings and five-iteration estimates should be repeated before decisions.
The runner checkpoints completed fixtures; an incomplete run has no `finished`
field in its environment RDS. The final text summary is refreshed on completion.

`validate_benchmarks.R` checks locations against an independent exact half-open
predicate and date classification against the staged public workflow. Benchmarks
use `check = FALSE` because different operations return different representations.
These fixture checks do not establish correctness of any future optimization.

`profile_workflows.R` records sampled R stacks and a separate allocation trace.
Its 10 ms samples attribute native work to `.Call`, not individual C++ statements.
Run profiling separately from benchmarking. Keep CPU load low and compare the same
machine, compiler, inputs and package versions. No timing thresholds belong in CI.

The approval-gated production proposal and measured baseline are in `reports/`.
The baseline test summary is saved alongside the measurements. No production
optimization has been implemented in these milestones.

## Compare the fused calendar engine

```sh
AGECRAFT_FUSED_LARGE=true Rscript benchmarks/benchmark_fused.R
Rscript benchmarks/benchmark_search.R
Rscript benchmarks/render_fused_results.R
```

The paired run loads the pre-optimization date wrapper from Git commit `bc98382`
into an isolated environment using the current equivalent standalone calendar
kernel. This isolates fusion and result construction without loading two versions
of one package namespace. Complete objects must agree before timing. Ten measured
iterations follow three warmups; ten million observations are opt-in and use three
iterations to bound runtime. Interval output, vector reference dates and diagnostic
fallback have separate rows. Warnings are suppressed identically in both timed
functions; generation and correctness comparisons remain outside measurements.

The search-only experiment compares native binary/linear search with checked base
`findInterval()` on already calculated ages; its temporary C++ source is confined
to this excluded directory. It does not replace the ordinary public classifier.
Source hashes, compilation output, hardware and session details accompany the
paired results. Run benchmarks without concurrent tests, checks or profiling.

## Compare unit-conversion workflows

Run `Rscript benchmarks/benchmark_unit_conversion.R` with development package
`testthat` available. It compares the worker at `21ab4e4` with the current worker
inside unchanged public functions. Reference namespace bindings are installed
outside timed expressions and restored after each measurement. The million-row
reference uses three iterations because it is slow; smaller sizes use ten.
The earlier R-only prototype is retained for the feasibility record.

## Final sweep and regression controls

```sh
AGECRAFT_BENCH_OUT=benchmarks/results/final Rscript benchmarks/run_benchmarks.R
Rscript benchmarks/verify_regressions.R
Rscript benchmarks/render_performance_summary.R
```

The regression controls retest large cross-run flags with balanced blocks and
check original/current public bodies without source-reference attributes. The
separate `verify_installed_regressions.R` accepts an installed-library directory
and `before`/`after`; run each in a fresh process against original/current source
installations, then repeat in reverse order with a third argument `reverse`.
Use commit `95c3066` for the original source and a normal optimized source-package
installation for each variant. Both installations must use the same dependencies.
The before run writes reference objects to a shared temporary directory; override
that path with `AGECRAFT_REFERENCE_RESULTS` when needed.

`benchmark_ordered_dates.R` takes the same library and before/after arguments and
explicitly sorts birth dates. This differs from the ordinary fixture's sorted
numeric-age scenario. All generated reports/figures and saved timing uncertainty
are summarized in `reports/performance_summary.md`. Analysis/CI controls do not
add timing assertions to the package tests.
