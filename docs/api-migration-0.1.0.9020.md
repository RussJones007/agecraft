# Classification migration for 0.1.0.9020

Both ordinary classification interfaces default to ten-unit bands beginning at
zero, with the final band `[80, Inf)` labeled "80 +". Definitions inherit the
observation unit; plain numeric ages remain unitless.

```r
categorize_age(ages)
age_group(ages)
categorize_age(ages, by = 5)
```

`categorize_age()` accepts only `ages` and `by`. Its second positional argument
is a definition, rather than the former `lower` argument. Name old arguments
before migrating positional calls. For customized bounds or display symbols,
construct definitions explicitly:

```r
bands <- age_interval(by = 5, lower = 0, upper = 85, above = " +")
categorize_age(ages, by = bands)
```

Replace `age_group(x, intervals = bands)` with `age_group(x, by = bands)`.
The alias is removed without a deprecation period before the first CRAN release.

For overlap selection or unit conversion controls use `age_group()`:

```r
age_group(ages, by = bands, multiple = "first")
age_group(ages, by = bands, convert_units = "none")
```

`allow_approx = TRUE` remains available on `age_group()` when an approximate
calendar conversion is deliberately chosen. Both ordinary interfaces return
ordered age groups. Replace ordinary `output = "interval"` calls with:

```r
grouped <- age_group(ages, by = bands)
matched <- interval_definitions(grouped)[as.integer(grouped)]
```

This retrieves matched boundaries and definition labels. Observation names are
retained on `grouped`; interval indexing uses definition names. Date classification
retains `categorize_age_from_dates(..., output = "interval")`.
Date group construction still requires `reference_date`; default unitless bands
also require an explicit `unit`. Existing label inputs match default labels
exactly or require explicit definitions for another set of categories.

Bare `age_interval(by = 10)` retains its constructor suffix "+". The classification
default and numeric shorthand use " +" to preserve existing factor levels.
For exact numeric/preconstructed equivalence, use `above = " +"` explicitly.
