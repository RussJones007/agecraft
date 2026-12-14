# Performance results

## Accepted primary comparisons

| Operation | N | Scenario | Before_ms | After_ms | Speedup | Before_MiB | After_MiB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| categorize_age() | 1000000 | allow | 125.582 | 44.964 | 2.793 | 118.332 | 11.473 |
| categorize_age() | 1000000 | warn | 254.928 | 43.912 | 5.805 | 210.526 | 11.473 |
| calculate_age(day, numeric) | 100000 | Date_scalar | 2.466 | 1.978 | 1.246 | 9.539 | 6.487 |
| calculate_age(week, numeric) | 100000 | Date_scalar | 2.466 | 1.971 | 1.251 | 9.539 | 6.487 |

## Scaling sweep

| Operation | N | Scenario | Before_ms | After_ms | Speedup | Before_MiB | After_MiB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| calculate_age(day, numeric) | 100 | Date_scalar | 0.282 | 0.240 | 1.175 | 0.012 | 0.008 |
| calculate_age(day, numeric) | 1000 | Date_scalar | 0.311 | 0.264 | 1.176 | 0.098 | 0.067 |
| calculate_age(day, numeric) | 10000 | Date_scalar | 0.469 | 0.453 | 1.036 | 0.956 | 0.651 |
| calculate_age(day, numeric) | 100000 | Date_scalar | 2.582 | 2.420 | 1.067 | 9.539 | 6.487 |
| calculate_age(day, numeric) | 1000000 | Date_scalar | 25.118 | 25.424 | 0.988 | 95.370 | 64.852 |
| calculate_age(day, numeric) | 10000000 | Date_scalar | 953.056 | 560.401 | 1.701 | 953.677 | 648.501 |
| calculate_age(week, numeric) | 100 | Date_scalar | 0.269 | 0.231 | 1.165 | 0.012 | 0.008 |
| calculate_age(week, numeric) | 1000 | Date_scalar | 0.296 | 0.249 | 1.186 | 0.098 | 0.067 |
| calculate_age(week, numeric) | 10000 | Date_scalar | 0.473 | 0.406 | 1.165 | 0.956 | 0.651 |
| calculate_age(week, numeric) | 100000 | Date_scalar | 3.311 | 4.044 | 0.819 | 9.539 | 6.487 |
| calculate_age(week, numeric) | 1000000 | Date_scalar | 35.900 | 26.935 | 1.333 | 95.370 | 64.852 |
| calculate_age(week, numeric) | 10000000 | Date_scalar | 893.022 | 596.161 | 1.498 | 953.677 | 648.501 |
| categorize_age() | 100 | equal | 6.279 | 5.933 | 1.058 | 0.051 | 0.032 |
| categorize_age() | 1000 | equal | 6.489 | 5.570 | 1.165 | 0.158 | 0.042 |
| categorize_age() | 10000 | equal | 8.599 | 5.650 | 1.522 | 1.222 | 0.145 |
| categorize_age() | 100000 | equal | 16.764 | 11.836 | 1.416 | 11.869 | 1.175 |
| categorize_age() | 1000000 | equal | 114.242 | 47.619 | 2.399 | 118.334 | 11.475 |
| categorize_age() | 10000000 | equal | 1751.680 | 458.695 | 3.819 | 1182.989 | 114.472 |

![Classification time and allocation](../figures/classification.png)

![Fixed-duration time and allocation](../figures/elapsed.png)

## External implementations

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

Installed comparison versions: R 4.6.2; bench 1.1.4; timeplyr 1.1.2; lubridate 1.9.5; clock 0.7.4; ageutils 0.1.2; AMR 3.1.0; ivs 0.2.0. Both Agecraft variants retain version 0.1.0.9005 and are distinguished by source revision and hashes. Full dependency/session versions are saved beside the measurements.

See optimization_summary.md for return-value differences. Day/week comparisons return completed plain numeric values; all equal the independent expected values before timing. Clock uses fixed sys-time durations cast to seconds. Classifications use positive fractional ages and exact boundaries are covered separately by correctness tests.

206 paired sweep cases are saved, plus the separate acceptance, external and search/arithmetic experiments.

CSV files retain the 25th/75th percentiles, elapsed extrema, observations per second, allocation and GC frequency. The complete sweep uses 15 iterations through one million, five at ten million; separate-process acceptance uses two 20-iteration blocks per variant, each with three warmups. External order is randomized. The sweep order is fixed and resumable. See methodology.md for scope and limitations.

The debug-build pilot is excluded. Initial small-case baseline work overlapped short correctness runs, so the balanced fresh-process acceptance evidence governs primary conclusions. The full sweep is scaling/regression screening rather than a controlled claim about every tiny timing difference. There is no universal speed guarantee.

| Workload | Peak_RSS_MiB |
| --- | --- |
| baseline_classification | 615.164 |
| baseline_elapsed | 718.941 |
| optimized_classification | 423.867 |
| optimized_elapsed | 566.949 |

Peak process RSS values are in results/peak_*.txt and include R, packages, fixtures and output. They are single isolated ten-million-row workloads, not incremental per-call allocation. They must not be compared directly to bench::mark cumulative allocated bytes.
