> Current formal S3 identifiers (2026-12-12): `agecraft_age`,
> `agecraft_interval`, `agecraft_group`, `agecraft_scheme`. Constructors and
> predicates retain their public names. See [the naming policy](API_POLICY.md)
> and [implementation report](s3_class_prefix_refactor.md).

# `agecraft_interval` architecture and behavioral contract

## Shared inspection — 2026-12-11

age_intervals(x) validates then returns the input interval vector unchanged.
units(x) returns symbolic coordinate units or NULL; unrecognized labels remain
unvalidated symbols. summary(x) returns a list of counts, Min/Max/Unique_n, unit,
overlaps, internal gaps and open-ended status. Gaps are relative to the enclosing
present span, never an inferred population domain. Empty/all-missing inputs have
NA extrema and no internal gaps. This replaces the old numeric summary only for
age_interval. Bare ivs inspection uses dependency/base behavior; use format()
for bare interval display.



**Package:** `agecraft`\
**Status:** Interval contract after phase two on `refactor/age-class-names`, reviewed 2026-11-12. The former interval class name was `agecraft_group`.\
**Primary sources:** `R/age-interval-class.R`, `R/age-interval-coerce.R`, `R/age-interval-classify.R`, `R/age-interval-print.R`, `R/age-interval-compare.R`, `R/Age_calculation.r`, `API_POLICY.md`, and `CURRENT_STATE.md`.

## 1. Purpose and position in the architecture

`agecraft_interval` is Agecraft's existing **S3 vector class for age intervals**. It is an S3 subclass of `ivs_iv` and participates in `vctrs` operations. Classification accepts supported `units` objects and performs explicit unit conversion. It represents one or more age ranges with numeric boundaries, an optional common age unit, display symbols, and optional names for individual groups.

It is **not** an age-classification scheme: it does not, by itself, assert a source, reporting purpose, publication date, partition status, or completeness of coverage. The implemented `agecraft_scheme` **contains** an `agecraft_interval` vector and supplies that higher-level information, without subclassing or replacing `agecraft_interval`.

``` text
agecraft_scheme  [implemented: scheme identity, provenance, constraints]
    └── agecraft_interval  [implemented: interval vector, names, units]
            └── ivs interval representation + vctrs methods
```

## 2. Interval model and invariants

Intervals are **left-closed, right-open**: `[start, end)`. For completed whole-year ages, `[1, 5)` corresponds to ages 1–4; `[85, Inf)` means 85 and older. The stored bounds, not the printed labels, determine membership.

The validated constructor enforces:

- Numeric double endpoints; finite endpoints are nonnegative.
- Only an upper endpoint may be `Inf`.
- Each present interval has `start < end`.
- Missing intervals have **both** endpoints missing; a single missing endpoint is invalid.
- Fractional bounds are preserved, not rounded.
- The upper endpoint is exclusive, including for fractional ages.
- Intervals in a vector may have **gaps or overlaps**; neither completeness nor exclusivity is intrinsic to the class.
- An optional `unit` applies to the **whole vector**, not separately to each interval.

These invariants are implemented by internal `new_age_interval()`, which delegates interval construction to `ivs::new_iv(..., class = "age_interval", ...)`.

### Stored-object structural validation

The private `validate_age_interval()` checks the actual stored interval record:
the core S3 class hierarchy, start/end field layout, equal-length double endpoint
vectors, and optional character `group_names` of the correct length. It then
reuses `new_age_interval()` with the object's actual `symbols` and `unit` attributes
for boundary, missing-pair, scalar-unit and display-symbol validation. Validation
does not coerce fields, recycle endpoints, supply defaults or repair metadata.

Display metadata must contain three scalar nonmissing strings named `below`,
`sep` and `above`. Custom strings, including empty strings, and any ordering of
these named entries remain valid. General intervals may be empty, unitless,
missing, or have optional blank/missing names. Schemes apply their additional
nonempty, supported-unit, unique nonblank category and coverage policies after
this structural check. Unrelated user attributes do not become required metadata.
Restoration continues to use the same constructor checks. Structural validation
does not independently verify provenance or source authority.

## 3. Construction and conversion

### Construction from cut points

Use `age_interval(by = cuts, unit = "year")` for adjacent bands. Cut points
must be an unclassed numeric vector with at least two strictly increasing,
nonnegative, nonmissing values; only the final value may be `Inf`. Each
consecutive pair defines one interval, so `n` boundaries produce `n - 1`
intervals. A finite last boundary remains exclusive; no boundary is appended.
Names on cut points are ignored. `by = NULL` uses the paired-bound form.
Non-NULL `by` cannot be combined with explicitly supplied `start` or `end`.

