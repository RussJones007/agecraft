# Function-by-function public API review

> Historical function inventory; not the current export list. See
> [classification consolidation](../../api_review/classification_consolidation.md)
> for the later authorized removal and explicit-boundary conversion rule.

Baseline: 2026-12-11, branch `main`, commit `55d9dd2b6527df4a4baca49ba854e666c5d27a9c`, package `0.1.0.9000`; initially clean, three commits ahead of the local `origin/main` tracking ref. No fetch performed.

Read with [the findings and class review](../../public_api_function_review.md). This inventory covers all 30 function exports. Signatures/default expressions are from the loaded local checkout, not the installed release. Choice-vector defaults select their first entry through `match.arg()`. `...` is a real argument where shown. Direct implementation calls below are static AST references; dynamic S3 dispatch is described in the review text and method inventory. Test references identify explicit symbol use, not a claim of exhaustive execution coverage.

## `age()`

**Role:** constructor. **Source:** [R/age-class.R](../../../R/age-class.R#L114). **Help:** [age.Rd](../../../man/age.Rd).

```r
function (x = double(), unit = "year")
```

**Accepted inputs:** Plain integer/double vector; no class or dimensions; finite nonnegative values or NA/NaN. One supported simple time unit.

**Return contract:** age/vctrs_vctr/double; same observation count.

**Implementation dependencies:** `age_abort`, `new_age`. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `age:rds`:

```text
Class logical; TRUE
```

**Review and disposition:** Retain as the primary value constructor. It assigns a known unit; as_age converts existing representations. Do not combine it with date calculation or accept classed numeric inputs by stripping their metadata.

**Related interfaces:** as_age, calculate_age, is_age.

**Relevant existing tests:** `tests/testthat/test-age-arithmetic.R`; `tests/testthat/test-age-class.R`; `tests/testthat/test-age-group.R`; `tests/testthat/test-age-interval-breaks.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-scheme-categorize.R`; `tests/testthat/test-age-scheme-classify.R`; `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-age-scheme-duplicates.R`; `tests/testthat/test-age-scheme-factor-units.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-registry.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-classification-diagnostics.R`; `tests/testthat/test-cli-diagnostics.R`; `tests/testthat/test-dimensional-validation.R`; `tests/testthat/test-floating-point-boundaries.R`; `tests/testthat/test-mudnester.R`; `tests/testthat/test-options.R`; `tests/testthat/test-release-api.R`.

**Documented purpose:** See linked help topic.

## `age.cat()`

**Role:** deprecated compatibility wrapper. **Source:** [R/Age_calculation.r](../../../R/Age_calculation.r#L247). **Help:** [age.cat.Rd](../../../man/age.cat.Rd).

```r
function (.ages, .lower = 0, .upper = 70, .by = 10, .sep = "-",      .above.char = " +")
```

**Accepted inputs:** Dotted legacy argument names .ages/.lower/.upper/.by/.sep/.above.char.

**Return contract:** Current categorize_age default age_group; once-per-session message.

**Implementation dependencies:** `show_message_once`, `categorize_age` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `legacy.dotcat`:

```text
Class age_group/ordered/factor; structure(c(1L, 1L, 1L), levels = c("0-9", "10-19", "20-29", 
"30-39", "40-49", "50-59", "60-69", "70 +"), intervals = structure(list(
    start = c(0, 10, 20, 30, 40, 50, 60, 70), end = c(10, 20, 
    30, 40, 50, 60, 70, Inf)), symbols = list(below = "0-", sep = "-", 
    above = " +"), class = c("age_interval", "ivs_iv", "vctrs_rcrd", 
"vctrs_vctr")), class = c("age_group", "ordered", "factor"))
```

**Review and disposition:** Retain per policy. Mechanical wrapper; future removal belongs to an announced breaking release. Its dotted arguments are a compatibility reason to keep a separate function rather than aliasing the function object.

**Related interfaces:** categorize_age, age_cat.

**Relevant existing tests:** `tests/testthat/test-Age_calculation.R`.

**Documented purpose:** See linked help topic.

## `age_auto_unit()`

**Role:** ordinary reporting helper. **Source:** [R/Age_calculation.r](../../../R/Age_calculation.r#L409). **Help:** [age_auto_unit.Rd](../../../man/age_auto_unit.Rd).

```r
function (birth, event, allowed_units = c("day", "month", "year"))
```

**Accepted inputs:** Date/POSIXct birth and event; allowed_units contains day, optionally week/month/year.

**Return contract:** Named numeric completed values; names identify per-element reporting units.

**Implementation dependencies:** `age_abort`, `as_civil_date`, `age_end_before_start`, `calculate_age` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `auto`:

```text
Class numeric; c(Month = 1)
```

**Review and disposition:** Retain as an advanced reporting convenience, not a homogeneous age vector. Its mixed units cannot be represented by one age unit. Legacy day threshold (>30 without weeks), name-based units, and civil-date treatment deserve prominent help. A future table output could be clearer, but changing return type is breaking.

**Related interfaces:** calculate_age, age.

**Relevant existing tests:** `tests/testthat/test-Age_calculation.R`; `tests/testthat/test-auto-weeks.R`; `tests/testthat/test-calculated-age-class.R`; `tests/testthat/test-calendar-boundaries.R`; `tests/testthat/test-options.R`.

**Documented purpose:** See linked help topic.

## `age_cat()`

**Role:** deprecated compatibility wrapper. **Source:** [R/Age_calculation.r](../../../R/Age_calculation.r#L455). **Help:** [age_cat.Rd](../../../man/age_cat.Rd).

```r
function (ages, lower = 0, upper = 70, by = 10, sep = "-", above.char = " +")
```

**Accepted inputs:** Legacy ages/lower/upper/by/sep/above.char only.

**Return contract:** Current categorize_age default age_group; once-per-session warning.

**Implementation dependencies:** `warn_deprecated_once`, `categorize_age` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `legacy.cat`:

```text
Class age_group/ordered/factor; structure(c(1L, 1L, 1L), levels = c("0-9", "10-19", "20-29", 
"30-39", "40-49", "50-59", "60-69", "70 +"), intervals = structure(list(
    start = c(0, 10, 20, 30, 40, 50, 60, 70), end = c(10, 20, 
    30, 40, 50, 60, 70, Inf)), symbols = list(below = "0-", sep = "-", 
    above = " +"), class = c("age_interval", "ivs_iv", "vctrs_rcrd", 
"vctrs_vctr")), class = c("age_group", "ordered", "factor"))
```

**Review and disposition:** Retain per policy; forwards directly. Do not add new features or remove before the promised release. Explain that compatibility retains entry points, not the historical exact bare-factor class.

**Related interfaces:** categorize_age, age.cat.

**Relevant existing tests:** `tests/testthat/test-Age_calculation.R`.

**Documented purpose:** See linked help topic.

## `age_cat_iv()`

**Role:** package S3 generic / lower-level classifier. **Source:** [R/age-interval-classify.R](../../../R/age-interval-classify.R#L64). **Help:** [age_cat_iv.Rd](../../../man/age_cat_iv.Rd).

```r
function (age, intervals, multiple = c("error", "first", "last"),      convert_units = c("age_to_group", "group_to_age", "none"),      allow_approx = FALSE)
```

**Accepted inputs:** Numeric/integer/double, age, units, age_interval or bare ivs_iv; numeric cuts or age_interval definitions. Date/POSIXct/default methods reject.

**Return contract:** Ordinary ordered factor, without age_group definition metadata.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `age_cat_iv`:

```text
Class ordered/factor; structure(c(1L, 2L, NA), levels = c("Young", "Older"), class = c("ordered", 
"factor"))
```

**Review and disposition:** Retain as a compatibility/advanced interface; lead users to categorize_age. It is not a perfect alias: result metadata, numeric finite-terminal rule, accepted by values and validation differ. Internally consolidate repeated alignment/location/factor assembly only with parity tests; no need to export another matching engine.

**Related interfaces:** categorize_age, as_age_interval.

**Relevant existing tests:** `tests/testthat/test-age-class.R`; `tests/testthat/test-age-interval-contract.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-interval.R`; `tests/testthat/test-calculated-age-class.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-dimensional-validation.R`; `tests/testthat/test-floating-point-boundaries.R`; `tests/testthat/test-fractional-groups.R`; `tests/testthat/test-named-groups.R`; `tests/testthat/test-options.R`; `tests/testthat/test-release-validation.R`.

**Documented purpose:** See linked help topic.

## `age_group()`

**Role:** constructor. **Source:** [R/age-group.R](../../../R/age-group.R#L55). **Help:** [age_group.Rd](../../../man/age_group.Rd).

```r
function (x = character(), intervals)
```

**Accepted inputs:** Character or factor assignments matching present, chronological age_interval definitions with unique nonblank effective labels. Empty assignments/definitions allowed.

**Return contract:** Integer age_group/ordered/factor, one observation per element and one definition per level.

**Implementation dependencies:** `reject_legacy_age_group`, `validate_age_interval`, `age_interval_labels`, `age_abort`, `new_age_group` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `age_group:rds`:

```text
Class logical; TRUE
```

**Review and disposition:** Retain. Constructing known labels differs from classifying measured ages. Never infer boundaries by parsing arbitrary category names. Its distinct role justifies the class and constructor. Keep structural edits as reclassification from original ages.

**Related interfaces:** categorize_age, group_intervals.

**Relevant existing tests:** `tests/testthat/test-age-group-migration.R`; `tests/testthat/test-age-group.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-release-api.R`.

**Documented purpose:** See linked help topic.

## `age_interval()`

**Role:** constructor. **Source:** [R/age-interval-class.R](../../../R/age-interval-class.R#L276). **Help:** [age_interval.Rd](../../../man/age_interval.Rd).

```r
function (start = double(), end = double(), unit = NULL, below = "0-",      sep = "-", above = "+", breaks = NULL)
```

**Accepted inputs:** Paired numeric start/end (scalar end recycled), or at least two increasing numeric breaks; optional unit and scalar display strings.

**Return contract:** age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr, double endpoint record.

**Implementation dependencies:** `age_abort`, `new_age_interval` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `age_interval:rds`:

```text
Class logical; TRUE
```

**Review and disposition:** Retain as the primary definition constructor, especially breaks=. Explicit pairs support gaps/overlaps and fractions. Empty construction and paired missing endpoints are valid. Do not force schemes or factors on ordinary ranges. Unit strings are only required to be nonblank here; supported-time validation is stricter in ages/schemes.

**Related interfaces:** as_age_interval, ivs::iv_start, ivs::iv_end.

**Relevant existing tests:** `tests/testthat/test-age-arithmetic.R`; `tests/testthat/test-age-class.R`; `tests/testthat/test-age-group-migration.R`; `tests/testthat/test-age-group.R`; `tests/testthat/test-age-interval-breaks.R`; `tests/testthat/test-age-interval-compare.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-interval-print.R`; `tests/testthat/test-age-scheme-categorize.R`; `tests/testthat/test-age-scheme-class.R`; `tests/testthat/test-age-scheme-classify.R`; `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-age-scheme-duplicates.R`; `tests/testthat/test-age-scheme-factor-units.R`; `tests/testthat/test-age-scheme-inferred-domain.R`; `tests/testthat/test-age-scheme-inspection.R`; `tests/testthat/test-age-scheme-methods.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-calculated-age-class.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-categorize-dates.R`; `tests/testthat/test-categorize-output.R`; `tests/testthat/test-classification-diagnostics.R`; `tests/testthat/test-classification-fast-path.R`; `tests/testthat/test-cli-diagnostics.R`; `tests/testthat/test-dimensional-validation.R`; `tests/testthat/test-floating-point-boundaries.R`; `tests/testthat/test-fractional-groups.R`; `tests/testthat/test-has-overlaps.R`; `tests/testthat/test-named-groups.R`; `tests/testthat/test-options.R`; `tests/testthat/test-public-constructor.R`; `tests/testthat/test-release-api.R`; `tests/testthat/test-release-correctness.R`; `tests/testthat/test-release-validation.R`; `tests/testthat/test-scheme-warnings.R`; `tests/testthat/test-vector-metadata.R`.

**Documented purpose:** See linked help topic.

## `age_interval_to_char()`

**Role:** compatibility formatting helper. **Source:** [R/age-interval-print.R](../../../R/age-interval-print.R#L52). **Help:** [age_interval_to_char.Rd](../../../man/age_interval_to_char.Rd).

```r
function (groups, sep = get_symbols(groups)[["sep"]] %||% "-",      above = get_symbols(groups)[["above"]] %||% " +", below = get_symbols(groups)[["below"]] %||%          "0", all_ages = "All")
```

**Accepted inputs:** Age/bare numeric ivs intervals; symbol overrides and all_ages label.

**Return contract:** Boundary-only character labels; missing preserved; category names/units excluded.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `helper`:

```text
Class character; c("0-4", "5+")
```

**Review and disposition:** Retain compatibility export; prefer format/as.character in new code. Its per-call symbols and all_ages parameter provide advanced behavior current format ignores, so removal requires forwarding these options or an intentional loss. Do not use formatted labels as lossless serialization.

**Related interfaces:** format, as.character, age_interval.

**Relevant existing tests:** `tests/testthat/test-age-interval.R`.

**Documented purpose:** See linked help topic.

## `age_scheme()`

**Role:** constructor. **Source:** [R/age-scheme-class.R](../../../R/age-scheme-class.R#L159). **Help:** [age_scheme.Rd](../../../man/age_scheme.Rd).

```r
function (intervals, id, name, type = c("partition", "classification"),      domain = NULL, purpose = NULL, organization = NULL, source = NULL,      reference = NULL, version = NULL, verified = FALSE, notes = NULL,      warn_overlap = TRUE, warn_incomplete = TRUE)
```

**Accepted inputs:** Nonempty named intervals with supported time unit; id/name; partition or classification; optional domain/provenance; warning flags.

**Return contract:** One age_scheme named list with calculated complete and optional ancestry; not a vector of schemes.

**Implementation dependencies:** `age_scheme_check_warning_flag`, `age_scheme_assess`, `age_scheme_warn` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `age_scheme:rds`:

```text
Class logical; TRUE
```

**Review and disposition:** Retain composition and metadata fields. The many arguments represent real provenance; a smaller constructor that loses this information is not an improvement. Group common examples first in help. Keep derived completeness read-only and verified as a caller claim.

**Related interfaces:** validate_age_scheme, scheme_intervals, summary.

**Relevant existing tests:** `tests/testthat/test-age-arithmetic.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-scheme-categorize.R`; `tests/testthat/test-age-scheme-class.R`; `tests/testthat/test-age-scheme-classify.R`; `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-age-scheme-duplicates.R`; `tests/testthat/test-age-scheme-factor-units.R`; `tests/testthat/test-age-scheme-inferred-domain.R`; `tests/testthat/test-age-scheme-inspection.R`; `tests/testthat/test-age-scheme-methods.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-categorize-dates.R`; `tests/testthat/test-classification-diagnostics.R`; `tests/testthat/test-dimensional-validation.R`; `tests/testthat/test-floating-point-boundaries.R`; `tests/testthat/test-has-overlaps.R`; `tests/testthat/test-options.R`; `tests/testthat/test-release-api.R`; `tests/testthat/test-scheme-warnings.R`.

**Documented purpose:** See linked help topic.

## `as_age()`

**Role:** S3 generic / coercion. **Source:** [R/age-class.R](../../../R/age-class.R#L140). **Help:** [age.Rd](../../../man/age.Rd).

```r
function (x, unit = NULL, allow_approx = FALSE, ...)
```

**Accepted inputs:** Numeric, age, or units; default method rejects other objects. Numeric defaults to year; age/units preserve source unit unless a target is supplied.

**Return contract:** Validated age vector.

**Implementation dependencies:** `age_abort` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `as_age.dots`:

```text
Class age/vctrs_vctr/double; structure(2, unit = "year", class = c("age", "vctrs_vctr", "double"
))
```

**Review and disposition:** Retain. Conversion and construction have different responsibilities. Delegate future units replacement to this safeguard only if approximation consent can be expressed. Reject unused dots in a future reviewed change: a misspelled unit is silently ignored today.

**Related interfaces:** age, units, as.numeric.

**Relevant existing tests:** `tests/testthat/test-age-arithmetic.R`; `tests/testthat/test-age-class.R`; `tests/testthat/test-age-scheme-classify.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-cli-diagnostics.R`; `tests/testthat/test-dimensional-validation.R`; `tests/testthat/test-floating-point-boundaries.R`.

**Documented purpose:** See linked help topic.

## `as_age_interval()`

**Role:** S3 generic / coercion. **Source:** [R/age-interval-coerce.R](../../../R/age-interval-coerce.R#L167). **Help:** [as_age_interval.Rd](../../../man/as_age_interval.Rd).

```r
function (x = double(), below = "0-", sep = "-", above = "+",      unit = NULL)
```

**Accepted inputs:** Integer/double cuts, character completed-age labels, factors, bare ivs_iv, or age_interval. No default method.

**Return contract:** age_interval; numeric finite terminal cut adds a one-unit band.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `converter.finite`:

```text
Class age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr; structure(list(start = c(0, 5, 18), end = c(5, 18, 19)), symbols = list(
    below = "0-", sep = "-", above = "+"), class = c("age_interval", 
"ivs_iv", "vctrs_rcrd", "vctrs_vctr"))
```

**Review and disposition:** Retain for parsing and conversion. Recommend age_interval(breaks=) for new numeric definitions. Character and numeric semantics are not interchangeable with factor assignments. Fix the documented colon separator claim; investigate the validator/extractor digit limits. Never reinterpret an assigned age_group as numeric age bounds.

**Related interfaces:** age_interval, valid_age_interval_symbol.

**Relevant existing tests:** `tests/testthat/test-age-interval-breaks.R`; `tests/testthat/test-age-interval-contract.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-interval.R`; `tests/testthat/test-cli-diagnostics.R`; `tests/testthat/test-fractional-groups.R`; `tests/testthat/test-named-groups.R`; `tests/testthat/test-release-validation.R`; `tests/testthat/test-vector-metadata.R`.

**Documented purpose:** See linked help topic.

## `calc_age()`

**Role:** deprecated compatibility wrapper. **Source:** [R/Age_calculation.r](../../../R/Age_calculation.r#L181). **Help:** [calc_age.Rd](../../../man/calc_age.Rd).

```r
function (start, end = lubridate::now(), unit = c("year", "day",      "hour", "minute", "month", "second", "week"))
```

**Accepted inputs:** Same start/end/unit conventions as calculate_age; no output or leap_day arguments.

**Return contract:** Completed-age units vector, with once-per-session deprecation message.

**Implementation dependencies:** `calculate_age`, `show_message_once` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `legacy.calc`:

```text
Class units; structure(1, units = structure(list(numerator = "year", denominator = character(0)), class = "symbolic_units"), class = "units")
```

**Review and disposition:** Retain through the next non-development release. Replace in new code with calculate_age(..., output="units"). Removing it or routing to the new default fractional result would break callers.

**Related interfaces:** calculate_age.

**Relevant existing tests:** `tests/testthat/test-Age_calculation.R`; `tests/testthat/test-calculated-age-class.R`; `tests/testthat/test-options.R`.

**Documented purpose:** See linked help topic.

## `calculate_age()`

**Role:** ordinary function / calculation. **Source:** [R/Age_calculation.r](../../../R/Age_calculation.r#L98). **Help:** [calculate_age.Rd](../../../man/calculate_age.Rd).

```r
function (start, end = lubridate::now(), unit = c("year", "day",      "hour", "minute", "month", "second", "week"), output = c("age",      "units", "numeric"), leap_day = c("mar1", "feb28"))
```

**Accepted inputs:** Date start with end coercible to Date, or POSIXct pair; vctrs scalar/common-size recycling; seven named units.

**Return contract:** Default fractional age; output units or numeric gives completed values.

**Implementation dependencies:** `age_end_before_start`, `as_civil_date`, `calendar_age_cpp`, `calendar_age_r`, `age` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `calculation`:

```text
Class age/vctrs_vctr/double; structure(1.4958904109589, unit = "year", class = c("age", "vctrs_vctr", 
"double"))
```

**Review and disposition:** Retain as the primary date calculation. Calendar anniversaries and elapsed units are substantive distinctions. The current-time default is convenient but reproducible analysis should supply end. Preserve leap_day and output defaults. No existing generic has a sufficiently specific age calculation contract.

**Related interfaces:** age, calc_age, categorize_age_from_dates.

**Relevant existing tests:** `tests/testthat/test-Age_calculation.R`; `tests/testthat/test-calculated-age-class.R`; `tests/testthat/test-calendar-boundaries.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-categorize-dates.R`; `tests/testthat/test-cli-diagnostics.R`; `tests/testthat/test-date-validation.R`; `tests/testthat/test-options.R`; `tests/testthat/test-release-correctness.R`.

**Documented purpose:** See linked help topic.

## `categorize_age()`

**Role:** ordinary classification function. **Source:** [R/Age_calculation.r](../../../R/Age_calculation.r#L322). **Help:** [calculate_age.Rd](../../../man/calculate_age.Rd).

```r
function (ages, lower = 0, upper = 70, by = 10, sep = "-", above.char = " +",      multiple = c("error", "first", "last"), convert_units = c("age_to_group",          "group_to_age", "none"), allow_approx = FALSE, output = c("factor",          "interval"))
```

**Accepted inputs:** Numeric, age, supported units, or ivs observations; by is positive width, cuts, age_interval, or age_scheme. Direct dates rejected.

**Return contract:** Default age_group; alternatively matched age_interval per observation.

**Implementation dependencies:** `age_abort`, `is_age_scheme`, `scheme_intervals`, `is_age_interval`, `as_age_interval`, `age_interval`, `age_cat_iv_age_unit`, `age_cat_iv_align_units`, `age_classification_domain`, `age_interval_locations`, `age`, `age_match_indices`, `age_interval_labels`, `age_group` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `interval.inherit.unit`:

```text
Class age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr; structure(list(start = 0, end = 5), symbols = list(below = "0-", 
    sep = "-", above = "+"), class = c("age_interval", "ivs_iv", 
"vctrs_rcrd", "vctrs_vctr"))
```

**Review and disposition:** Retain as the primary single-assignment workflow. Several representations share one matcher. Avoid adding all-membership tables to output: row cardinality and missing/unmatched status differ. Numeric width and explicit cuts have distinct semantics. Fix or explicitly document the unitless interval-output asymmetry before promising metadata parity.

**Related interfaces:** classify_age_scheme, age_cat_iv, categorize_age_from_dates.

**Relevant existing tests:** `tests/testthat/test-age-arithmetic.R`; `tests/testthat/test-age-class.R`; `tests/testthat/test-age-group-migration.R`; `tests/testthat/test-age-group.R`; `tests/testthat/test-age-interval-breaks.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-scheme-categorize.R`; `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-age-scheme-duplicates.R`; `tests/testthat/test-age-scheme-factor-units.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-registry.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-calculated-age-class.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-categorize-dates.R`; `tests/testthat/test-categorize-output.R`; `tests/testthat/test-classification-diagnostics.R`; `tests/testthat/test-cli-diagnostics.R`; `tests/testthat/test-dimensional-validation.R`; `tests/testthat/test-floating-point-boundaries.R`; `tests/testthat/test-fractional-groups.R`; `tests/testthat/test-mudnester.R`; `tests/testthat/test-named-groups.R`; `tests/testthat/test-options.R`; `tests/testthat/test-presets-migration.R`; `tests/testthat/test-release-api.R`; `tests/testthat/test-release-correctness.R`; `tests/testthat/test-release-validation.R`.

**Documented purpose:** See linked help topic.

## `categorize_age_from_dates()`

**Role:** composed workflow wrapper. **Source:** [R/categorize-age-from-dates.R](../../../R/categorize-age-from-dates.R#L54). **Help:** [categorize_age_from_dates.Rd](../../../man/categorize_age_from_dates.Rd).

```r
function (birth_date, reference_date, by, unit = NULL, leap_day = c("mar1",      "feb28"), multiple = c("error", "first", "last"), output = c("factor",      "interval"))
```

**Accepted inputs:** Explicit Date/POSIXct birth_date/reference_date; by age_scheme or age_interval; definition unit inferred, or explicit matching unit required.

**Return contract:** age_group or matched age_interval, via target-unit calculated ages.

**Implementation dependencies:** `age_abort`, `is_age_scheme`, `scheme_intervals`, `is_age_interval`, `validate_age_interval`, `normalize_age_unit`, `calculate_age`, `categorize_age` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `from.dates`:

```text
Class age_group/ordered/factor; structure(1L, levels = c("Young", "Older"), intervals = structure(list(
    start = c(0, 5), end = c(5, Inf)), symbols = list(below = "0-", 
    sep = "-", above = "+"), unit = "year", class = c("age_interval", 
"ivs_iv", "vctrs_rcrd", "vctrs_vctr"), group_names = c("Young", 
"Older")), class = c("age_group", "ordered", "factor"), units = "year")
```

**Review and disposition:** Retain despite wrapping two public functions. It prevents accidental approximate calendar conversion and requires a reproducible reference date. Folding dates into categorize_age would require new arguments and dispatch ambiguities. Existing start/end and birth/event names must remain compatible.

**Related interfaces:** calculate_age, categorize_age.

**Relevant existing tests:** `tests/testthat/test-categorize-dates.R`; `tests/testthat/test-classification-diagnostics.R`; `tests/testthat/test-release-correctness.R`.

**Documented purpose:** See linked help topic.

## `classify_age_scheme()`

**Role:** ordinary all-membership classifier. **Source:** [R/age-scheme-classify.R](../../../R/age-scheme-classify.R#L63). **Help:** [classify_age_scheme.Rd](../../../man/classify_age_scheme.Rd).

```r
function (ages, scheme, convert_units = c("age_to_group", "group_to_age",      "none"), allow_approx = FALSE)
```

**Accepted inputs:** Numeric/age/units or valid observed intervals; unit-bearing validated age_scheme; present ages finite and nonnegative.

**Return contract:** Base data frame: observation, scheme_id, group_index, label, status, group; every membership plus one missing/unmatched placeholder.

**Implementation dependencies:** `scheme_intervals`, `age_abort`, `new_age_interval`, `age_cat_iv_age_unit`, `age_cat_iv_align_units`, `age_classification_domain`, `age_interval_locations`, `age` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `all.members`:

```text
Class data.frame; structure(list(observation = 1:3, scheme_id = c("audit", "audit", 
"audit"), group_index = c(1L, 2L, NA), label = c("Young", "Older", 
NA), status = c("matched", "matched", "missing"), group = structure(list(
    start = c(0, 5, NA), end = c(5, Inf, NA)), symbols = list(
    below = "0-", sep = "-", above = "+"), unit = "year", class = c("age_interval", 
"ivs_iv", "vctrs_rcrd", "vctrs_vctr"), group_names = c("Young", 
"Older", NA))), row.names = c(NA, -3L), class = "data.frame")
```

**Review and disposition:** Retain separately. Output has variable rows per observation and preserves original category indices, unlike sorted single-assignment selection. Shared matching already avoids competing algorithms. A future common classify generic requires a use case beyond renaming.

**Related interfaces:** categorize_age, scheme_intervals.

**Relevant existing tests:** `tests/testthat/test-age-group-migration.R`; `tests/testthat/test-age-scheme-classify.R`; `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-age-scheme-duplicates.R`; `tests/testthat/test-age-scheme-factor-units.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-calendar-conversion.R`; `tests/testthat/test-classification-diagnostics.R`; `tests/testthat/test-dimensional-validation.R`; `tests/testthat/test-floating-point-boundaries.R`; `tests/testthat/test-options.R`.

**Documented purpose:** See linked help topic.

## `compare_age_intervals()`

**Role:** ordinary operation dispatcher. **Source:** [R/age-interval-compare.R](../../../R/age-interval-compare.R#L55). **Help:** [compare_age_intervals.Rd](../../../man/compare_age_intervals.Rd).

```r
function (x, y = NULL, operation = c("crosswalk", "membership",      "ordering", "age_gap", "intersection", "union", "difference",      "width"), membership = c("definite", "possible"), keep_empty = FALSE,      ambiguous = get_option("agecraft.compare.ambiguous", "allow",          c("allow", "warn", "error")))
```

**Accepted inputs:** age_interval x and (except width) y with matching units; operation and membership policies.

**Return contract:** Pairwise data frame for crosswalk/membership/ordering/age_gap; interval vector for set operations; numeric or units widths.

**Implementation dependencies:** `is_age_interval`, `age_abort`, `age_interval_common_unit`, `new_age_interval`, `age_warn` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `compare.names`:

```text
Class data.frame; structure(list(x_id = 1:2, y_id = 1:2, x_label = c("0-4", "5+"
), y_label = c("0-4", "5+"), status = c("overlap", "overlap"), 
    intersection = structure(list(start = c(0, 5), end = c(5, 
    Inf)), symbols = list(below = "0-", sep = "-", above = "+"), unit = "year", class = c("age_interval", 
    "ivs_iv", "vctrs_rcrd", "vctrs_vctr"))), row.names = c(NA, 
-2L), class = "data.frame")
```

**Review and disposition:** Retain for frozen release. Its broad return family is discoverability cost, but splitting into eight exports does not simplify ordinary use. Prefer existing ivs set operations for coverage and iv_start/iv_end for endpoints. Do not replace definite containment or possible overlap with point comparisons. Custom names are ignored in x_label/y_label; improve separately.

**Related interfaces:** has_overlaps, ivs set operations.

**Relevant existing tests:** `tests/testthat/test-age-interval-compare.R`; `tests/testthat/test-options.R`; `tests/testthat/test-release-validation.R`.

**Documented purpose:** See linked help topic.

## `get_age_scheme()`

**Role:** registry factory. **Source:** [R/age-scheme-registry.R](../../../R/age-scheme-registry.R#L40). **Help:** [age_scheme_registry.Rd](../../../man/age_scheme_registry.Rd).

```r
function (id)
```

**Accepted inputs:** Exact scalar registry ID from list_age_schemes.

**Return contract:** Fresh validated year-based age_scheme using packaged legacy cuts.

**Implementation dependencies:** `age_scheme_registry_info`, `age_abort`, `age_interval`, `age_scheme` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `get.scheme`:

```text
Class age_scheme; structure(list(intervals = structure(list(start = c(0, 5, 10, 
15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70), end = c(5, 10, 
15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, Inf)), symbols = list(
    below = "0-", sep = "-", above = "+"), unit = "year", class = c("age_interval", 
"ivs_iv", "vctrs_rcrd", "vctrs_vctr"), group_names = c("0-4", 
"5-9", "10-14", "15-19", "20-24", "25-29", "30-34", "35-39", 
"40-44", "45-49", "50-54", "55-59", "60-64", "65-69", "70+")), 
    id = "legacy_yr_5", name = "Legacy five-year reporting bands", 
    type = "partition", domain = c(0, Inf), complete = TRUE, 
    purpose = "General five-year reporting band
```

**Review and disposition:** Retain. Retrieval differs from construction, optional import, and registry discovery. Preserve explicit year units and unverified source claims. A universal import/get with provider guessing would complicate validation and reproducibility.

**Related interfaces:** list_age_schemes, age_interval_presets.

**Relevant existing tests:** `tests/testthat/test-age-scheme-inspection.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-registry.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-mudnester.R`.

**Documented purpose:** See linked help topic.

## `group_intervals()`

**Role:** validated accessor. **Source:** [R/age-group.R](../../../R/age-group.R#L113). **Help:** [age_group.Rd](../../../man/age_group.Rd).

```r
function (x)
```

**Accepted inputs:** Valid age_group assignments.

**Return contract:** age_interval vector per level, including unused levels; not per observation.

**Implementation dependencies:** `validate_age_group` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `factor.inherit.unit`:

```text
Class age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr; structure(list(start = 0, end = 5), symbols = list(below = "0-", 
    sep = "-", above = "+"), unit = "day", class = c("age_interval", 
"ivs_iv", "vctrs_rcrd", "vctrs_vctr"))
```

**Review and disposition:** Retain for frozen release. Strongest future consolidation candidate with scheme_intervals: one generic for category definitions with methods for groups and schemes. Preserve both existing names as forwarding interfaces. Do not make it return matched observation intervals or original ages.

**Related interfaces:** scheme_intervals, levels, categorize_age.

**Relevant existing tests:** `tests/testthat/test-age-group-migration.R`; `tests/testthat/test-age-group.R`; `tests/testthat/test-age-interval-breaks.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-release-api.R`.

**Documented purpose:** See linked help topic.

## `has_overlaps()`

**Role:** package S3 generic. **Source:** [R/age-interval-overlaps.R](../../../R/age-interval-overlaps.R#L25). **Help:** [has_overlaps.Rd](../../../man/has_overlaps.Rd).

```r
function (x, ...)
```

**Accepted inputs:** age_interval or age_scheme; supplied methods require empty dots.

**Return contract:** Single nonmissing logical; missing intervals ignored; adjacency is not overlap.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `overlaps`:

```text
Class logical; FALSE
```

**Review and disposition:** Retain. This is a successful consistent interface over two classes. ivs relation/count functions have richer output and self-match considerations, so they are not drop-in replacements. Future age_group method is reasonable only for definition overlap, not repeated assignments.

**Related interfaces:** summary, scheme_intervals.

**Relevant existing tests:** `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-has-overlaps.R`; `tests/testthat/test-scheme-warnings.R`.

**Documented purpose:** See linked help topic.

## `import_mudnester_scheme()`

**Role:** optional integration factory. **Source:** [R/age-scheme-mudnester.R](../../../R/age-scheme-mudnester.R#L47). **Help:** [import_mudnester_scheme.Rd](../../../man/import_mudnester_scheme.Rd).

```r
function (id)
```

**Accepted inputs:** Exact scalar upstream mudnester identifier; optional installed package and validated catalogue schema.

**Return contract:** Validated unverified age_scheme, with applicability/issue warnings.

**Implementation dependencies:** `age_abort`, `mudnester_snapshot`, `mudnester_convert_row` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `import`:

```text
Error: Install the optional package with install.packages("mudnester") to
import its catalogue.
```

**Review and disposition:** Retain explicit provider interface. Import is not ordinary registry lookup. Preserve version/provenance caveats and make installation error actionable. Live import unavailable locally; fixture-based tests cover conversion. No new dependency needed.

**Related interfaces:** mudnester_catalogue, get_age_scheme.

**Relevant existing tests:** `tests/testthat/test-mudnester.R`.

**Documented purpose:** See linked help topic.

## `is_age()`

**Role:** predicate. **Source:** [R/age-class.R](../../../R/age-class.R#L136). **Help:** [age.Rd](../../../man/age.Rd).

```r
function (x)
```

**Accepted inputs:** Any R object.

**Return contract:** One logical, checking inheritance only.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `predicates`:

```text
Class logical; c(TRUE, TRUE, TRUE, TRUE)
```

**Review and disposition:** Retain. Do not strengthen silently into full validation; forged or manually corrupted objects can pass. Consistent is_* names are already idiomatic.

**Related interfaces:** age, as_age.

**Relevant existing tests:** `tests/testthat/test-age-class.R`.

**Documented purpose:** See linked help topic.

## `is_age_group()`

**Role:** predicate. **Source:** [R/age-group.R](../../../R/age-group.R#L106). **Help:** [age_group.Rd](../../../man/age_group.Rd).

```r
function (x)
```

**Accepted inputs:** Any R object.

**Return contract:** Logical scalar: age_group tag plus integer ordered representation, excluding ivs_iv.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `predicates`:

```text
Class logical; c(TRUE, TRUE, TRUE, TRUE)
```

**Review and disposition:** Retain. Its extra representation checks are necessary because the name formerly meant an interval record. It still does not fully validate category definitions; do not treat it as a validator.

**Related interfaces:** age_group, group_intervals.

**Relevant existing tests:** `tests/testthat/test-age-group-migration.R`.

**Documented purpose:** See linked help topic.

## `is_age_interval()`

**Role:** predicate. **Source:** [R/age-interval-class.R](../../../R/age-interval-class.R#L127). **Help:** [as_age_interval.Rd](../../../man/as_age_interval.Rd).

```r
function (x)
```

**Accepted inputs:** Any R object.

**Return contract:** One logical checking age_interval inheritance.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `predicates`:

```text
Class logical; c(TRUE, TRUE, TRUE, TRUE)
```

**Review and disposition:** Retain. Structural validation remains private; the predicate does not prove endpoint/metadata validity. Keep migration guidance separate from ordinary class identification.

**Related interfaces:** age_interval, as_age_interval.

**Relevant existing tests:** `tests/testthat/test-age-group-migration.R`; `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-scheme-class.R`; `tests/testthat/test-vector-metadata.R`.

**Documented purpose:** See linked help topic.

## `is_age_scheme()`

**Role:** predicate. **Source:** [R/age-scheme-class.R](../../../R/age-scheme-class.R#L185). **Help:** [age_scheme.Rd](../../../man/age_scheme.Rd).

```r
function (x)
```

**Accepted inputs:** Any R object.

**Return contract:** One logical checking age_scheme inheritance.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `predicates`:

```text
Class logical; c(TRUE, TRUE, TRUE, TRUE)
```

**Review and disposition:** Retain. Pair with validate_age_scheme when accepting persisted or externally supplied definitions. Do not imply that an inheritance check verifies source authority.

**Related interfaces:** age_scheme, validate_age_scheme.

**Relevant existing tests:** `tests/testthat/test-age-scheme-class.R`.

**Documented purpose:** See linked help topic.

## `list_age_schemes()`

**Role:** registry discovery. **Source:** [R/age-scheme-registry.R](../../../R/age-scheme-registry.R#L28). **Help:** [age_scheme_registry.Rd](../../../man/age_scheme_registry.Rd).

```r
function ()
```

**Accepted inputs:** No arguments.

**Return contract:** Eight-row base data frame of registry identity, type, unit, source/version/purpose/reference.

**Implementation dependencies:** `age_scheme_registry_info` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `list.scheme`:

```text
Class data.frame; structure(list(id = c("legacy_ili", "legacy_imm", "legacy_yr_5", 
"legacy_yr_10", "legacy_spec", "legacy_annual", "legacy_school", 
"legacy_covid"), name = c("Legacy influenza-like-illness bands", 
"Legacy immunization bands", "Legacy five-year reporting bands", 
"Legacy ten-year reporting bands", "Legacy special reporting bands", 
"Legacy annual-report bands", "Legacy school reporting bands", 
"Legacy COVID-19 reporting bands"), preset = c("ILI", "IMM", 
"Yr.5", "Yr.10", "Spec", "Annual", "School", "Covid"), type = c("partition", 
"partition", "partition", "partition", "partition", "partition", 
"partition", "partition"), unit = c("year", "y
```

**Review and disposition:** Retain. Listing must not instantiate every object or trigger applicability warnings. Keep registry version/package snapshot distinction explicit; avoid implying version is an independently verified external edition.

**Related interfaces:** get_age_scheme, mudnester_catalogue.

**Relevant existing tests:** `tests/testthat/test-age-scheme-inspection.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-registry.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-mudnester.R`.

**Documented purpose:** See linked help topic.

## `mudnester_catalogue()`

**Role:** optional integration discovery. **Source:** [R/age-scheme-mudnester.R](../../../R/age-scheme-mudnester.R#L62). **Help:** [import_mudnester_scheme.Rd](../../../man/import_mudnester_scheme.Rd).

```r
function ()
```

**Accepted inputs:** No arguments; optional installed mudnester.

**Return contract:** Companion base data frame with upstream definitions, package snapshot and issue diagnostics.

**Implementation dependencies:** `mudnester_snapshot`, `mudnester_companion` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `catalogue`:

```text
Error: Install the optional package with install.packages("mudnester") to
import its catalogue.
```

**Review and disposition:** Retain beside importer. It is not redundant with built-in registry listing; source fields and diagnostics differ. Do not normalize away upstream problems or claim external validity. Live contents not checked without optional package.

**Related interfaces:** import_mudnester_scheme, list_age_schemes.

**Relevant existing tests:** `tests/testthat/test-mudnester.R`.

**Documented purpose:** See linked help topic.

## `scheme_intervals()`

**Role:** validated accessor. **Source:** [R/age-scheme-class.R](../../../R/age-scheme-class.R#L189). **Help:** [age_scheme.Rd](../../../man/age_scheme.Rd).

```r
function (x)
```

**Accepted inputs:** Valid age_scheme.

**Return contract:** Its named unit-bearing age_interval category definitions.

**Implementation dependencies:** `validate_age_scheme` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `get.scheme`:

```text
Class age_scheme; structure(list(intervals = structure(list(start = c(0, 5, 10, 
15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70), end = c(5, 10, 
15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, Inf)), symbols = list(
    below = "0-", sep = "-", above = "+"), unit = "year", class = c("age_interval", 
"ivs_iv", "vctrs_rcrd", "vctrs_vctr"), group_names = c("0-4", 
"5-9", "10-14", "15-19", "20-24", "25-29", "30-34", "35-39", 
"40-44", "45-49", "50-54", "55-59", "60-64", "65-69", "70+")), 
    id = "legacy_yr_5", name = "Legacy five-year reporting bands", 
    type = "partition", domain = c(0, Inf), complete = TRUE, 
    purpose = "General five-year reporting band
```

**Review and disposition:** Retain for release, with future forwarding to one shared definition accessor. Current validation protects users from corrupted persisted fields. An as_age_interval.age_scheme coercion would imply representation conversion and could encourage losing provenance; an accessor states intent more clearly.

**Related interfaces:** group_intervals, validate_age_scheme.

**Relevant existing tests:** `tests/testthat/test-age-interval-naming.R`; `tests/testthat/test-age-scheme-class.R`; `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-age-scheme-registry.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-mudnester.R`.

**Documented purpose:** See linked help topic.

## `valid_age_interval_symbol()`

**Role:** compatibility symbol checker. **Source:** [R/age-interval-class.R](../../../R/age-interval-class.R#L185). **Help:** [valid_age_interval_symbol.Rd](../../../man/valid_age_interval_symbol.Rd).

```r
function (x)
```

**Accepted inputs:** Character labels.

**Return contract:** Logical scalar; FALSE carries problems and locations; empty TRUE.

**Implementation dependencies:** No direct package-defined helper call; inheritance predicate or external operations. Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `symbols`:

```text
Class logical; structure(FALSE, problems = NA_character_, locations = 2L)
```

**Review and disposition:** Retain but keep out of the primary workflow. It checks recognizable symbols, not complete syntax, order or bounds. Parsing is the real validation path. Avoid replacing it with a full interval validator under the same name.

**Related interfaces:** as_age_interval.

**Relevant existing tests:** `tests/testthat/test-age-interval.R`.

**Documented purpose:** See linked help topic.

## `validate_age_scheme()`

**Role:** validator. **Source:** [R/age-scheme-class.R](../../../R/age-scheme-class.R#L196). **Help:** [age_scheme.Rd](../../../man/age_scheme.Rd).

```r
function (x)
```

**Accepted inputs:** Candidate age_scheme including legacy supported schema.

**Return contract:** Original object invisibly, or error; computes assessment without repairing input.

**Implementation dependencies:** `age_scheme_assess` Consult the method inventory for dispatched implementations.

**Observed behavior:** Probe `validate`:

```text
Class age_scheme; structure(list(intervals = structure(list(start = c(0, 5), end = c(5, 
Inf)), symbols = list(below = "0-", sep = "-", above = "+"), unit = "year", class = c("age_interval", 
"ivs_iv", "vctrs_rcrd", "vctrs_vctr"), group_names = c("Young", 
"Older")), id = "audit", name = "Audit", type = "partition", 
    domain = NULL, complete = TRUE, purpose = NULL, organization = NULL, 
    source = NULL, reference = NULL, version = NULL, verified = FALSE, 
    notes = NULL, derived_from = NULL), class = "age_scheme")
```

**Review and disposition:** Retain public validator: externally restored reusable definitions merit explicit validation. It differs from predicates and constructors. No suitable base validity generic for these S3 objects warrants a new class system or dependency.

**Related interfaces:** is_age_scheme, age_scheme.

**Relevant existing tests:** `tests/testthat/test-age-scheme-class.R`; `tests/testthat/test-age-scheme-coverage.R`; `tests/testthat/test-age-scheme-inferred-domain.R`; `tests/testthat/test-age-scheme-provenance.R`; `tests/testthat/test-age-scheme-structure.R`; `tests/testthat/test-scheme-warnings.R`.

**Documented purpose:** See linked help topic.
