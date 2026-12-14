# Faster elapsed ages and classification of existing ages

This investigation retains Agecraft's public API, S3/vctrs/ivs representations, exact half-open boundaries, units, validation and diagnostics. It starts from local main 93032cc (version 0.1.0.9005). Work was isolated on optimization/elapsed-and-classification through 36fd3b5 and integrated into main for development version 0.1.0.9006 after maintainer approval on 2026-12-14. Measurements retain their original 0.1.0.9005 source identities.

The main classification costs were observation-sized factor/character reconstruction and membership-table preparation. The optimized implementation constructs age groups from integer identifiers, using the existing private constructor, and reuses the fused calendar engine's binary interval search for disjoint definitions. Overlap, interval-observation and diagnostic cases retain the general path. Current definitions are checked on every call; no mutable-S3 validity cache is introduced.

Elapsed calculation uses vectorized seconds arithmetic for ordinary Date and POSIXct inputs. It preserves both Date-to-second multiplications before subtraction, fractional precision, scalar recycling, reversed-date policy and all three output conventions. Subclasses retain difftime dispatch. No new native elapsed kernel or runtime dependency was added.

## Separate-process acceptance results

Classification uses actual five-year cuts through age 110 plus an open final band. Values below are medians of two twenty-repetition block medians, run in baseline/optimized/optimized/baseline order. Memory is cumulative R-visible allocation per call.

| Operation | N | Scenario | Before_ms | After_ms | Speedup | Before_MiB | After_MiB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| categorize_age() | 1000000 | allow | 125.582 | 44.964 | 2.793 | 118.332 | 11.473 |
| categorize_age() | 1000000 | warn | 254.928 | 43.912 | 5.805 | 210.526 | 11.473 |
| calculate_age(day, numeric) | 100000 | Date_scalar | 2.466 | 1.978 | 1.246 | 9.539 | 6.487 |
| calculate_age(week, numeric) | 100000 | Date_scalar | 2.466 | 1.971 | 1.251 | 9.539 | 6.487 |

Classification met the exploratory execution-time and allocation targets at one million observations. Elapsed day/week calculation improved but remained above the exploratory one-millisecond target at 100,000 observations. These targets were not acceptance criteria.

Small interactive calls remain dominated by definition validation. The practical classification gains matter most for large surveillance datasets. Elapsed gains are more modest because input policy checks and result construction remain.

## External context

| Implementation | N | Scenario | Before_ms | After_ms | After_MiB |
| --- | --- | --- | --- | --- | --- |
| agecraft | 100000 | day_completed_numeric | 2.405 | 1.947 | 6.487 |
| agecraft | 100000 | week_completed_numeric | 2.487 | 1.945 | 6.487 |
| agecraft | 1000000 | existing_age_membership | 122.123 | 40.817 | 3.839 |
| ageutils | 1000000 | existing_age_membership | 19.870 | 21.970 | 41.964 |
| AMR | 1000000 | existing_age_membership | 200.584 | 212.147 | 289.943 |
| base | 100000 | day_completed_numeric | 0.465 | 0.461 | 0.763 |
| base | 100000 | week_completed_numeric | 0.478 | 0.475 | 0.763 |
| clock | 100000 | day_completed_numeric | 6.179 | 6.154 | 9.538 |
| clock | 100000 | week_completed_numeric | 6.179 | 6.220 | 9.538 |
| cut | 1000000 | existing_age_membership | 42.127 | 41.141 | 15.263 |
| findInterval | 1000000 | existing_age_membership | 29.931 | 31.443 | 3.815 |
| ivs | 1000000 | existing_age_membership | 496.095 | 533.550 | 142.178 |
| lubridate | 100000 | day_completed_numeric | 2.087 | 2.019 | 5.343 |
| lubridate | 100000 | week_completed_numeric | 2.039 | 1.999 | 5.343 |
| timeplyr | 100000 | day_completed_numeric | 1.753 | 1.760 | 2.148 |
| timeplyr | 100000 | week_completed_numeric | 1.650 | 1.662 | 2.503 |

External classification results contain different information: findInterval returns identifiers; cut and AMR return ordinary factors; ageutils returns a tibble containing an interval factor and per-observation bounds; ivs returns a membership table. Agecraft retains an ordered agecraft_group with level-aligned ivs definitions and observation units. Timing differences do not imply equivalent analytical capabilities. External classification inputs exclude missing ages because ageutils rejects them. All measured group identifiers were checked against an independent findInterval reference.

Historical task figures (2.603 ms days, 4.134 ms weeks at 100,000; 126.7 ms and 118.3 MiB classification at one million) are context, not the denominator for reported improvements. The named original comparative reports could not be located locally, so exact original-study replication and environment matching cannot be certified.

## Correctness and limits

690 complete results and diagnostics compared
Differences: 0
1224 complete edge results and diagnostics compared
Differences: 0

[ FAIL 0 | WARN 0 | SKIP 1 | PASS 6137 ]
0 errors ✔ | 0 warnings ✔ | 2 notes ✖

Complete attributes, levels, unused categories, ordered behavior, missing assignments, interval output, unit conversions, approximate conversion policy and diagnostic classes/messages/counts are included in differential comparisons. See correctness_and_regression.md for full suite and check outcomes.

Arithmetic classification was rejected after 13 decimal-boundary differences. Removing scheme validation and adding another same-unit branch were rejected: validation must remain safe for modified S3 objects, and alignment already allocates no observation vector. R arithmetic was retained for elapsed ages because it improves the existing implementation with less maintenance than another compiled kernel. A debug-object pilot is preserved but excluded from accepted results.

The maintainer reviewed the evidence and approved integration into main on 2026-12-14 for development version 0.1.0.9006. Remaining limits include host timing variability, one platform, a single peak-RSS run per selected case, and potentially unchanged or noisy fallback workloads. Detailed scripts, raw data and six reports are retained in this directory.
