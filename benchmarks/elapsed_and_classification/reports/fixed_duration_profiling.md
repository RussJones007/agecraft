# Fixed-duration execution and memory

calculate_age matches unit/output/leap policy, coerces reference input with as.Date when the start is Date, asserts Date/Date or POSIXct/POSIXct, recycles via vctrs, and applies reversed-date diagnostics/masking. Year/month units use the unchanged calendar engine. Fixed units formerly passed through difftime in seconds, divided by a unit constant, and constructed a fractional age or floored numeric/units result.

The baseline profile at one million Date observations attributed 66% total sampled time to difftime and 23.6% to reversed-date policy checks. Date-to-POSIXct coercion and repeated temporary numeric vectors were material allocation costs. The policy checks remain; numeric output already avoided age-class construction before this work.

| Method | Milliseconds | MiB |
| --- | --- | --- |
| elapsed_cpp | 9.119 | 22.888 |
| elapsed_difftime | 12.296 | 53.406 |
| elapsed_R_seconds | 6.012 | 15.259 |
| elapsed_R_days | 3.877 | 15.259 |

These raw arithmetic experiments exclude public input validation/output construction. The C++ prototype includes numeric coercion; no claim is made that every possible native implementation is slower. The simpler R implementation was adopted because it reduces temporary classes/vectors without adding a second native calculation engine.

For Date pairs, the result is (numeric(end)*86400 - numeric(start)*86400) / seconds_per_unit. The two multiplications intentionally retain difftime's rounding for fractional Date values; (end-start)/7 is not substituted. POSIXct pairs subtract their numeric seconds directly. Constants for seconds/minutes/hours/days/weeks remain 1/60/3600/86400/604800. Calendar months/years are not approximated.

The optimized arithmetic is guarded by exact ordinary Date/POSIXct class vectors; subclasses retain dependency dispatch. Supported mixed Date/POSIXct input follows the existing Date-start coercion; POSIXct starts still require POSIXct references. Civil calendar behavior, time zones, DST, empty/scalar inputs and vector recycling remain unchanged. Fractional native ages still pass through the age constructor's full validation. Completed numeric and units outputs retain floor and their original constructors.

## Public acceptance results

| Operation | N | Scenario | Before_ms | After_ms | Speedup | Before_MiB | After_MiB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| calculate_age(day, age) | 100000 | Date_scalar | 3.915 | 3.405 | 1.150 | 13.736 | 9.921 |
| calculate_age(day, numeric) | 100000 | Date_scalar | 2.466 | 1.978 | 1.246 | 9.539 | 6.487 |
| calculate_age(week, age) | 100000 | Date_scalar | 3.944 | 3.412 | 1.156 | 13.736 | 9.921 |
| calculate_age(week, numeric) | 100000 | Date_scalar | 2.466 | 1.971 | 1.251 | 9.539 | 6.487 |
