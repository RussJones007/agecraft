# Fused calendar classification results

## Outcome

Retain the approved fused engine. At 100,000 observations, year-based date
classification improved from 30.32 ms to 14.41 ms (2.10x). At 1,000,000 it improved
from 230.32 ms to 106.73 ms (2.16x). R-visible allocation fell by 81.1% at both
sizes. These exceed the proposed 25% end-to-end or 30% allocation screening
thresholds. At 100 observations it improved from 9.18 ms to 3.91 ms.

The opt-in 10-million-row case improved from 3.13 seconds to 1.21 seconds (2.58x),
with R-visible allocation falling from about 2,022 MiB to 381 MiB. This largest
case uses three measured iterations and is screening evidence rather than a
precise variability estimate. Other cases use ten iterations.

## Implementation and semantics

The existing C++ calendar loop and the fused loop share one scalar anniversary
helper in `src/calendar-age.cpp`. Fractional arithmetic, original-date anchors,
month-end rollback, leap-day policy and native date limits remain identical.
The new loop uses `std::upper_bound()` plus exact exclusive-end checks and returns
integer category indices. It checks interrupts every 65,536 observations.

R validates dates/definitions, sorts intervals, normalizes civil dates in the
start time zone and constructs results with the existing group constructor.
No age vector, location data frame or factor-to-character-to-code round trip is
needed on the fast path. Result classes, labels, observation units and retained
interval definitions match the staged workflow exactly.

Elapsed units, overlap/nesting, missing or empty definitions, dimensional dates,
incompatible date types/sizes, reversed pairs and unsupported native dates keep
the staged public path. This remains both a production fallback and a testing
oracle. Under warn/error unmatched policies, incomplete coverage of nonnegative
ages is conservatively routed to the staged path before date masks are allocated.
With unmatched policy `allow`, disjoint gaps and finite terminal bounds use the
fused search with end checks. Invalid policy values retain their existing errors.
No approximate conversion is added, and no public signature, class identifier,
runtime dependency or compiled dependency changes.

A preliminary diagnostic case showed about 8% extra runtime from attempting
fusion before falling back. The conservative eligibility guard removes that
regression: the final gapped-warning case measured 74.10 ms staged and 73.14 ms
through the new wrapper, with effectively identical allocation. The overlapping
case measured 14.25/14.56 ms (about 2% slower, or 0.31 ms). Dense nesting measured
40.37/40.42 ms, effectively unchanged. Both use the existing ivs implementation.
No ordinary-classification algorithm was replaced.

## Methodology

Run `benchmark_fused.R`, `benchmark_search.R` and `render_fused_results.R` as
shown in `../README.md`. The comparison uses seed 20261212, inputs outside timing,
three warmups, GC-inclusive `bench` timings and a fresh optimized (`-O2`) build.
The pre-optimization public date wrapper is loaded from commit `bc98382` into an
isolated environment using the current equivalent standalone calendar kernel.
This paired comparison isolates fusion and construction; it does not load two
package namespaces or claim to benchmark two distinct installed binaries.
The original full baseline remains separately preserved.

Every pair checks complete-object identity before timing. Each function receives
the same prepared fixture. Timing order alternates across sizes; warnings are
suppressed identically for the diagnostic row. Full timing variability, GC and
throughput values are preserved in `../results/fused/measurements.csv` and paired
comparisons in `comparison.csv`. Metadata records source hashes, Git state,
hardware, session/dependency versions, compiler output and library size.
Allocation is cumulative R-visible bytes, not peak RSS or native heap usage.

## Paired results

Year/month scenarios use factor output unless explicitly marked `interval`.
The `vector` case uses varying reference dates. The `warn` case preserves the
warning path; suppression is only for collecting timings without repeated output.

