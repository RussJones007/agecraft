# Agecraft performance baseline

## Executive summary

This baseline measures the unchanged computational code at
`95c3066dd36f25a1c1107cf98ba25213f45d414e`, on the `benchmarking` branch.
The working tree was clean and local `main` matched freshly fetched `origin/main`
before branching. Production algorithms, public APIs and dependencies are unchanged.
Development-only scripts and reports are excluded from source packages.

The main opportunities are reducing classification allocations and repeated
construction/validation, then evaluating fusion against the existing compiled
calendar and disjoint-search paths. A custom C++ interval search alone is not
justified by this baseline. No optimization speedup has been demonstrated yet.

## Methodology and reproducibility

Run commands in `../README.md`. Inputs are generated with seed 20261212 outside
timed calls. The runner cleans compiled artifacts and compiles with normal flags
(`debug = FALSE`) before loading. Five measured iterations follow three warmups;
GC iterations remain included. Tables report medians and R-visible allocation.
Quartiles, extrema, throughput, iterations and GC counts/rates are in the CSV.
Allocation measures cumulative bytes per evaluation, not retained or peak memory.
Native allocation and peak RSS have not been measured.

The original local objects contained a trailing `-O0` flag. Initial exploratory
runs were interrupted and discarded after inspecting DWARF compiler metadata.
The saved baseline uses a fresh `-O2` build; do not compare release performance
against stale debug objects. This finding is part of the methodology, not a
production optimization. Compilation is excluded from timings.

Observation counts are 100, 1,000, 10,000, 100,000 and 1,000,000. Category counts
are 5, 10, 20, 50, 100 and 1,000. The two axes vary independently rather than
claiming complete Cartesian coverage. Ten million observations are opt-in and
were not run for this screening baseline. Dense overlap/nesting cases are
capped at n*k <= 1e6; all-membership output is similarly capped. Pairwise APIs
use k categories on each side, not n observations. See CSV rows for exact coverage.

Scenarios include equal/unequal widths, gaps, intentional overlap/nesting, sorted
and unsorted values, missingness, exact boundaries and infinite upper ends.
Supplementary illustrative reporting bands use 0, 1, 5, 18, 65 and Inf; these are
not an assertion of an official epidemiological standard. Age calculations cover
all seven supported units, scalar and varying vector references, leap births and
both policies. Conversion includes day/hour and explicit approximate year/month.
Date/POSIXct time-zone and extreme-date performance are not characterized here.

The environment RDS/text records CPU, memory, OS, R/compiler and package versions,
source commit and dirty status. The dirty files are benchmarking artifacts and
`.Rbuildignore`; source algorithms remain at the starting commit. Hardware and
configuration accompany measurements rather than being inferred from older docs.
Five iterations support screening, not precise confidence intervals; rerun
important decisions with more iterations on the same hardware.

## Existing computational architecture

Here n means observations, k means definitions and m means returned memberships.
Complexities below are source-based expectations, not fitted empirical proofs.

| Path | Implementation | Expected work and allocation |
| --- | --- | --- |
| Calendar ages | R normalization/recycling and policies; Rcpp/RcppDate calendar loop, R fallback | O(n); recycled dates, ages and validation masks; fallback can allocate several date/period vectors |
| Elapsed ages | R `difftime()` and vector division | O(n); seconds and converted values |
| Unit conversion | R policy and units/udunits-backed conversion | O(n); intermediate units/numeric vectors; group-to-age conversion can instead scale with k |
| Disjoint point classification | R preparation, base compiled `findInterval()`, exclusive-end checks | O(k log k + n log k) worst-case search bound; location data frame and index/mask vectors |
| Overlap point matching | `ivs::iv_locate_between()` | Output-sensitive m up to n*k; compiled dependency manages matching |
| Interval containment | `ivs::iv_locate_overlaps(type = "within")` | Output-sensitive matching; copied bare interval definitions and location tables |
| Match resolution | R ordering/deduplication and index assignment | O(m), or O(m log m) when resolving overlap; membership table and index vectors |
| Categorical construction | R factor, labels, definitions and `age_group()` validation | O(n+k), including conversion from factor to character and matching labels back to codes |
| Boolean overlap | R sorting and cumulative maximum | O(k log k), O(k) temporaries; no pair enumeration |
| Scheme validation/completeness | R structural/label checks and sorted overlap predicate; ivs set difference | Sorting/set work scales with k; repeated accessors repeat validation, no cache |
| Coverage intersection/union/difference | ivs set operations through S3 methods | Depends on endpoint sorting and returned coverage; no n-observation cross product |
| Pairwise comparisons/crosswalks | R replication of both definition indices and endpoint vectors | O(k*l) time/space for k by l input categories, including before crosswalk filtering |
| Direct date classification | R composition of calculation and classification | Full intermediate age vector; repeated validation and construction; no fused kernel |

Do not replace output-sized pairwise tables or all memberships with a predicate:
they serve different contracts. The scheme contains interval definitions and
provenance; group assignments contain category definitions, not scheme provenance.

