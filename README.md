# agecraft <img src="man/figures/logo.png" alt="agecraft logo" align="right" height="140"/>

Age, age interval, age group and age scheme objects use the formal S3 classes
`agecraft_age`, `agecraft_interval`, `agecraft_group` and `agecraft_scheme`.
Construct them with `age()`, `age_interval()`, `age_group()` and `age_scheme()`;
identify them with the corresponding public `is_age*()` predicates. Saved objects
with earlier class tags require explicit reconstruction; see the
[class-prefix migration notes](docs/s3_class_prefix_refactor.md).

![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)

Calculate ages, keep their units and precision, and turn them into useful named categories. **agecraft** brings these common steps together for public health, education, population research, and other work with age data.

The package provides:

- Calendar-based fractional ages from birth and reference or event dates.
- An **`agecraft_age`** class that retains fractions while displaying completed whole units.
- An **`agecraft_interval`** class with explicit units, fractional interval boundaries, and optional category names.
- Classification into ordered factors for tables and analysis, or matched intervals when you need to retain the boundaries.
- Reusable `agecraft_scheme` definitions with provenance, overlap validation, and explicit all-membership output for overlapping classifications.
- Reusable group definitions, automatic reporting-unit selection, and interval comparisons such as crosswalks, membership, and coverage operations.

