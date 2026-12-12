# Agecraft performance evaluation

## Outcome

The `benchmarking` branch establishes permanent benchmarks and implements two
measured optimizations without changing public APIs, class architecture,
interval semantics or dependencies. The starting point was clean, up-to-date
`main` at `95c3066`. The fused-engine design was approved before production work.
The maintainer approved integration into `main` on 2026-12-12, for development
version 0.1.0.9004. Measurements retain their original 0.1.0.9003 metadata; the
integration version increment does not change production algorithms.

The paired acceptance measurements show:

| Public workflow | Observations | Before | After | Speedup | R-visible allocation reduction |
| --- | ---: | ---: | ---: | ---: | ---: |
| Calendar date classification | 100,000 | 30.32 ms | 14.41 ms | 2.10x | 81.1% |
| Calendar date classification | 1,000,000 | 230.32 ms | 106.73 ms | 2.16x | 81.1% |
| Calendar date classification | 10,000,000 | 3.13 s | 1.21 s | 2.58x | 81.1% |
| Ordered date classification, installed snapshots | 1,000,000 | 209.31 ms | 85.56 ms | 2.45x | 81.1% |
| Day-to-hour `as_age()` conversion | 100,000 | 1.165 s | 3.17 ms | 367x | 30.6% |
| Mixed-unit classification | 1,000,000 | 11.71 s | 155.58 ms | 75x | 11.7% |

Times vary with GC state and input context; these are measurements on this host,
not universal guarantees. The ten-million-row date case and million-row unit
reference use three measured iterations; other acceptance pairs use ten.

![Calendar workflow timing and allocation](fused_scaling.png)

![Mixed-unit classification timing and allocation](unit_conversion_scaling.png)

## Implemented changes

**Calendar calculation and classification:** one native loop shares the existing
anniversary arithmetic, searches disjoint boundaries and returns compact indices.
R retains validation, policies and class/metadata construction. Unsupported cases
keep the staged reference workflow. Under warn/error unmatched policies, potentially
incomplete coverage uses that reference path before observation-sized buffers are
allocated. Gap matching remains fused when the existing allow policy is selected.
The default complete-scheme path avoids the age vector, membership data frame and
factor-to-character-to-code reconstruction.

**Age-unit conversion:** the existing R worker obtains a zero-offset scale from
`units`, then applies it to a supported time-unit vector. It keeps the dependency's
multiplication order and performs no hard-coded calendar conversion or caching.
Scalar, empty, nonstandard and nonzero-offset cases retain the dependency path.
Month/year approximation opt-in and direction-dependent boundary semantics remain
unchanged. No new C++ or dependency was needed for this larger bottleneck.

Details and raw acceptance results are in [fused-engine results](fused_engine_results.md)
and [unit-conversion results](unit_conversion_results.md). The original
[baseline report](performance_baseline.md) remains preserved.

## Reproducibility and complete-suite results

Inputs use seed 20261212 and are generated outside timings. Each measured call
follows three warmups. The primary tool is `bench`, with GC retained in timings.
The runner cleans stale native objects and builds with `debug = FALSE`; an initial
`-O0` development build was identified and excluded from the baseline. Compilation
is outside timed expressions. R-visible allocation is cumulative allocation per
call, not peak resident memory or complete native allocation.

Runs use R 4.6.2 on x86_64 Linux Mint 22.1 with GCC 13.3.0. Hardware, memory,
compiler output, dependency/session versions and Git state accompany each run.
Paired acceptance metadata also records production-source hashes. Raw results
retain quartiles, extrema, throughput and GC counts/rates.

The final sweep contains **908 measurements**: every one of the **898 baseline
cases** plus ten arithmetic screening rows. Observation counts span 100 to one
million, and definitions span 5 to 1,000 intervals on independent scaling axes.
The opt-in date workflow additionally reached ten million observations. Dense
membership output is capped where n*k would exceed one million; pairwise outputs
are measured separately as category-count work. These limits are explicit in the
runner and reports rather than presented as complete Cartesian coverage.

Representative million-observation rows from the original and final complete
sweeps follow. These independently run medians differ from paired acceptance
medians because of allocation/GC context; the paired results govern acceptance.