```r
groups <- age_interval(by = c(0, 1, 5, 18, 65, Inf), unit = "year")
```

These cut-point semantics agree with `categorize_age(..., by = cuts)` for
vectors of at least two cuts. Numeric coercion uses the same consecutive-boundary rule.

### Construction from a regular width

A single positive finite `by` generates regular bands using
`seq(lower, upper, by = by)`, with defaults `lower = 0` and `upper = 80`.
The last generated cut point starts an open-ended band; `upper` is an
upper limit, not necessarily a cut point. For example, `by = 5, upper = 72`
ends at 70+; use explicit cut points to set an exact terminal boundary.

```r
groups <- age_interval(by = 5, upper = 85, unit = "year")
```

This uses the same regular-boundary generation as `categorize_age()`.

### Direct construction from paired bounds

The public `age_interval(start, end, unit = NULL, below = "0-", sep = "-", above = "+")` constructor accepts paired bounds. A scalar `end` may be recycled to the number of starts.

``` r
library(agecraft)

groups <- age_interval(
  start = c(0, 1, 5, 18, 65),
  end   = c(1, 5, 18, 65, Inf),
  unit  = "year"
)
names(groups) <- c("Under 1", "1–4", "5–17", "18–64", "65+")
```

### `as_age_interval()` conversion

The existing S3 coercion interface accepts character/factor age labels, numeric cut points, existing `agecraft_interval` values, and bare `ivs` intervals. Numeric cut points must be strictly increasing, nonnegative, and nonmissing. For example, `as_age_interval(c(0, 5, 10, Inf), unit = "year")` produces `[0,5)`, `[5,10)`, and `[10,Inf)`.

**Explicit boundaries:** Numeric conversion uses consecutive pairs only; no final
one-unit interval is appended. Nonempty input requires at least two boundaries.
Supply `Inf` explicitly for an open-ended top band.

Legacy character strings such as `"<5"`, `"1-4"`, `"85+"`, `"14"`, `"all"`, and `"total"` express completed whole ages. A single age such as `"14"` maps to `[14,15)`. Character parsing is **not** a general parser for fractional interval notation; use numeric bounds or interval conversion for fractional definitions.

## 4. Units and conversions

Supported normalized unit names in the implementation include `second`, `minute`, `hour`, `day`, `week`, `month`, and `year`, with common aliases normalized by `normalize_age_unit()`.

- An `agecraft_interval` may be unitless (`unit = NULL`), but that is not the same as a verified year-based definition.
- Combining or casting `agecraft_interval` vectors requires matching normalized units, including matching presence/absence of units. Conversion must be explicit.
- When classifying an age vector, **unitless groups inherit the input ages' unit** for that operation.
- Unitless ages cannot be classified against explicitly unit-bearing groups.
- `categorize_age()` and the lower-level matching infrastructure offer `convert_units = "age_to_group"`, `"group_to_age"`, or `"none"`.
- Conversions between month and year, or between either calendar unit and fine elapsed-time units (week/day/hour/minute/second), are potentially approximate and require `allow_approx = TRUE`.
- `compare_age_intervals()` requires identical units and performs **no implicit conversion**.

Calendar ages and elapsed durations are not interchangeable. A scheme that needs year, month, or day boundaries should state the intended age measurement and unit explicitly.

## 5. Group names, labels, and display

`agecraft_interval` uses `names(x)` and `names(x) <- value` to expose **group names**. Internally these are stored in a `group_names` attribute because the `ivs`/`vctrs` record representation reserves physical field names.

- Nonblank names become category labels; blank or missing names fall back to formatted interval labels.
- Distinct intervals must have unique resulting classification labels, to prevent unintended merging.
- Names **do not** affect interval equality or chronological ordering.
- Concatenation normalizes NA names to blank names; both use formatted-label
  fallback. Other custom names are retained under the supported vector contracts.
- Whole-number intervals use completed-age notation (`1-4`, `85+`); fractional endpoints use explicit right-open notation (`[0, 0.077)`).
- Display customization uses the `below`, `sep`, and `above` symbols; these are presentation metadata, not interval semantics.

`format.agecraft_interval()`, `print.agecraft_interval()`, `as.character.agecraft_interval()`, and factor coercion methods provide display and label behavior. `age_interval_to_char()` remains exported for compatibility, but `as.character()` is preferred in new code.

