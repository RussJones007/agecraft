# Reuse unit-conversion scales across age vectors

## Outcome and measured bottleneck

Retain the R-only conversion optimization. In paired public workflows at 100,000
observations, `as_age()` improved from 1.165 seconds to 3.17 ms (367x), with
R-visible allocation falling from 8.25 to 5.72 MiB (30.6%). Mixed-unit
classification improved from 1.216 seconds to 20.89 ms (58x). At one million
observations, classification improved from 11.71 seconds to 155.58 ms (75x),
with allocation falling from 198.78 to 175.52 MiB (11.7%).

The initial profile attributed about 99.5% of conversion time to the dependency's
conversion path and its per-element R dispatch. Installed units 1.0.1 invokes
`mapply()` over values when preparing native conversions. The native routine
itself supports vector conversion, but it is private; Agecraft does not call it
or link to a new C library. The implementation instead uses the existing public
unit API to obtain one scale per operation and base R to multiply the values.

## Numerical policy and implementation

`age_convert_values()` keeps normalization and same-unit behavior. For vectors
longer than one element and the seven supported simple time units, it converts
0 and 1 through `units::set_units()`, verifies zero offset and a finite positive
scale, and applies that scale to the numeric vector. This avoids repeated unit
parsing/converter setup for each observation. Empty/scalar/nonstandard-unit cases
and conversions failing the zero-offset guard retain the original dependency path.
No coefficients are hard-coded or cached; dependency unit definitions are read
on every call. Public validation and month/year approximation guards are unchanged.

The multiplication uses the same operand order as UDUNITS's scale converter.
The [units native wrapper](https://github.com/r-quantities/units/blob/main/src/udunits.cpp#L112-L123)
delegates values to the converter, and the
[UDUNITS scale implementation](https://github.com/Unidata/UDUNITS-2/blob/master/lib/converter.c#L326-L345)
multiplies each value by its scale. The restricted time-unit path and zero-offset
check avoid introducing affine or compound-unit conversion rules. Numeric month
and year conversions retain their existing approximation semantics; this does
not substitute fixed days for calendar-aware calculation from dates.

Production tests compare both R values and raw IEEE double bytes for all 49 unit
pairs on 2,009 deterministic edge/random values, including signed zero, NA, NaN,
infinities, overflow, subnormal values and wide exponents. All match the original
conversion exactly. Additional tests preserve scalar/empty behavior, aliases,
nonstandard fallback, invalid-unit errors, named public objects, conversion
directions, interval containment/membership, arithmetic and approximation opt-in.
The focused and related suite passed 1,058 assertions with no failures or warnings.

## Methodology and paired results

`benchmark_unit_conversion.R` loads the original worker from commit `21ab4e4`.
For reference timings it replaces only that worker's namespace binding before
calling `bench::mark()`, restoring it after the measurement. Mock setup is outside
timed expressions; public constructors, validation and metadata are timed in both
paths. Complete-object identity is checked before timing, and input generation is
excluded. Ten measured iterations follow three warmups; the expensive million-row
reference uses three measured iterations. Mixed-unit classification uses three
hour categories; converter/as_age timings do not depend on category count.
All measurements include GC. Allocation is R-visible cumulative allocation,
not peak resident memory or total native allocation. Source hashes, hardware,
Git state and session/dependency versions accompany the raw data.

| n | Scenario | Before ms | After ms | Speedup | Before MiB | After MiB | Allocation reduction |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 100 | private_day_hour | 1.410 | 0.706 | 2.0x | 0.004 | 0.001 | 81.2% |
| 100 | public_as_age | 1.504 | 0.923 | 1.6x | 0.009 | 0.006 | 30.1% |
| 100 | public_classification | 6.114 | 5.483 | 1.1x | 0.023 | 0.020 | 11.7% |
| 1,000 | private_day_hour | 7.632 | 0.730 | 10.5x | 0.039 | 0.008 | 80.1% |
| 1,000 | public_as_age | 10.622 | 1.511 | 7.0x | 0.081 | 0.058 | 28.7% |
| 1,000 | public_classification | 15.263 | 6.002 | 2.5x | 0.201 | 0.178 | 11.5% |
| 10,000 | private_day_hour | 104.857 | 1.005 | 104.3x | 0.430 | 0.076 | 82.3% |
| 10,000 | public_as_age | 124.726 | 1.900 | 65.6x | 0.850 | 0.573 | 32.7% |
| 10,000 | public_classification | 111.359 | 7.890 | 14.1x | 2.036 | 1.758 | 13.6% |
| 100,000 | private_day_hour | 1128.805 | 1.102 | 1024.3x | 4.052 | 0.763 | 81.2% |
| 100,000 | public_as_age | 1165.114 | 3.173 | 367.2x | 8.249 | 5.723 | 30.6% |
| 100,000 | public_classification | 1215.509 | 20.892 | 58.2x | 20.080 | 17.554 | 12.6% |
| 1,000,000 | public_classification | 11712.099 | 155.580 | 75.3x | 198.777 | 175.518 | 11.7% |
| 100,000 | private_year_month_approx | 1218.956 | 0.751 | 1623.1x | 4.052 | 0.763 | 81.2% |

![Mixed-unit classification scaling](unit_conversion_scaling.png)

## Maintenance and scope

The change is one small R branch in the existing worker. It introduces no C++,
compiled dependency, runtime dependency, public API or class changes. Direct
classification of external units-package objects still follows its established
conversion path; no undocumented dependency internals are used. Other interval
operations remain unchanged because their measured costs were already modest or
followed their required output size. General categorical construction remains a
possible future allocation improvement, but it does not justify another broad
change in this performance branch.

The prototype and its original measurement remain under `benchmarks/`. Raw paired
results are in `../results/unit_conversion/`; final full-suite/check/CI outcomes
are reported in the performance summary.