| Operation | Original ms | Final ms | Original MiB | Final MiB |
| --- | ---: | ---: | ---: | ---: |
| calculate_year | 83.901 | 105.269 | 83.926 | 83.926 |
| calendar_kernel | 49.880 | 50.455 | 7.629 | 7.629 |
| from_dates | 207.237 | 101.323 | 202.264 | 38.166 |
| public_scheme | 112.679 | 121.022 | 118.329 | 118.329 |
| days_to_hours | 12799.346 | 18.688 | 80.480 | 57.221 |
| years_to_months_approx | 12453.235 | 16.665 | 80.480 | 57.221 |
| classify_age_to_group | 12815.732 | 95.233 | 198.777 | 175.518 |
| classify_group_to_age | 99.600 | 76.808 | 118.298 | 118.298 |

All matched rows and relative metrics are in `../results/final/comparison.csv`.
The extra arithmetic rows provide future baseline material and have no original
before/after comparison. General sorted-age cases are included in the sweep.
The inherited `sorted` fixture sorts numeric ages, not birth dates; the separate
`benchmark_ordered_dates.R` explicitly sorts births and verifies actual ordered
calendar input against original/current installed packages.

## Regression investigation and limits

A screening rule flagged seven cross-run cases with >25% and >5 ms slower medians,
including unchanged elapsed-age and pairwise operations. The disjoint native
calendar kernel itself remained within about 1% of its original median.
Same-process checks used three balanced ten-iteration blocks and identical call
wrappers; serialized-object checks and actual installed packages provided a
second control. Original/current public bodies are textually identical for the
unchanged operations; allocation counts also match.

The installed-snapshot investigation used isolated libraries, fresh R processes,
the original `95c3066` package and the final built package, all compiled normally.
Both variants run in both orders (ABBA), with three ten-iteration blocks per
scenario/process. Results below are medians of six block medians per variant.
All returned objects matched their saved original results exactly.

| Unchanged pathway | Original ms | Final ms | Final/original |
| --- | ---: | ---: | ---: |
| calculate_second/equal | 69.22 | 86.11 | 1.244 |
| calculate_year/equal | 83.47 | 76.66 | 0.918 |
| all_memberships/nested | 249.32 | 249.80 | 1.002 |
| membership/equal | 113.69 | 139.11 | 1.224 |

The original large nested-membership flag was not reproduced, and ordinary
small-input classification checks were effectively unchanged. The unchanged
elapsed-second and pairwise-membership paths still show roughly 20–24% timing
drift despite identical bodies/allocation; GC-inclusive samples vary substantially
between blocks. This remains a measurement limitation, not evidence supporting
an unrelated algorithm rewrite. Do not claim uniform improvement for every
operation. Repeat these memory-heavy cases on a quiet dedicated benchmark host
before publishing precise non-target timing comparisons.

The intended fast paths meet their acceptance criteria with large, reproducible
margins. No correctness/API regression was found. Remaining timing uncertainty is
explicit here rather than hidden by dropping GC iterations or selecting favorable
runs. Raw paired and installed controls are retained under `../results/final/`.

## Correctness and portability validation

- Full development suite: **5,803 assertions passed**, no failures or warnings;
  one optional mudnester skip on this host.
- Full installed suite, examples and all nine vignette rebuilds passed during
  `devtools::check(document = FALSE)`.
- Local package check: **0 errors, 0 warnings, 2 pre-existing notes**, concerning
  purrr native-symbol inspection and the host compiler's non-portable flag.
- Calendar tests compare complete outputs and diagnostics with the staged path,
  and scalar arithmetic with the independent R anniversary calculation. Cases
  include random dates, both leap policies, boundaries, missing/empty inputs,
  all seven units, Date/POSIXct, time zones/DST, recycling, native fallback,
  overlaps, names, classes and unit metadata.
- Unit tests compare all 49 supported unit pairs on 2,009 edge/random values,
  including raw double bytes, and preserve public classification/arithmetic,
  error and approximation behavior.
- Source archives exclude `benchmarks/`; analysis dependencies stay development-only.
- Regenerated date help was rendered and inspected; examples passed in checks.