The `agecraft_age` and `agecraft_interval` vector classes use the [vctrs](https://vctrs.r-lib.org/) framework. Group intervals build on [ivs](https://davisvaughan.github.io/ivs/), and explicit unit conversions use [units](https://r-quantities.github.io/units/). Requires R 4.1.0 or later. The package is under active development; see [NEWS](NEWS.md) for API changes.

Use `help("agecraft-classes", package = "agecraft")` for an overview of the four
classes, or `help("age_group-class", package = "agecraft")` for category
assignments and their associated interval definitions.

For detailed object behavior, use `?agecraft_age`, `?agecraft_interval`,
`?agecraft_group`, `?agecraft_scheme`, or `?agecraft_mixed_scheme`. Constructor
help explains how to create each object and links to its class reference.

## Development version 0.1.0.9018

This development update makes `age()` and `age_group()` the ordinary entry
points for constructing age values and category assignments. Their S3 methods
accept supported observation types and reuse the existing calculation and
classification engines. `age_interval()` remains the explicit interval
constructor, and `age_scheme()` constructs reusable definitions with metadata.

This is a pre-release API update. Existing scripts may need these changes:

| Previous call | Current call or guidance |
| --- | --- |
| `age(values, "year")` | `age(values, unit = "year")` |
| `age_intervals(x)` | `interval_definitions(x)` |
| `group_intervals(x)` or `scheme_intervals(x)` | `interval_definitions(x)` |
| `age_schemes()` | `list_age_schemes()`; the result remains a named list |
| `validate_age_scheme(x)` | Validation is automatic during construction and supported operations; use `interval_definitions(x)` to inspect validated definitions |

Renamed and removed accessors have no compatibility aliases. The deprecated
`calc_age()`, `age_cat()` and `age.cat()` wrappers remain exported; their migration
guidance is on the shared calculation/classification help page. See the
[development migration guide](docs/api-migration-0.1.0.9018.md) for signatures,
date-method rules and diagnostic changes.

Missing dates warn by default, independently of reversed dates. Set
`options(agecraft.missing_dates = "error")` to stop on missing dates, or
`options(agecraft.end_before_start = "error")` to stop on reversed dates.
`?agecraft_options` covers all six options. Display and diagnostic settings
leave calculation formulas unchanged; selecting another scheme registry can
change classification definitions and results.

Age precision, `ivs`-backed interval storage, `[start, end)` boundaries and the
existing class representations are retained. See [NEWS](NEWS.md) and
[current development status](docs/CURRENT_STATE.md) for changes and validation.

## Start with dates, finish with named categories

``` r
library(agecraft)

visits <- data.frame(
  birth_date = as.Date(c("2024-01-01", "2023-01-01", "2020-01-01")),
  visit_date = rep(as.Date("2024-07-02"), 3)
)

# Keep fractional ages and their year unit; display completed whole years.
visits$age <- age(visits$birth_date, visits$visit_date, unit = "year")

# Include each lower bound and exclude each upper bound.
groups <- age_interval(by = c(0, 1, 3, 6), unit = "year")
names(groups) <- c("Infant", "Toddler", "Young child")

visits$category <- age_group(visits$age, by = groups)
visits
table(visits$category)
# Infant      Toddler  Young child
#      1            1            1
```

Names become the labels in the ordered factor and its frequency table. The example boundaries are illustrative; choose definitions that fit your analysis. An interval `[1, 3)` starts on the first birthday and ends just before the third. Its ordinary interval label is `1-2`.

Use `as.data.frame(groups)` to inspect numeric `start` and exclusive `end`
bounds alongside `unit` and assigned `label` columns:

```r
as.data.frame(groups)
```

When only categories are needed, classify directly from birth and reference
dates using those definitions:

```r
age_group(visits$birth_date, by = groups, reference_date = visits$visit_date)
```

Supply one common reference date or corresponding dates for each birth. Date
methods calculate fractional ages in the definition's unit before matching;
unitless intervals require an explicit `unit`. For matched intervals per date
pair, use `categorize_age_from_dates(..., output = "interval")`.

Endpoint tables preserve gaps, overlaps, missing intervals and original order.
Unnamed categories have NA labels. For a native interval vector column, create
the table first and then assign the vector; base `data.frame(interval = groups)`
expands endpoint columns.

## Installation and guides

From a local checkout:

``` r
# install.packages("devtools")
devtools::install(build_vignettes = TRUE)
```

For development in the repository, use `devtools::load_all()`.

| Guide | What it covers |
|:---|:---|
| [Getting started](vignettes/v01-getting-started.Rmd) | A beginner workflow: dates, output choices, supplied groups, names, and tables |
| [Understanding age](vignettes/v02-understanding-age.rmd) | Cultural counting conventions, measurement, data quality, and interpretation |
| [Understanding ages, intervals, groups, and schemes](vignettes/v03-classes.rmd) | The four main classes and how they work together |
| [Building an age-classification report](vignettes/v04-age-workflow.rmd) | Quick age calculation and grouping, followed by a documented analysis and frequency table of age groups |
| [Age calculations and arithmetic](vignettes/v05-age_math_examples.rmd) | Offsets, conversions, summaries, and comparisons |
| [Assigned age groups](vignettes/v06-age-groups.rmd) | Labels, retained definitions, subsetting, and compatible binding |
| [Choosing age groups](vignettes/v07-age_scheme_selection.rmd) | Analytical purpose, denominator compatibility, and reporting detail |
| [Reusable age schemes](vignettes/v08-age-schemes.rmd) | Coverage, diagnostics, date classification, provenance, and table workflows |
| [Comparing age intervals](vignettes/v09-age-range-comparisons.rmd) | Crosswalks, membership, ordering, age gaps, and interval coverage |
| [Benchmarks](vignettes/v10-benchmarks.rmd) | Calculation, classification, and interval-comparison performance |

After installing with vignettes, use `vignette("v01-getting-started", package = "agecraft")` or `vignette("v03-classes", package = "agecraft")`.

## Calculate ages and choose the return format

`calculate_age(start, end, unit)` accepts Date or POSIXct vectors. Supply a birth date for `start` and a reference or event date for `end`. A single date is reused across the other vector; otherwise the lengths must match. Omit `end` for the current date-time, or supply `Sys.Date()` for today's date explicitly.

Supported units are `"year"` (default), `"month"`, `"week"`, `"day"`, `"hour"`, `"minute"`, and `"second"`.

| `output` | Return value | Values stored |
|:---|:---|:---|
| `"age"` (default) | An `agecraft_age` vector with one explicit unit | Fractional ages; completed whole units displayed |
| `"numeric"` | Plain numeric values | Completed whole units, without unit metadata |
| `"units"` | A units-package vector | Completed whole units, preserving the previous return format |

``` r
x <- age(as.Date("2024-01-01"), as.Date("2024-07-02"))
x                            # displays 0, with year in the class header
as.numeric(x)                # 0.5: full fractional precision
as.integer(x)                # 0: completed whole units
format(x, fractional = TRUE) # display the fraction
as.character(x)             # completed-age labels without unit suffixes

calculate_age(as.Date("2024-01-01"), as.Date("2024-07-02"), output = "numeric")
# 0
```

`as.numeric(x)` on an age object retains its fractions. It is different from asking `calculate_age()` for `output = "numeric"`, which returns completed ages. Missing date pairs return `NA` and warn by default; set `options(agecraft.missing_dates = "error")` to stop instead. A pair with either or both dates missing counts once. Empty recyclable inputs return an empty vector. An end date before its start returns `NA` and triggers one warning per call with the affected count. Set `options(agecraft.end_before_start = "error")` to stop instead; the default is `"warn"`. When both kinds of date problem occur, one warning reports their counts on separate lines. See `?agecraft_options` for all session options, defaults, and examples of restoring settings.

Base `as.factor(x)` uses displayed age labels, so distinct fractional ages can
become one level when their completed ages agree. Use `factor(as.numeric(x))`
for stored numerical values, or `age_group()` for age-band assignments.
With `output = "interval"`, classification retains units inherited from the
observations when the supplied interval definitions have no unit.

Session defaults also control fractional display
(`agecraft.display.fractional = FALSE`), ambiguous comparison diagnostics
(`agecraft.compare.ambiguous = "allow"`), and unmatched classification diagnostics
(`agecraft.classify.unmatched = "warn"`). See `?agecraft_options` for
accepted settings. Explicit `fractional` and `ambiguous` arguments override
their session defaults.

### Calendar conventions

Fractional years are completed birthdays plus the fraction of civil days between the previous and next birthdays. In non-leap years, February 29 birthdays advance on March 1 by default. Use `leap_day = "feb28"` in `calculate_age()` to use February 28 instead. Fractional months use calendar month anniversaries, falling on the last day of shorter months. Anniversaries are anchored to the original birth date to avoid drift.

For POSIXct inputs, years and months use civil dates in the starting time zone and ignore time of day. Smaller units measure elapsed time: a day is 24 hours and a week is seven such days. Daylight-saving transitions can therefore yield fractional days. When `start` is Date, `end` is converted with `as.Date()`; when `start` is POSIXct, `end` must also be POSIXct.

## Work with age vectors and units

Use `age()` to assign a unit to plain numeric ages or calculate an age from
Date, POSIXct or POSIXlt values. Use `as_age()` to convert existing age or
supported time-units vectors; it also accepts plain numeric ages. Use `is_age()`
to identify the class.

``` r
age(c(2, 5, 27, 44), unit = "year")
age(as.Date("2000-02-29"), end = as.Date("2024-03-01"), unit = "year")
```

For numeric input, name `unit`; the second positional argument is the reference
date `end`. Omitting `end` uses today for Date input and the current instant for
date-time input. `age()` always returns an age vector. Use `calculate_age()`
when you need its alternate output formats. Existing age and units objects
belong in `as_age()`; dates belong in `age()`.

``` r
reported_ages <- age(c(0.5, 2.75, NA), unit = "year")
is_age(reported_ages)
units(reported_ages)
summary(reported_ages)

elapsed_days <- age(c(7, 10.5, 14), unit = "day")
as_age(elapsed_days, unit = "week")
```

Names, units, and fractional precision survive slicing, sorting, repetition, concatenation, and validated vctrs/dplyr data-frame binding. Combining or comparing age vectors requires matching units. Means, medians, extrema, and rounding retain the class. Numeric offsets use the age's unit; addition of two ages converts the right age to the left age's unit. Negative or infinite results are rejected. Age minus age, numeric minus age, multiplication, division, sums and general transformations remain unsupported.

``` r
age(25, unit = "year") + 1                 # 26 years
age(25, unit = "year") - 25                # zero years
age(2, unit = "week") + age(3.5, unit = "day")     # 2.5 weeks
age(3.5, unit = "day") + age(2, unit = "week")     # 17.5 days
# Calendar conversion still needs explicit approximation consent:
age(2, unit = "year") + as_age(age(6, unit = "month"), "year", allow_approx = TRUE)
```

Arithmetic preserves stored fractions and uses vctrs scalar recycling rules. Convert time-units objects with `as_age()` before using them in arithmetic.

Conversions between finer units and months/years require `allow_approx = TRUE`:

``` r
approximate_days <- as_age(reported_ages, unit = "day", allow_approx = TRUE)
as.numeric(approximate_days)
```

The fractional part is now a fraction of a day. Conversion uses the units package's factors, not the original birth and event dates. For exact elapsed days, calculate directly from those dates with `calculate_age(..., unit = "day")`.

## Define groups with boundaries, units, and names

`age_interval(by = cuts, unit = "year")` constructs adjacent right-open intervals from strictly increasing nonnegative cut points. Each consecutive pair defines one interval; no boundary is appended. Include a final `Inf` for an open-ended group. For equal-width intervals, use `age_interval(by = 5, upper = 85, unit = "year")`, which creates five-year bands and an open-ended 85+ band. The default limits are 0 and 80; the last generated cut point at or below `upper` starts the final band. Use `age_interval(start, end, unit)` for paired bounds, including gaps or overlaps. Fractional bounds are preserved without rounding; `[0, 0.077)` displays explicitly, while whole-number intervals retain completed-age labels such as `1-4` for `[1, 5)`. One unit applies to every interval in a group vector; `NULL` leaves the unit unspecified. Only upper bounds may be infinite. A scalar `end` is recycled to the length of `start`; starts are not recycled. Missing intervals require both bounds to be missing.

``` r
fine_groups <- age_interval(by = c(0, 0.077, 1, 3, 6), unit = "year")
names(fine_groups) <- c("Neonate", "Infant", "Toddler", "Young child")
fine_ages <- age(c(0.02, 0.5, 2, 4, NA), unit = "year")
age_group(fine_ages, by = fine_groups)
# Neonate Infant Toddler Young child <NA>
```

The `0.077`-year cutoff approximates 28 days. Use day-based ages and groups when an exact day boundary matters. Classification uses the stored fractional values, even when several ages display as `0` under a year header.

Use `as_age_interval()` for supported completed-age labels, factors of those labels, numeric cut points, or `ivs::iv()` intervals:

``` r
as_age_interval(c("< 5", "5-9", "10+"), unit = "year")
as_age_interval(c(0, 5, 10, Inf), unit = "year")
```

Numeric cuts define only consecutive intervals in both `as_age_interval()` and
`age_interval(by = cuts)`. A finite final cut is the exclusive upper bound;
include an explicit `Inf` to define an open-ended top category. Nonempty numeric
input needs at least two boundaries. Character `"18"` instead denotes the
completed-age interval `[18, 19)`.

### Supplied age scheme definitions

`list_age_schemes()` returns eleven published external classifications and
three Agecraft-defined classifications. Each has an identifier, concise display
name, purpose, provenance and source citation. EPA covers birth to <21 years;
the others cover nonnegative ages. Units are years, months or days. The Diaz
proposal uses an explicit 365-day year approximation; inspect normalization notes.

```r
schemes <- list_age_schemes()
names(schemes)
reporting_scheme <- get_age_scheme("cdc_ilinet_2025")
age_group(visits$age, by = reporting_scheme)
```

For IDE completion, assign the named registry list:

```r
schemes <- list_age_schemes()
schemes$epa_childhood_exposure_2005
```

The package ships `inst/extdata/age-schemes.rds`. Share a complete named list
with `saveRDS(schemes, path)` and select it with
`options(agecraft.schemes_file = "/shared/path/age-schemes.rds")`.
Set the option to NULL to use the bundled file. Discovery and lookup read the
selected file on each call; assigned local objects remain snapshots.

See the [built-in catalog](docs/age_scheme_catalog.md) for exact definitions,
analytical uses, primary references and verification details. Use a scheme whose
age boundaries match your reporting system and population denominators.

## Classification and interval analysis

Use a scalar width or a vector of cut points directly in `age_group()`.
For regular bands, the default lower and upper limits are 0 and 80, with an
open-ended final band. For instance:

```r
age_group(visits$age, by = 10)
age_group(visits$age, by = age_interval(by = 5, upper = 85))
age_group(visits$age, by = c(0, 5, 18, 65, Inf))
```

`age_group()` returns an `agecraft_group` ordered factor; `categorize_age()` returns the same class, with level-aligned `agecraft_interval` definitions available through `interval_definitions()`. Nonblank group names supply its labels; blank or missing names fall back to interval labels. Distinct intervals require unique resulting labels. Levels follow sorted interval order. Unmatched or missing observations return `NA`.

To keep one matched interval per observation, including repeats and missing assignments, index the retained definitions with the group codes:

``` r
assigned_intervals <- age_group(visits$age, by = groups)
matched <- interval_definitions(assigned_intervals)[as.integer(assigned_intervals)]
matched
names(matched)
```

Gaps and overlaps are allowed. Multiple matches raise an error by default; `multiple = "first"` or `"last"` selects a match in sorted interval order. Interval inputs must be completely contained in a group to match.

Groups with unspecified units inherit the age vector's unit for matching. Unitless numeric ages with explicitly unit-bearing groups are rejected. When specified units differ, `convert_units = "age_to_group"` (default) or `"group_to_age"` converts one side; `"none"` rejects conversion. Approximate conversions require `allow_approx = TRUE`.

`compare_age_intervals()` supports crosswalks, definite or possible membership, ordering, possible age-gap bounds, intersection, union, difference, and widths:

``` r
reporting_groups <- interval_definitions(reporting_scheme)
broad_groups <- age_interval(c(0, 18, 65), c(18, 65, Inf), unit = "year")
compare_age_intervals(broad_groups, operation = "width")
head(compare_age_intervals(reporting_groups, broad_groups, operation = "crosswalk"))
```

Comparison requires matching units. Widths use the interval's coordinate unit; they are not exact calendar-day durations. Crosswalks describe overlaps but cannot redistribute aggregate counts without additional information.

To determine whether already grouped counts can be combined into requested
age bands without splitting intervals, use `map_age_intervals()`:

``` r
mapping <- map_age_intervals(
  c("0-4", "5-9", "10-14", "15-19"),
  c("0-9", "10-17"),
  unit = "year"
)
mapping$mapping[, c("target_label", "source_indices", "status")]
```

The first target has a unique exact mapping; the second cannot be derived
without splitting the source band 15–19. The returned indices identify whole
source intervals, not statistical values. Ambiguous mappings are reported
without selecting contributors. Check that associated values are additive
and otherwise comparable before summing them.

For group vectors, slicing, sorting, concatenation, and casts preserve names and units. Combining groups requires matching units, including whether a unit is specified. Interval set operations can merge or split groups, so they discard category names. Explicit casting to a bare ivs interval discards age metadata.

## Select a reporting unit automatically

`age_auto_unit()` returns a **named numeric vector of completed ages**. Its names identify the selected unit, rather than participants or categories. It does not return the fractional `agecraft_age` class.

``` r
birth <- as.Date("2024-01-01")
events <- birth + c(6, 7, 28, 31, 366, NA)
age_auto_unit(birth, events, allowed_units = c("day", "week", "month", "year"))
```

By default, allowed units are day/month/year: ages through 30 days remain in days, then completed years are preferred, followed by completed months, otherwise days. Include `"week"` to select completed years, then calendar months, then weeks, then days. Omit `"month"` for day/week/year reporting. `"day"` is required. Missing ages have blank unit names; automatic hours are unsupported.

## Construct regular age bands

Regular five-year, ten-year or other bands need no additional preset:

```r
bands <- age_interval(by = 5, upper = 85, unit = "year")
names(bands) <- as.character(bands)
my_scheme <- age_scheme(bands, "my_five_year", "My five-year bands",
                        domain = c(0, Inf))
```

Choose the terminal open-ended group explicitly for your analysis.

## Development

For ordinary changes, run the tests relevant to the change. At a version
increment, regenerate documentation and run the complete suite and package check:

``` r
devtools::document()
devtools::test()
devtools::check()
```

`Rscript scripts/build.r` precomputes guides, regenerates documentation, checks
the package, and builds source and binary archives. Version changes and
installation are separate steps; see the [release roadmap](docs/release_plan.md).
Optional reference-site generation uses `pkgdown::build_site()`. GitHub CI is
configured for Linux, macOS, and Windows.

## Reusable age schemes

New schemes inherit from `agecraft_scheme` and `agecraft_interval_scheme`.
The parent supports shared citation, overlap inspection and validated replacement.
Use `is_age_scheme()` to identify them; older saved schemes remain supported.


Wrap named, unit-bearing groups in `age_scheme()` to document a classification with purpose and provenance. `allow_overlap = FALSE` (the default) rejects overlaps; TRUE permits them. Neither setting requires complete coverage. By default, the domain is inferred from the interval span and completeness is calculated. Supply an explicit domain to assess intended coverage beyond that span. `summary(scheme)` reports effective bounds, `domain_inferred`, gaps, and calculated `complete`. Use `stopifnot(isTRUE(summary(scheme)$complete))` when your workflow requires full coverage.

``` r
cdc_ilinet_2025 <- get_age_scheme("cdc_ilinet_2025")
ages <- age(c(2, 15, 40, 70, NA), unit = "year")
age_group(ages, by = cdc_ilinet_2025)
classify_age_scheme(ages, cdc_ilinet_2025)
format(cdc_ilinet_2025)
interval_definitions(cdc_ilinet_2025)
units(cdc_ilinet_2025)
```

`list_age_schemes()` returns a named list of fourteen documented classifications. Unit-bearing schemes require unit-bearing ages. External definitions record the checked source edition; Agecraft-defined classifications make no external authority claim. For user-defined partitions and overlapping classifications, see the [age-schemes guide](vignettes/v08-age-schemes.rmd).

Unit-bearing observations must use a supported simple time unit (second, minute, hour, day, week, month or year, including supported aliases). `as_age()` and classification functions reject compound, squared, inverse, dimensionless and non-time quantities before conversion or matching. For plain numeric ages with a known unit, use `age(x, unit = "year")` (or the appropriate supported unit).

Scheme construction, classification and inspection validate the complete stored interval representation, including display symbols, units, category names and boundaries. Malformed metadata errors without default substitution; valid custom display symbols remain supported. Structural validity does not verify external source authority or provenance.

Ordinary edits to local scheme copies now track minimal derivative ancestry. For example, `names(modified$intervals)[1] <- "Revised category"` creates a local `_derived` identity, clears verification, and retains original identity/source metadata in `derived_from`. Changing the descriptive title does not create a derivative. See the age-schemes guide for batch edits and tracking limits.

### Optional external catalogue

With `mudnester` installed, `import_mudnester_scheme("abs_5yr")` imports a validated, unverified scheme; `mudnester_catalogue()` exposes upstream provenance, package snapshot version and known issues. Imports warn about applicability and preserve numeric boundaries and labels faithfully. Imported classifications are separate from the built-in catalog. See the age-schemes vignette for caveats.

## Age-category assignments

`age_group(x, by)` constructs an `agecraft_group` ordered factor with readable
labels and retained interval definitions. Numeric ages, unit-bearing ages, and
observed age intervals are classified using `by`. Character and factor inputs
are treated as labels already assigned to observations and matched to named
definitions. `categorize_age()` remains available for classification and also
returns this class.

``` r
groups <- age_interval(by = c(0, 5, 10, Inf), sep = " to ")
categories <- age_group(c(2, 7, NA), by = groups)
interval_definitions(categories)
interval_definitions(droplevels(categories[1]))

names(groups) <- c("Young", "School age", "Older")
age_group(c("School age", "Young", NA), by = groups)
age_group(c(2, 7, NA), by = age_interval(by = 5, upper = 85))
```

When you have Date or POSIXct birth dates, supply an explicit reference date:

```r
births <- as.Date(c("2020-02-29", "2000-01-01"))
year_groups <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
age_group(births, by = year_groups, reference_date = as.Date("2025-02-28"))
```

Date methods use the definition's unit and the existing calendar or elapsed-time
rules. They require an interval vector or scheme, rather than numeric cuts or
widths. A unitless definition requires an explicit `unit`. For matched intervals
from dates, use `categorize_age_from_dates(..., output = "interval")`.

For age inputs, `by` also accepts numeric cut points or an `agecraft_scheme`.
For label inputs, supply interval definitions or a scheme; labels must match
exactly. Both `age_group()` and `categorize_age()` default to ten-unit bands.
`age_group()` always returns assignments and accepts matching and conversion
controls. To retrieve matched intervals, use
`interval_definitions(groups)[as.integer(groups)]`.

Subsetting retains unused categories. Combining requires matching definitions, labels and units. Use `vctrs::vec_rbind()` for binding with metadata validation, and `generics::as.factor()` for an ordinary factor. Base coercers retain factor subclasses, while base data-frame binding may discard their metadata. See the [age-groups guide](vignettes/v06-age-groups.rmd) for the full contracts.

Direct data.table binding can also strip category definitions or copy a unit
attribute without validating mixed units. Raw interval record vectors are not
supported as native data.table columns in the tested workflow; use ordinary
start/end/unit columns and keep the original intervals or scheme separately.
Use vctrs/dplyr binding when validating Agecraft vector metadata matters.

### Interval naming transition

Use `age_interval()` to define age ranges and `agecraft_group` for assigned categories. Schemes and categories expose definitions through `interval_definitions()`. See the class guides for constructors and retained definitions.

The name `age_group` formerly described interval records. Old saved objects need reconstruction before use; `is_age_group()` identifies ordered-factor assignments, and explicit reconstruction is required for legacy records. See the [class reconstruction guide](docs/age_class_naming_migration.md).

## Citation, license, and contributions

Use `citation("agecraft")` for a citation generated from the installed package's
version and author metadata. There is no separate software paper for this
release. Cite a scheme's original source separately; `toBibtex(scheme)` exports
its recorded provenance without independently verifying it.

agecraft uses the MIT license; see [LICENSE](LICENSE). For bug reports and
contributions, see [CONTRIBUTING.md](CONTRIBUTING.md) and the
[issue tracker](https://github.com/RussJones007/agecraft/issues).

### Mixed-unit duration schemes

Use `mixed_age_scheme()` when band endpoints are expressed in different units.
For contiguous bands, supply named cuts such as
`mixed_age_scheme(by = c(day = 0, day = 28, month = 6, year = Inf),
id = "infant", name = "Illustrative infant groups")`.
Names identify boundary units; optional `labels` supplies category names.
Automatic completed-age labels describe the unchanged right-open intervals.
Use explicit `bands` data frames for gaps, overlaps or independent endpoints.
It preserves source units and saves a fixed-duration conversion policy, while
classifying on normalized day intervals. Month and year durations are approximate;
they do not represent calendar anniversaries. Birth dates need not be retained.
See `?mixed_age_scheme` for construction and examples. Existing `age_scheme()`
conversion safeguards are unchanged.

Mixed-unit schemes passed to `map_age_intervals()` supply their stored day
intervals. Mapping does not convert units or reconcile saved duration policies;
check policy compatibility separately before aggregating values.
