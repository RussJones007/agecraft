# Migrating to development version 0.1.0.9018

This update simplifies construction and inspection while retaining the existing
age, interval, assignment and scheme representations. It includes intentional
pre-release API changes. It does not change calendar anniversaries, elapsed-time
calculations, stored fractional precision, unit-conversion consent, or exact
left-closed, right-open interval boundaries.

## Construct age values with `age()`

For numeric observations, name the unit:

```r
ages <- age(c(2.5, 5, 30, NA), unit = "year")
ages
as.numeric(ages)
```

The former positional call `age(values, "year")` must name `unit`. Supplying
`y` with numeric input is an error. `age()` also calculates ages from Date,
POSIXct and POSIXlt birth/reference pairs. Date input defaults to today when
`y` is omitted; date-time input defaults to the current instant. Supply the
reference explicitly for reproducible calculations.

```r
births <- as.Date(c("2020-02-29", "2000-01-01"))
reference <- as.Date("2025-02-28")
age(births, reference, unit = "year")
```

Use `as_age()` for existing age vectors and supported `units` conversions.
It does not calculate ages from dates. `calculate_age()` remains available,
including its completed-age `"numeric"` and `"units"` output formats.

## Construct assignments with `age_group()`

```r
bands <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
names(bands) <- c("Preschool", "School age", "Adult")
as.data.frame(bands)
age_group(ages, by = bands)
age_group(births, by = bands, reference_date = reference)
```

Numeric ages, `agecraft_age`, numeric `units`, and observed intervals reuse the
ordinary classification engine. Character/factor values match existing labels
exactly. Existing assignments require explicit label extraction or the original
ages before reconstruction; they are not silently reinterpreted.

Date and POSIXct methods require a named `reference_date`. They accept interval
or scheme definitions, not numeric cuts or widths, and infer the unit from the
definitions. Unitless definitions require an explicit `unit`. A supplied unit
must match the definitions. Optional `leap_day` and `multiple` retain their
existing meanings. Convert POSIXlt inputs to POSIXct for this constructor.

All `age_group()` methods return ordered-factor assignments and reject `output`
overrides. `intervals =` remains an alias for `by =`, and existing positional
definition calls remain supported. Use `categorize_age(..., output = "interval")`
or `categorize_age_from_dates(..., output = "interval")` for matched intervals;
those functions retain their supported factor-output workflows as well.

## Retrieve definitions and discover schemes

| Previous public call | Replacement |
| --- | --- |
| `age_intervals(x)` | `interval_definitions(x)` |
| `group_intervals(x)` | `interval_definitions(x)` |
| `scheme_intervals(x)` | `interval_definitions(x)` |
| `age_schemes()` | `list_age_schemes()` |

These old names have no aliases. `interval_definitions()` validates and returns
interval vectors, retrieves one definition per group level including unused
levels, or extracts a scheme's definitions. Names, units and display metadata
are retained; full scheme provenance stays with the original scheme.

`list_age_schemes()` returns the complete named list of scheme objects and
honors `agecraft.schemes_file`; `get_age_scheme(id)` retrieves one. A much older
development interface used `list_age_schemes()` for a metadata table; that is
not the current return contract.

`validate_age_scheme()` is internal. Construction, registry loading and
supported operations validate automatically. `is_age_scheme()` identifies the
class; it is not a full validation check. Use `interval_definitions(scheme)`
when you need validated definitions for inspection or further work.

## Set diagnostic policies explicitly

Both reversed and missing date pairs warn and produce missing results by
default. Each pair with either or both dates missing counts once. When both
problems occur, a single warning reports their counts on separate lines.

```r
# Strict settings for a validation session; save the old values to restore later.
previous <- options(
  agecraft.end_before_start = "error",
  agecraft.missing_dates = "error"
)
options(previous)
```

The settings are independent, and a configured error stops before returning a
result. Ordinary missing numeric ages are unaffected. `?agecraft_options`
documents all six options, including unmatched classification, ambiguous
comparisons, fractional display and registry selection. Display options leave
stored values unchanged; registry selection can change classification results.

## Find compatibility guidance and examples

The deprecated `calc_age()`, `age_cat()` and `age.cat()` wrappers remain exported
but no longer have standalone help topics. Their migration guidance appears in
the shared `calculate_age()` / `categorize_age()` topic.

The class help pages explain representation and operations. Constructor help
explains inputs and creation. All 26 help topics were audited to show small
inputs and results, including label/bound tables and assignments. The 10 guides
retain editable `.orig` sources and precomputed `.rmd` counterparts where
applicable. See [the example audit](help-example-audit.md) for topic coverage.

Objects already using the current class representations do not need rebuilding
solely because of these function-name changes. Older class-tag migrations are
separate; see [the class-prefix migration](s3_class_prefix_refactor.md).