All five jobs passed in the
[cross-platform CI run](https://github.com/RussJones007/agecraft/actions/runs/48994527959):
Linux release, oldrel-1 and devel, macOS release and Windows release. That run
checks `37c36f0`, whose production code is the completed `3e07bfe` implementation;
subsequent final-report edits do not change production code. The complete run/job
record is saved in `../results/final/ci.json`.

Windows originally failed before package installation because six existing
reference PDFs contain colons. CI now sparsely excludes the already-build-ignored
`vignettes/References/` directory and permits its excluded index entries only during
checkout. The override is process-scoped through documented
[Git runtime configuration](https://git-scm.com/docs/git-config#ENVIRONMENT);
reference files and normal Git settings are unchanged. A full Windows checkout
of those development PDFs remains a separate filename-cleanup issue. No reference
documentation restructuring was undertaken in this branch.

## Package size and maintenance

The optimized unstripped native library grew from **1,166,152** to **1,242,536**
bytes: **+76,384 bytes (+6.6%)**. Unit conversion adds no compiled-code increase.
These sizes include debug symbols and are not installed stripped-library sizes.
Source-tarball sizes are not compared because the original baseline used a build
without vignette generation while final checks rebuilt vignettes.

The branch retains Rcpp/RcppDate, ivs, vctrs and units. It adds no public functions,
formal classes, runtime dependencies, compiler-specific flags or persistent caches.
The staged date workflow remains the fallback/reference, and the unit worker's
original path remains available for unsupported cases. Standard binary search
and existing calendar headers provide the native implementation.

## Rejected and remaining opportunities

- Linear search lost to binary search at every tested interval count. Arithmetic
  indexing was deferred because fractional boundaries add rounding concerns and
  no measured need justified specialization.
- Existing base disjoint searching remains competitive; general classification
  still uses it. ivs retains overlapping matching, containment and set operations.
- Pairwise comparisons and all-membership tables remain output-sensitive. Their
  required rows cannot be removed by changing the implementation language.
- Scheme validation/boolean overlap checks already scale through sorting and
  compiled dependency operations; measured definition costs did not justify C++.
- General categorical construction still allocates intermediate factors/labels.
  After conversion optimization, this is a remaining allocation opportunity;
  ordinary million-row classification is already subsecond, so another broad
  label/metadata rewrite was not selected for this branch.
- Direct classification of external units objects retains its established
  conversion path. No dependency-private native entry point was adopted.
- Native scalar reference-date recycling and broader elapsed-unit fusion remain
  possible future refinements, pending practical need and separate measurements.

## Material for a future performance vignette

When dates are available and only categories are needed, use the existing
`categorize_age_from_dates()` workflow with an explicit reference date and units
matching the definition. Preserve `calculate_age()` when the numeric ages are
needed for additional analysis. Present calendar and elapsed-time semantics before
comparing performance; a faster numerical month/year conversion does not recover
exact elapsed time from calendar coordinates.

Show timing and R-visible allocation together, explain complete/gapped/overlapping
definitions, and label synthetic reporting bands as illustrative. Retain exact
boundaries and approximation consent in examples. Report hardware, versions,
iterations, GC treatment and output size; avoid universal speed claims from one
machine. Link this report's paired figures and raw results as evidence rather than
turning timing thresholds into brittle unit tests.

## Integration into main: 0.1.0.9004

The maintainer approved merging `benchmarking` on 2026-12-12. Main was
fast-forwarded to the completed branch, then DESCRIPTION was advanced from
0.1.0.9003 to 0.1.0.9004 and NEWS gained a consolidated summary with measured
results. Historical benchmark versions, commits and source hashes are preserved.

The incremented version passed a fresh `devtools::check(document = FALSE)`:
0 errors, 0 warnings and the same two pre-existing notes. Installed tests passed
5,803 assertions, with no failures/warnings and one optional mudnester skip;
examples and all nine vignette rebuilds passed. The source archive's version and
benchmark exclusion were verified. Production R/C++ code and tests are identical
to branch head `43f49fd`; no benchmarks were rerun or relabeled for this metadata
change. The validation record is `../results/integration_0.1.0.9004.txt`.
