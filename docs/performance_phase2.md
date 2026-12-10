---

editor_options: 
  markdown: 
    wrap: 80
---

# Phase 2 performance evaluation — 2026-12-10

This evaluation measures the Phase 1 implementation and isolated classification prototypes, including a base R alternative. The results justify a guarded R fast path for disjoint numeric-age matching. No exports, class representations, defaults, package dependencies, or production C++ code were changed. Native prototypes remain development experiments, not alternative public interfaces.

## Reproduce the evaluation

From the repository root, with development dependencies `devtools`, `bench`, `Rcpp`, and `RcppDate` installed:

``` sh
Rscript scripts/validation/benchmark-release.R /tmp/agecraft-phase2-results 1000,100000,1000000,2000000 5
Rscript scripts/validation/benchmark-classification-policy.R /tmp/agecraft-phase2-policy.csv
```

For a smaller validation run, use `1000 3` as the last two arguments. The output directory receives timing/allocation results, correctness checks, session information, configuration, source hashes, and compilation time. Benchmark scripts are excluded from package builds by the existing `.Rbuildignore`. No timing assertions are added to the package test suite.

The previous calendar-only script remains available, but relies on an older Git revision and does not cover the Phase 1 date-classification interface. The new harness loads the current checkout, records its Git revision and source hashes, and does not require a historical checkout or an installed old package.

## Measurement method

- Fixed seed 20261210; synthetic birth dates from 1920 onward, a shared reference date or corresponding later reference dates, and approximately 1% missing input.
- Observation counts: 1,000, 100,000, 1,000,000, and a 2,000,000 stress case.
- Year and month calculation, numeric-age classification, direct date classification, interval construction/concatenation, and age slicing/concatenation.
- Separate matching workloads use continuous random ages and partition, gapped, overlapping, and 1,050-category definitions. Do not compare their absolute matching times directly with the differently distributed date-based workloads.
- Scheme construction varies definition size (10, 1,000, and 10,000 categories), not observation count. Metadata is defined once per scheme.
- One warm-up call and five measured iterations per task. Report median elapsed time with GC filtering disabled and `bench`'s R-tracked allocated bytes per evaluation. Allocation is not peak resident memory or total native heap usage.
- Input generation, compilation, correctness checks, file writes, and explicit pre-measurement garbage collection are outside the timed expression. Input recycling and category restoration are included in complete-output prototypes.
- Measurements run sequentially after the package tests finish. They are an exploratory baseline on one host, not cross-platform guarantees, confidence intervals, or fixed performance thresholds.

Unmatched reporting is explicitly set to `"allow"` within the benchmark process so intentional gapped workloads measure computation rather than warning display. No caller's R session options are modified. The supplemental policy benchmark measures the optimized public workflow with `"allow"` versus the actual default `"warn"` on a fully covered million-row workload. It verifies identical results and includes the cost of checking for unmatched observations, without measuring warning printing.

## What the native prototypes do

`classification-prototype.cpp` is compiled only by the benchmark harness. For sorted disjoint intervals it uses binary search and an exact upper-bound check. For overlaps it scans the definitions and supports error/first/last single-assignment policies. The reference matching path is the current R/ivs implementation; ivs itself already uses compiled infrastructure, so this is not a comparison against a wholly interpreted interval engine.

The direct-date prototype composes the existing calendar C++ function with numeric matching. It retains an intermediate age vector. It does not fuse birth-date thresholds, copy the calendar rules into another algorithm, or prove that a new direct-date kernel is necessary.

Complete-output comparisons restore `age_group` objects through their validated R constructor, including level definitions and the legacy observation-unit attribute. Matching-only rows return indices and must be compared only with matching-only rows. Correctness checks require identical complete objects for the paired complete-output workloads.

The disjoint-only base R prototype uses `findInterval()` followed by an exact upper-bound check for gaps and exclusive ends. It uses the same R restoration helper as the native prototype. Its date path retains the current public `calculate_age()` function. It is included to determine whether adding package C++ is necessary; base R's interval search is itself compiled code.

The prototypes assume validated, sorted definitions and supported input. They do not implement the public validation, unit-conversion, warning, reversed date, POSIXct/time-zone, interval-valued observation, all-membership table, or unsupported-date fallback contracts. These remain R responsibilities and would have to be retained around any production numeric matching fast path. The native date experiment is restricted to supported integer civil dates.

## Correctness and interpretation

An independent, simple pairwise R matcher checks the native kernel outside timing. Checks cover exact/fractional boundaries, tiny offsets, adjacency, gaps, duplicates, nesting, missing input, empty definitions, infinity, error/first/last policies, and randomized definitions. Direct-date checks include leap birthdays, century leap-year distinctions, month-end rollback, missing dates, both leap-day policies, shared/paired references, years/months, and complete-object agreement. The existing R calendar reference is timed through 100,000 observations after parity checks; the larger runs time the public and candidate paths only. For the 1,050-category stress case the independent pairwise oracle is bounded to 10,000 observations; full-vector equality with the existing matcher is still required. Other matching shapes use the independent oracle across the vector.

The full package test suite is also run separately. The guarded production path is checked against ivs across 100 randomized disjoint definitions, exact and fractional bounds, tiny gaps, unsorted categories, missing ages, and infinite bounds. Additional regressions preserve missing/empty definition and overlapping or interval-observation behavior. No timing assertion is part of these tests.

## Production change selected

Keep validation, unit alignment, warnings/errors, category construction, and metadata in R. In the shared matching helper, use `findInterval()` only for numeric ages with nonmissing, non-overlapping interval definitions. Sort a local boundary view, check exclusive ends so gaps remain unmatched, and map matches back to original category indices. Definitions are not reordered or mutated. All other relationships continue through the existing ivs matching functions. The existing ivs-backed `age_interval` representation is unchanged.

