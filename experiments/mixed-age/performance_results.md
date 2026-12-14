# Execution-time measurements

The completed grid spans 10 to 10000000 observations and six unit distributions. Each successful row is a median of three iterations using bench; minimum time is zero and GC filtering is disabled. This is an exploratory local measurement, with no confidence interval or claim of universal speed. Other processes and the supplemental run could contend for CPU. Native D rows were refreshed after the final overflow guard and validated constructors after the zero-length unit guard; initial and final rows are retained separately. Absolute timings varied between runs, including the unchanged homogeneous constructor, so small differences should not be interpreted as stable speed rankings. Input generation, C++ compilation and explicit between-case gc() are excluded.

The initial bulk run reported a trailing parser error after all data and environment exports, caused by editing its source during execution. All expected cases were verified; the immutable current runner subsequently passed an isolated smoke run. See results/provenance.txt for the recovery and final measurement refreshes.

## Validated construction at one million, random units

| representation | ms | relative_to_baseline |
|---|---|---|
| baseline | 24.702 | 1.0000 |
| A_raw | 34.816 | 1.4094 |
| A_integer | 33.976 | 1.3754 |
| A_double | 35.959 | 1.4557 |
| A_character | 42.010 | 1.7007 |
| A_factor | 35.147 | 1.4228 |
| B_raw | 34.179 | 1.3836 |
| B_integer | 31.972 | 1.2943 |
| C_adaptive | 64.818 | 2.6240 |

Internal construction is measured separately. Baseline new_age still validates values and units. A/B experimental internal constructors trust prevalidated codes and values, so their timings must not be described as equally validated alternatives. Adaptive construction includes choosing scalar/raw/RLE storage.

## Subsetting at one million, random units

| representation | ms | allocated_MB |
|---|---|---|
| baseline | 10.4970 | 28.0010 |
| A_raw | 6.7843 | 18.5000 |
| A_integer | 5.7893 | 14.0000 |
| A_double | 7.8745 | 22.0000 |
| A_character | 22.5520 | 30.0000 |
| A_factor | 7.9561 | 22.0000 |
| B_raw | 2.9038 | 6.5001 |
| B_integer | 3.1200 | 8.0001 |
| C_adaptive | 35.2590 | 81.9260 |

B benefits from native paired-field slicing; C decodes and recompresses. Constructor cost alone does not rank vector-operation performance. These prototypes have different validation/restoration responsibilities from the existing age class.

## Date classification at one million

| distribution | representation | operation | ms | allocated_MB |
|---|---|---|---|---|
| shared | D_R | direct_classification | 9546.800 | 1578.000 |
| shared | staged_native_units | mixed_classification | 358.040 | 704.010 |
| shared | baseline | date_classification_homogeneous | 85.092 | 40.003 |
| individual | D_R | direct_classification | 9451.900 | 1570.000 |
| individual | staged_native_units | mixed_classification | 418.230 | 696.010 |
| individual | baseline | date_classification_homogeneous | 82.168 | 32.003 |
| shared | D_native | direct_classification | 117.310 | 12.000 |
| individual | D_native | direct_classification | 110.760 | 20.000 |

Native D and staged routes use the same illustrative mixed scheme. Baseline date classification uses homogeneous year boundaries and is a control workload, not an equivalent mixed scheme. The native prototype takes numeric Date payloads, validates native ranges and bounds, handles scalar references, and returns integer indices; production homogeneous classification additionally builds age-group metadata and applies public policies. These differences limit direct public-API comparisons.

Materializing the per-unit age coordinates into one heterogeneous record vector adds the following cost (shared reference date):

| n | operation | representation | seconds | allocated_bytes | gc |
|---|---|---|---|---|---|
| 1000000 | materialized_mixed_classification | B_raw | 0.66793 | 1092000000 | 32 |

epidemiology.csv adds a synthetic workload with neonatal days, infant weeks/months and gamma-shaped adult ages; it corroborates the native/staged allocation pattern without claiming population representativeness. operation-relative.csv contains every matched baseline workload ratio; date-relative.csv contains equivalent mixed-scheme ratios relative to native D. These complement the selected tables above.

Raw CSVs include constructor, subset, concatenate, assignment, recycle, identity comparison, same-unit semantic comparison, explicit normalization, classification and selected dplyr operations. supplement.csv adds exact fixed cross-unit comparison, conversion, calendar-anniversary comparison, materialized mixed classification and interval/scheme construction. definition-only validation is scalar regardless of dataset n; n labels its surrounding workload and is not a million-boundary benchmark.

The baseline uses identical numeric values with a scalar year unit. It cannot represent the heterogeneous input units; representation timing ratios therefore compare storage responsibilities, not identical semantic outputs. Cross-unit fixed comparisons are meaningful equivalent operations. No ranking uses unsafe numeric ordering or failed grouping as a performance advantage.

Failures and unsupported operations are retained in benchmark-errors.csv. Record grouping is deliberately blocked when vctrs requests a chronological ordering proxy. Tidyverse timing cases run only through one million to avoid large unique-key grouping costs; 10-million cases cover the core storage/compute paths. Three repeats provide exploratory medians, not stable estimates for tiny vectors. timing.svg plots constructor and subset scaling; date-classification.svg compares direct/staged mixed classification.