| n | k | Scenario | Staged ms | Fused ms | Speedup | Staged MiB | Fused MiB | Allocation reduction |
| ---: | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 100 | 20 | equal/month | 9.941 | 4.753 | 2.09x | 0.066 | 0.023 | 64.7% |
| 100 | 20 | equal/year | 9.179 | 3.911 | 2.35x | 0.066 | 0.023 | 64.7% |
| 100 | 20 | equal/year/interval | 5.318 | 3.090 | 1.72x | 0.056 | 0.038 | 33.1% |
| 1,000 | 20 | equal/month | 9.474 | 4.335 | 2.19x | 0.248 | 0.058 | 76.8% |
| 1,000 | 20 | equal/year | 9.443 | 4.109 | 2.30x | 0.248 | 0.058 | 76.8% |
| 10,000 | 10 | equal/year | 11.089 | 4.881 | 2.27x | 2.034 | 0.388 | 80.9% |
| 10,000 | 100 | equal/year | 14.150 | 5.691 | 2.49x | 2.384 | 0.532 | 77.7% |
| 10,000 | 1000 | equal/year | 29.706 | 11.633 | 2.55x | 5.396 | 1.764 | 67.3% |
| 10,000 | 20 | equal/month | 12.968 | 4.870 | 2.66x | 2.068 | 0.401 | 80.6% |
| 10,000 | 20 | equal/year | 11.388 | 4.938 | 2.31x | 2.068 | 0.401 | 80.6% |
| 10,000 | 20 | gaps/year | 11.505 | 5.104 | 2.25x | 2.077 | 0.402 | 80.7% |
| 10,000 | 20 | nested/year | 40.369 | 40.415 | 1.00x | 17.802 | 17.804 | -0.0% |
| 10,000 | 20 | overlap/year | 14.246 | 14.556 | 0.98x | 4.328 | 4.330 | -0.0% |
| 10,000 | 20 | sorted/year | 11.083 | 5.053 | 2.19x | 2.068 | 0.401 | 80.6% |
| 10,000 | 20 | unequal/year | 11.721 | 4.770 | 2.46x | 2.071 | 0.402 | 80.6% |
| 10,000 | 5 | equal/year | 11.062 | 6.075 | 1.82x | 2.034 | 0.388 | 80.9% |
| 10,000 | 50 | equal/year | 11.795 | 5.353 | 2.20x | 2.229 | 0.468 | 79.0% |
| 100,000 | 20 | equal/month | 27.277 | 12.038 | 2.27x | 20.268 | 3.834 | 81.1% |
| 100,000 | 20 | equal/year | 30.322 | 14.409 | 2.10x | 20.268 | 3.834 | 81.1% |
| 100,000 | 20 | equal/year/interval | 23.270 | 19.176 | 1.21x | 31.971 | 21.659 | 32.3% |
| 100,000 | 20 | equal/year/vector | 27.003 | 14.086 | 1.92x | 19.505 | 3.071 | 84.3% |
| 100,000 | 20 | gaps/year/warn | 74.105 | 73.137 | 1.01x | 30.401 | 30.405 | -0.0% |
| 1,000,000 | 20 | equal/month | 173.467 | 79.969 | 2.17x | 202.264 | 38.166 | 81.1% |
| 1,000,000 | 20 | equal/year | 230.318 | 106.731 | 2.16x | 202.264 | 38.166 | 81.1% |
| 1,000,000 | 20 | equal/year/interval | 265.129 | 169.907 | 1.56x | 319.486 | 216.441 | 32.3% |
| 10,000,000 | 20 | equal/year | 3131.751 | 1212.509 | 2.58x | 2022.225 | 381.489 | 81.1% |

![Paired year-based date-classification scaling](fused_scaling.png)

## Alternatives and remaining opportunities

The search-only experiment uses 100,000 precomputed ages and 5–1,000 intervals.
Binary search beat the exploratory linear search at every measured k, including
five intervals (about 2.44 ms versus 3.21 ms). At k=1,000, linear search took
157 ms versus 7.22 ms for binary search. Checked base `findInterval()` was
competitive with binary search (7.99 ms at k=1,000), while allocating additional
R masks/indices. These results do not justify replacing general classification
or adding arithmetic/small-linear specializations. The fused loop's value is
avoiding intermediate vectors and repeated construction around calendar work.
Raw search results are in `../results/search_algorithms.csv`.

Native scalar reference-date recycling could remove another intermediate date
vector, but it remains deferred. Overlapping first/last matching still enumerates
memberships through ivs; all-membership output inherently scales with returned
matches. Observation-unit conversion remains the larger separate bottleneck and
must be investigated only after this milestone is committed.

## Correctness, size and portability

The initial full development suite passed 5,675 assertions, with no failures or
warnings and one optional mudnester skip. The final conservative guard passes all
350 focused assertions. Coverage includes randomized full-object equivalence,
both calendar units/leap policies, exact and neighboring boundaries, missing and
empty inputs, all seven public units, custom definitions/metadata, scalar/vector
references, POSIXct start zones and DST, overlap fallback, native limits,
recycling errors and diagnostic classes/messages/counts/call attribution.
The shared scalar ages also match the independent R anniversary implementation
exactly on deterministic and randomized inputs.

The optimized local unstripped shared library grew from 1,166,152 to 1,242,536
bytes: +76,384 bytes (+6.6%). These include debug symbols and are not installed
stripped-library or source-tarball sizes. No compiler-specific optimization flags
were introduced. The implementation uses existing Rcpp/RcppDate and standard
C++ search; native allocation beyond R-visible buffers has not been profiled.

Package-check completion and cross-platform CI status are recorded below and in
the final summary. The initial package check completed with 0 errors, 0 warnings
and two pre-existing notes (purrr native-symbol inspection and the host compiler's
`-mno-omit-leaf-frame-pointer` flag). A final check covers the conservative guard.

Final milestone check: `devtools::check(document = FALSE)` completed with
**0 errors, 0 warnings, 2 pre-existing notes**. Installed tests passed **5,677**
assertions with the same optional mudnester skip. Examples and all nine vignette
rebuilds passed. The regenerated date help was rendered to text and inspected.
Validation summaries are preserved in `../results/fused/validation.txt`.

The final installed-snapshot supplement explicitly orders birth dates, rather
than relying on the inherited fixture label `sorted` (which sorts only numeric
ages). At one million ordered dates, original/current installed packages measured
209.31/85.56 ms (2.45x), with 202.26/38.17 MiB allocated. Complete outputs match.
See `../results/final/ordered_dates_*.csv` and the performance summary.