The base R prototype captured most of the native prototype's improvement in complete category output. The selected change avoids new compiled maintenance while keeping an independent interval engine available for parity tests and general matching. Native prototypes allocated less R-tracked memory, so they remain useful evidence for a future optimization for memory use. They do not justify duplicating calendar algorithms or changing small scheme metadata work.

## Measured results

Linux Mint 22.1, R 4.6.2, AMD Ryzen 5 1600 (six cores/twelve logical CPUs), agecraft 0.1.0, ivs 0.2.0, bench 1.1.4. These operations use serial kernels. Five measured iterations per row; lower time and allocation are better. Main comparison rows explicitly use unmatched policy `"allow"` as described above.

| Complete public workload | Observations | Before ms | After ms | Before/after |
|---------------|--------------:|--------------:|--------------:|--------------:|
| Classify calculated yearly ages | 1,000 | 6.79 | 6.80 | 1.00x |
| Classify calculated yearly ages | 100,000 | 35.05 | 16.27 | 2.15x |
| Classify calculated yearly ages | 1,000,000 | 242.43 | 103.49 | 2.34x |
| Classify calculated yearly ages | 2,000,000 | 501.90 | 200.62 | 2.50x |
| Classify birth dates, shared yearly reference | 1,000 | 9.39 | 9.68 | 0.97x |
| Classify birth dates, shared yearly reference | 100,000 | 47.72 | 29.16 | 1.64x |
| Classify birth dates, shared yearly reference | 1,000,000 | 378.92 | 189.43 | 2.00x |
| Classify birth dates, shared yearly reference | 2,000,000 | 654.47 | 423.76 | 1.54x |

At small sizes, fixed validation/restoration costs dominate and timing gains are not material. The larger complete-output workloads improve without changing results or installing more production C++. Matching-only speedups are larger but should not be presented as whole-function speedups.

| One-million-observation yearly workload | Before allocated MiB | After allocated MiB |
|--------------------|-------------------------:|-------------------------:|
| Already calculated ages | 175.85 | 118.33 |
| Birth dates and shared reference | 259.79 | 202.26 |

The isolated native experiment remains faster and allocates less on some workloads, but its complete-output advantage over the simple R prototype is smaller than either prototype's advantage over the original general matching path. The production path retains validation and diagnostics omitted by the prototypes, so prototype times are not promises for a replacement public function.

| One-million-observation baseline experiment | Numeric category output ms | Date category output ms |
|--------------------|-------------------------:|-------------------------:|
| Original public functions | 242.43 | 378.92 |
| Isolated base R prototype | 82.98 | 176.56 |
| Isolated C++ prototype | 77.05 | 132.30 |

The original calendar C++ engine is already substantially faster than its R reference at the measured sizes. Retain it. Scheme construction remains small: 10 categories took 1.71 ms, 1,000 categories took 2.10 ms, and 10,000 categories took 6.66 ms. There is no evidence here for moving domain, completeness, or other metadata work into C++.

### Actual default unmatched checking

The separate fully covered million-observation workload also measures `"warn"`, the real classification default, without printing any warning. It runs in a fresh process with its own dataset and heap/GC history; compare these policy rows with each other, not directly with the main timing table.

| Optimized public workload | Policy | Median ms | Allocated MiB |
|---------------------------|--------|----------:|--------------:|
| numeric_factor            | allow  |    204.06 |        119.50 |
| date_factor               | allow  |    200.17 |        202.41 |
| numeric_factor            | warn   |    231.78 |        210.54 |
| date_factor               | warn   |    330.24 |        294.48 |

Checking for unmatched observations has a real allocation/time cost and has been preserved. Report the option setting alongside performance claims. All policy runs returned identical category objects.

## Validation and retained evidence

- Before and after runs each contain 199 timing/allocation rows and 489 passing correctness checks. Each timing row contains five measured iterations.
- Full package suite after the change: 4,444 passing assertions, no failures or warnings, one optional mudnester skip.
- Package check passed installed tests and examples. The previously recorded portability findings and purrr/compiler notes remain (2 errors, 1 warning, 2 notes); vignette rebuilding was disabled. No roxygen or vignette source changed in this performance task.
- No new compiled package code or dependency was added. The standalone native experiment was compiled and checked by the benchmark harness only.

Raw results and environment records are in [the benchmark evidence directory](benchmarks/phase2-2026-12-10/). `before` records the Phase 1 package at Git revision `6dd3cc4`. `after` records that base revision plus the included `production-change.patch`; its package source is the production change committed with this report. Harness and native-prototype source hashes are recorded in each configuration file. The `existing_ivs_R` implementation label in raw matching rows identifies the package matching helper under test; after optimization its eligible numeric branch uses base R rather than ivs. It is not a claim that all matching rows execute the same algorithm before and after.

Temporary validation logs: `/tmp/agecraft-phase2-optimized-tests.log` and `/tmp/agecraft-phase2-check.log`. Machine timings are evidence from this host, not a release-wide speed guarantee or a test threshold.

## Conclusion and follow-up

Keep the guarded disjoint numeric search, the existing native calendar kernel, and ivs for general interval relationships. Defer additional native classification, date-boundary shifting, and metadata optimization: the simpler change captures meaningful gains while preserving the architecture and compatibility contract. Native allocation reductions can be revisited for demonstrated memory-sensitive workloads; dense all-membership output also needs separate output-size analysis.

Phase 2 evaluation and the selected optimization are complete. Phase 3 should now audit class architecture and the public API. Existing CRAN-readiness blockers remain separate later-phase work.
