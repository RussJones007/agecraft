# Baseline architecture

Baseline: local main `93032cc88db3beae2ece27d69cc559cf38f78878`.
No production source, dependency, version, export, or class contract changes are planned.

`age()` constructs a double-backed `agecraft_age` vctrs vector with a scalar
normalized unit attribute. `new_age()` also validates values; it is not a fully
unchecked constructor. Values are fractional, nonnegative, finite or missing.
Display floors values; extraction retains fractions. Seven primary units are
second, minute, hour, day, week, month, year. `units` symbolic metadata and its
conversion factors are reused by explicit `as_age()` conversion. Calendar-to-fine
and month/year conversion require `allow_approx = TRUE`; dates cannot be recovered
from numerical conversion.

`age_auto_unit()` is existing mixed-unit **reporting**, not a general mixed age
vector: it returns a numeric vector with capitalized Day/Week/Month/Year labels in names(). It chooses days,
months and years, optionally weeks. It discards fractions. Numeric values and tolower(names(result)) can supply import
columns for experimental constructors but is unsuitable as a fractional baseline.

`calculate_age()` recycles date pairs with vctrs. Date and POSIXct calendar
calculations use civil dates in the start time zone. Fixed units use elapsed
seconds (days are 86400 seconds). `calendar_age_cpp()` and its R fallback
`calendar_age_r()` implement original-birth-anchored anniversary interpolation.
February 29 yearly anniversaries default to March 1, optionally February 28;
short-month anniversaries roll back. `src/calendar-age.cpp` shares
`calendar_age_value()` between standalone and fused classification. Native dates
outside its supported range fall back to R.

`agecraft_interval` is an ivs record with double start/end fields, a common unit,
optional group names and display symbols. Bounds are [start,end); only upper
bounds may be infinite. Missing endpoints are paired. Gaps and overlaps are legal
interval data. `agecraft_scheme` contains these intervals and metadata; it does
not inherit from intervals. Its `agecraft_interval_scheme` parent supplies shared
inspection and validated replacement. Completeness is relative to inferred or
explicit domain. `agecraft_group` is an ordered factor with level-aligned interval
definitions, not an age measurement.

`categorize_age()` uses sorted boundary search for disjoint numeric groups and
ivs matching for general interval/overlap cases. `categorize_age_from_dates()`
uses fused native year/month calculation and search when eligible, preserving a
staged fallback. This optimized homogeneous route remains the baseline and stays
unchanged. There is no mixed-boundary native engine on main.

vctrs supplies size/recycling, type/cast, proxy/restore and table binding machinery.
Existing classes implement their metadata contracts explicitly. Tibble supports
single age/interval columns; scheme data-frame conversion exposes start/end/unit
and metadata. Separate value/unit columns remain a portable exchange format;
there is no general automatic reconstruction of heterogeneous ages on main.

## Reuse and isolation

Reuse `age()`, `as_age()`, `calculate_age()`, anniversary C++ utilities, vctrs,
ivs after mapping to an unambiguous coordinate, and existing homogeneous matching.
Do not copy production interval classes or subclass `agecraft_age` with incompatible
unit invariants. Experimental classes use `agecraft_` prefixes and live only in
this directory. D uses context-specific elapsed/date coordinates with ivs rather
than pretending mixed endpoints have a context-free total order.

A evaluates explicit metadata maintenance; B evaluates rcrd field invariants;
C evaluates scalar/raw/RLE compression plus expansion costs; D evaluates small
mixed-boundary definitions and direct dates without heterogeneous observations.
Class inheritance and adoption decisions will follow measured evidence.