Standalone printing shows `<age_interval (year) [10]>`, for example, with the common
unit once in the header and no unit suffix on individual intervals. Unitless
vectors show `unknown`. `format()` returns interval labels without unit suffixes.

### Numeric endpoint tables

`as.data.frame(x)` returns one row per interval with double `start` and `end`
bounds and character `unit` and `label` columns. Bounds are [start,end), without
rounding, sorting, merging or conversion. Missing intervals retain missing
bounds. The unit repeats on each row; unspecified units are NA. Assigned names
are copied exactly, including blank and missing names; unnamed intervals use
NA labels. Empty vectors produce zero rows with the same four column types.
Display symbols and arbitrary attributes are not stored in this inspection table.

`data.frame(interval = x)` uses this method and expands to endpoint columns.
For a native interval vector column, create the table first and assign `x` with
`$<-` or `[[<-`. That preserves interval-aware validation in vctrs/dplyr binding.

## 6. Vector behavior and metadata

The class implements `vctrs` prototype, restoration, cast, common-type, proxy, equality, and comparison methods, as well as `ivs` restoration. The design intent and documented behavior are:

- Preserve bounds, units, and applicable group names through ordinary slicing, sorting, concatenation, and compatible casts/binding.
- Reject incompatible units instead of silently discarding or converting them.
- Normalize conflicting display symbols to canonical defaults when combining compatible vectors.
- Compare interval identity by bounds, not group names.
- Allow explicit casting to bare `ivs` intervals, with loss of age-specific metadata.
- Drop group names from coverage set operations that can merge or split intervals; newly produced intervals must not inherit potentially misleading labels.

These are behavioral contracts to retain when extending `agecraft_interval`. Do not attach scheme-level provenance to individual vector elements or assume that arbitrary interval transformations preserve a source scheme's identity.

## 7. Classification of ages

For table workflows use vctrs/dplyr binding to validate metadata. The tested
data.table workflow does not support raw interval record vectors as native
columns. Use ordinary numeric start/end columns with an explicit unit column,
and retain the defining interval vector or scheme separately. This tabular
representation does not automatically restore the interval class.

`categorize_age()` is the primary public classification workflow. It accepts numeric widths, numeric cut points, or an `agecraft_interval` vector as `by`. It sorts groups by interval order. Numeric ages against disjoint, nonmissing definitions use a sorted boundary search with exact exclusive-end checks; overlaps, missing definitions, and interval observations retain `ivs` matching. Both paths retain the same diagnostics and group-index mapping.

``` r
ages <- c(0, 4, 5, 17, 18, 65)
labels <- categorize_age(ages, by = as_age_interval(c(0, 5, 18, 65, Inf)))
```

Current behavior:

- Default `output = "factor"` returns an `agecraft_group` ordered-factor subclass with level-aligned `agecraft_interval` definitions available through `group_intervals()`.
- `output = "interval"` returns the matched `agecraft_interval` interval per observation.
- Unmatched and missing ages produce missing assignments.
- The default `multiple = "error"` rejects ages that match more than one group.
- `multiple = "first"` and `"last"` resolve multiple matches in **sorted interval order**, not necessarily the caller's original input order.
- Classification uses the actual fractional age value, even when an `agecraft_age` vector displays completed whole units.
- Interval-valued ages use containment matching, rather than pretending an age interval is a single point.

`categorize_age()` is the ordinary classification interface. Scheme and
all-membership workflows reuse the same private matching infrastructure.

**Overlapping classifications:** An `agecraft_scheme` may contain overlapping groups. The default single-assignment factor output still errors on multiple matches; use `classify_age_scheme()` for explicit all-membership output.

## 8. Comparing age groups

`compare_age_intervals(x, y, operation = ...)` currently provides:

- `crosswalk`: pairwise intersections with source labels and interval bounds;
- `membership`: definite containment or possible overlap;
- `ordering`: before, after, or unresolved;
- `age_gap`: possible real-valued differences with exclusive gap bounds;
- `intersection`, `union`, `difference`: overall interval coverage operations;
- `width`: interval width in the age coordinate unit.

Pairwise comparisons can produce `length(x) * length(y)` rows before filtering. Set operations represent **coverage**, not a labeled category-to-category crosswalk. Comparisons do **not** allocate population counts or infer how totals should be split when age bands only partially overlap.

For `tarr.pop` or other aggregate population systems, do not reallocate counts between incompatible age partitions without sufficiently fine source data or an explicitly documented modeling assumption.