## Validation and limits

The initial full test suite passed 5,327 assertions, with zero failures/warnings
and one skip for unavailable optional `mudnester`; see `baseline_tests.txt`.
Fixture validation passed 6,000 independent exact membership comparisons plus six
complete-object date/staged equivalence checks. No new production functionality
was added. These checks do not test a fused engine that has not been implemented.
A source build with `--no-build-vignettes --no-manual` succeeded and archive
inspection verified exclusion of `benchmarks/`. The final runner completed a
126-measurement smoke run with three iterations per row and exit status zero.
No cross-platform CI or full R CMD check was run for these gated research
milestones. Final implementation/release checks remain after approval.

## Ranked opportunities

1. Investigate observation-unit conversion allocations and per-observation overhead.
   Compare conversion of n ages with conversion of k boundaries before considering
   replacement of dependency code. Conversion direction can change exact floating
   boundary membership, so it must never be silently switched for speed.
2. Reduce public classification allocations: factor-to-character-to-code
   reconstruction, repeated label generation and duplicate validation deserve
   isolated prototypes and complete-object/diagnostic equivalence checks.
3. Evaluate a fused calendar-to-disjoint-index path, sharing existing calendar
   arithmetic. Savings must be demonstrated against the release build and must
   include diagnostics and final object construction.
4. Profile overlap first/last resolution only for real workloads: enumerating all
   matches before selecting one can be costly. All-membership output itself has
   an unavoidable output-size cost; ivs remains the reference.
5. Retain dependency set operations and the existing sorted boolean overlap
   predicate unless larger practical workloads demonstrate a bottleneck.
6. Treat k-by-k crosswalk growth as an explicit output contract; a faster language
   cannot remove the cost of producing a million-row result.

Approval of the fused proposal is a separate decision. The measurements support
investigation and prioritization, not a promise that fusion meets acceptance
criteria. Source and measurements should be rechecked after any implementation.

## Measured results

The tables below are generated from the saved CSV. The scaling figure separates operations by legend; ordinary classification uses
20 categories and the mixed-unit comparison uses three. Conversion/age kernels
have no category-count dependence. These operations have different output
contracts and are not interchangeable competitors.

898 main-grid measurements and seven illustrative reporting-band measurements
were saved. All main-grid rows contain five measured iterations.

### Observation scaling (20 categories, equal-width scheme)

| Observations | Operation | Median ms | IQR ms | R-visible MiB |
| ---: | --- | ---: | ---: | ---: |
| 100 | calculate_year | 0.420 | 0.016 | 0.011 |
| 100 | calendar_kernel | 0.009 | 0.002 | 0.001 |
| 100 | public_scheme | 8.519 | 0.551 | 0.046 |
| 100 | from_dates | 9.844 | 1.321 | 0.066 |
| 100 | locations | 0.354 | 0.011 | 0.007 |
| 1,000 | calculate_year | 0.496 | 0.018 | 0.087 |
| 1,000 | calendar_kernel | 0.051 | 0.002 | 0.008 |
| 1,000 | public_scheme | 6.911 | 0.160 | 0.153 |
| 1,000 | from_dates | 9.822 | 0.273 | 0.248 |
| 1,000 | locations | 0.368 | 0.017 | 0.052 |
| 10,000 | calculate_year | 1.065 | 0.016 | 0.842 |
| 10,000 | calendar_kernel | 0.527 | 0.011 | 0.076 |
| 10,000 | public_scheme | 7.743 | 0.273 | 1.217 |
| 10,000 | from_dates | 11.314 | 0.314 | 2.068 |
| 10,000 | locations | 0.715 | 0.011 | 0.499 |
| 100,000 | calculate_year | 10.535 | 2.415 | 8.395 |
| 100,000 | calendar_kernel | 5.003 | 0.131 | 0.763 |
| 100,000 | public_scheme | 17.385 | 0.386 | 11.864 |
| 100,000 | from_dates | 36.980 | 2.411 | 20.268 |
| 100,000 | locations | 4.762 | 0.052 | 4.965 |
| 1,000,000 | calculate_year | 83.901 | 54.618 | 83.926 |
| 1,000,000 | calendar_kernel | 49.880 | 1.026 | 7.629 |
| 1,000,000 | public_scheme | 112.679 | 5.305 | 118.329 |
| 1,000,000 | from_dates | 207.237 | 12.631 | 202.264 |
| 1,000,000 | locations | 44.417 | 3.854 | 49.633 |

### Unit-conversion scaling

Mixed-unit classification uses three hour-based categories. Direct age conversion
has no category-count dependence. Conversion direction is an explicit caller policy;
this comparison is not permission to change that policy silently.

| Observations | Operation | Median ms | R-visible MiB |
| ---: | --- | ---: | ---: |
| 100 | days_to_hours | 1.609 | 0.009 |
| 100 | classify_age_to_group | 7.066 | 0.023 |
| 100 | classify_group_to_age | 6.078 | 0.015 |
| 1,000 | days_to_hours | 8.214 | 0.081 |
| 1,000 | classify_age_to_group | 13.068 | 0.201 |
| 1,000 | classify_group_to_age | 6.553 | 0.122 |
| 10,000 | days_to_hours | 99.743 | 0.850 |
| 10,000 | classify_age_to_group | 125.928 | 2.036 |
| 10,000 | classify_group_to_age | 7.670 | 1.186 |
| 100,000 | days_to_hours | 1158.714 | 8.249 |
| 100,000 | classify_age_to_group | 1194.361 | 20.080 |
| 100,000 | classify_group_to_age | 17.379 | 11.833 |
| 1,000,000 | days_to_hours | 12799.346 | 80.480 |
| 1,000,000 | classify_age_to_group | 12815.732 | 198.777 |
| 1,000,000 | classify_group_to_age | 99.600 | 118.298 |

### Definition-count scaling (10,000 observations, equal widths)

| Categories | Operation | Median ms | R-visible MiB |
| ---: | --- | ---: | ---: |
| 20 | public_scheme | 7.743 | 1.217 |
| 20 | has_overlaps | 0.231 | 0.003 |
| 20 | intersection | 8.607 | 0.005 |
| 20 | membership | 1.780 | 0.057 |
| 20 | scheme | 1.657 | 0.007 |
| 5 | public_scheme | 7.209 | 1.189 |
| 5 | has_overlaps | 0.245 | 0.000 |
| 5 | intersection | 8.581 | 0.001 |
| 5 | membership | 1.688 | 0.002 |
| 5 | scheme | 1.552 | 0.003 |
| 10 | public_scheme | 7.379 | 1.189 |
| 10 | has_overlaps | 0.275 | 0.000 |
| 10 | intersection | 8.499 | 0.001 |
| 10 | membership | 1.636 | 0.015 |
| 10 | scheme | 1.557 | 0.003 |
| 50 | public_scheme | 8.276 | 1.354 |
| 50 | has_overlaps | 0.238 | 0.016 |
| 50 | intersection | 8.498 | 0.026 |
| 50 | membership | 2.029 | 0.362 |
| 50 | scheme | 1.565 | 0.025 |
| 100 | public_scheme | 8.814 | 1.484 |
| 100 | has_overlaps | 0.231 | 0.029 |
| 100 | intersection | 8.481 | 0.046 |
| 100 | membership | 2.422 | 1.358 |
| 100 | scheme | 2.016 | 0.043 |
| 1000 | public_scheme | 27.492 | 4.058 |
| 1000 | has_overlaps | 0.317 | 0.262 |
| 1000 | intersection | 9.126 | 0.410 |
| 1000 | membership | 103.689 | 130.368 |
| 1000 | scheme | 2.104 | 0.366 |

![Execution time and R-visible allocation versus observations](scaling.png)

At one million observations, the full date workflow took 207 ms and allocated
202 MiB, while the calendar kernel took 49.9 ms and allocated 7.63 MiB. Public
classification of already calculated ages took 113 ms and allocated 118 MiB.
These independent medians must not be subtracted as exact exclusive costs.
The checked base search took about 40 ms versus 44 ms for the internal location
path and 465 ms for ivs point matching in this disjoint case; ivs serves broader
contracts, including overlap. The existing disjoint fast path is valuable.

Day-to-hour conversion of a million ages took 12.8 seconds and allocated
80.5 MiB. Mixed-unit classification converting observations took 12.8 seconds
versus 99.6 ms when converting three boundaries. This is an observed
workflow difference, not a semantics-preserving optimization claim.

The optimized local unstripped shared library was 1,166,152 bytes; see
`../results/baseline/native_library.txt`. This is not an installed stripped-library
size and no production size change occurred.

Run bookkeeping: all main measurements and the finished environment were
saved before a trailing parser error caused by editing the streamed runner during
execution. The final script parses, and a separate smoke run checks normal
completion. The measured calls were unaffected. Category-count metadata for
mixed-unit cases was corrected to three without changing timings. See
`../results/baseline/run_notes.txt`.

### Profiling interpretation

A separate optimized-build profile sampled 30 date-classification calls at
100,000 observations (0.93 seconds of samples). About 67% of sampled time was
under `categorize_age()`, 33% under `calculate_age()` and 25% under the calendar
kernel. These rounded, nested proportions are not additive components. Sampling
supports the construction/classification priority but cannot replace benchmark
medians or resolve individual native statements.

Five 100,000-row day-to-hour conversions yielded 5.91 seconds of profile samples.
About 99.5% was under the units conversion path (`ud_convert`, `.as.units`,
`mapply`), with about 41% self time in `mapply` and 50% in native `.Call`.
This localizes the observed overhead to the dependency conversion path rather
than Agecraft's constructor. A later optimization should first evaluate supported
vector conversion facilities or validated scalar conversion factors, preserving
exact existing numerical policy and floating-point operation order. A custom
C++ unit system is not justified by this profile.

Raw stacks, allocation traces and summaries are in `../profiling/`. Rprofmem
records R-visible allocation events; it does not reveal native peak memory.