For exact whole-interval mappings of pre-aggregated age categories, use
`map_age_intervals(source, target, unit = NULL)`. Unlike a pairwise comparison,
it tests whether a nonoverlapping combination of contained source intervals
covers each target completely, and reports ambiguous alternatives without
choosing contributors. It retains positional identity and never splits,
converts or aggregates data values. See [the design](age_interval_mapping.md).

## 9. Documented age schemes

The S3 `agecraft_scheme` contains interval definitions, identity, purpose,
provenance and validation policy. `age_schemes()` reads a named list from the
bundled `inst/extdata/age-schemes.rds` or the file selected by
`options(agecraft.schemes_file = path)`. `list_age_schemes()` derives its catalog
from the objects and `get_age_scheme()` retrieves one scheme. Definitions use
explicit units and declared domains. See `age_scheme_catalog.md`.

`categorize_age()` accepts a scheme through `by`; `classify_age_scheme()` returns
all memberships. Logical `allow_overlap` controls permission independently of
calculated domain completeness. See `age_scheme.md` for the contract.

## 10. Tests and change-management requirements

When changing the class or its methods, add or update `testthat` tests covering:

- Boundary inclusion/exclusion, fractional endpoints, `Inf`, gaps, overlaps, missing pairs, and empty vectors.
- Direct construction versus numeric cut-point and legacy character conversion.
- Named group labels, fallback labels, duplicate-label rejection, and equality independent of names.
- Slicing, sorting, concatenation, casting, data-frame binding, and preservation/loss of metadata as specified.
- Matching age values exactly at boundaries, missing/unmatched ages, interval-valued ages, and multiple-match policy.
- Explicit unit conversion and rejection of incompatible or approximate conversions without permission.
- Pairwise crosswalk semantics, coverage set operations, and protection against inferred aggregate count allocation.
- Scheme validation, built-in catalog boundaries, and classification with overlapping groups.

Relevant existing test files include `tests/testthat/test-age-interval.R`, `test-age-interval-contract.R`, `test-age-interval-compare.R`, `test-fractional-groups.R`, `test-named-groups.R`, `test-vector-metadata.R`, `test-categorize-output.R` and `test-age-scheme-registry.R`.

Run `devtools::test()` and `devtools::check()` after implementation changes. The repository's `CURRENT_STATE.md` reports prior successful checks, but those are historical results, **not** a claim that this documentation review reran them.

## 11. Source-of-truth and known documentation cautions

In case of disagreement, follow `API_POLICY.md` for public behavior and compatibility; inspect implementation and tests to establish what currently happens. `CURRENT_STATE.md` is a dated status snapshot, not a substitute for source inspection.

The roxygen text in `R/age-interval-coerce.R` still contains some older explanatory wording for character ranges and numeric cut points. In particular, do not infer from older examples that displayed `"5-10"` is always a stored `[5,11)` interval: **numeric cut points and character completed-age labels have different conversion rules**. Also, the general `agecraft_interval` class allows overlaps and gaps even though numeric cut-point conversion produces contiguous groups.

## Age-category assignments — 2026-11-11

`categorize_age(output = "factor")` now returns `agecraft_group`, an ordered-factor
subclass with level-aligned `agecraft_interval` definitions accessed by `group_intervals()`.
Readable labels, codes, unused categories, missing assignments and matching rules
are retained. This intentionally changes exact class and attribute comparisons.
Interval output is unchanged. Original ages and scheme
provenance are not stored. Unitless definitions inherit observation units.

Subsetting preserves definitions; explicit `droplevels()` removes unused levels
and intervals together. Combining requires matching ordered bounds, labels and
definition units. Conflicting display symbols normalize to package defaults.
Unique nonblank relabeling updates group names; implicit merging or reordering
is rejected. Structural changes require a new definition and reclassification.

Use `vctrs::vec_rbind()` for validated binding. Base `rbind.data.frame()` can
rebuild factor columns and discard metadata. Use `generics::as.factor()` or
`generics::as.ordered()` for ordinary factors; base coercers retain existing
factor subclasses. Differing legacy observation-unit attributes are dropped on
combination; category definition units must always match. See `age_group.md`.

## Mixed-unit mapping coordinates

Mixed-unit schemes are mapped through their already stored day intervals.
Mapping performs no conversion of source bands or observations and does not
compare or reconcile saved conversion policies. Exact day-coordinate agreement
does not establish that two duration policies or their associated values are
analytically compatible. Retain the schemes and assess that compatibility
separately before aggregation.
