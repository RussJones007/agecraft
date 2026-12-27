## Readable scheme summaries — 2026-12-27

`summary(scheme)` retains its class and existing metadata and coverage fields,
and adds ordered character `group_labels`. Its print method presents labels,
coverage, purpose, source and recorded verification status in readable prose.
References, notes and full provenance remain available through list fields.
Mixed-unit summaries retain saved bands and conversion rules; printed coverage
uses normalized days. Printed output intentionally changes; public signatures,
existing field values and invisible print returns remain unchanged. This
supersedes earlier statements that scheme summary output is unchanged.

## Classification interface — 2026-12-27, development version 0.1.0.9020

`categorize_age(ages, by = age_interval(by = 10, above = " +"))` is a
convenience wrapper returning an age group with the existing default matching
policies. `age_group(x = character(), by = age_interval(by = 10,
above = " +"), ...)` shares that default and retains `multiple`,
`convert_units`, and `allow_approx` for measured ages. It always returns groups.
The `intervals` alias is removed without deprecation, as an explicitly approved
pre-CRAN compatibility break. Numeric definitions use the interval constructor;
custom boundaries and symbols belong in `age_interval()`. Numeric shorthand
retains the suffix " +"; constructor defaults remain unchanged.

A single private classifier preserves unit alignment, mixed-scheme saved rules,
matching, diagnostics and C++ acceleration. The date fallback and deprecated
wrappers use that classifier while retaining their existing contracts. Date
group defaults require an explicit unit and reference date. Character defaults
match exact default labels. Retrieve matched intervals from a group with
`interval_definitions(x)[as.integer(x)]`.

This entry supersedes earlier signature and alias inventories below. See
[categorization migration](api-migration-0.1.0.9020.md) for caller changes and
[implementation report](categorization-refactor.md) for validation.

## Argument names — 2026-12-27

The authorized pre-release argument refinement uses `age(x, end, unit, ...)`,
`age_interval_to_char(intervals, ...)` and `valid_age_interval_symbol(labels)`.
There are no old-name aliases. Positional order, defaults and behavior remain
unchanged. Retain polymorphic and external-generic argument conventions and
classification `by`. Paired `age_interval(start, end)` remains because
`lower`/`upper` already control regular-width generation. The
[argument-naming audit](argument-naming-audit.md) records every reviewed
signature, compatibility impact and deferred decision. Earlier dated API
inventories are historical where they disagree with this entry.

## Named mixed-unit cut points — 2026-12-26

`mixed_age_scheme(bands = NULL, id, name, conversion_rules = NULL, ...,
by = NULL, labels = NULL)` adds named-only cut points and optional labels.
Existing positional bands/rules/metadata calls remain supported. Cut names are
units and can repeat. The input adapter validates chronological order on the
saved fixed-duration day scale, then creates the existing bands data frame.
There is no new class, conversion engine or classification path.

Automatic labels reuse `age_interval_to_char()` for same-unit completed ages;
mixed-unit whole upper bounds subtract one in their original unit. Fractional
bounds and completed upper ages at or below the start use explicit right-open
notation. All-age bands use `All`; repeated generated text receives ordered
` #1`, ` #2`, etc. suffixes. Explicit labels retain existing validation and text.
Labels do not alter original boundaries, saved rules, normalized ivs intervals,
metadata, provenance, coverage, replacement or serialization behavior.

## Development version 0.1.0.9018 — 2026-12-25

This increment consolidates the approved constructor generics, date-group
methods, shared definition accessor, registry rename, internal scheme validation,
missing-date diagnostics, options reference and example/vignette rewrite.
The ordinary workflow uses `age()`, `age_interval()`, `age_group()`,
`age_scheme()`, `interval_definitions()`, `list_age_schemes()` and
`get_age_scheme()`. Specialized calculation/classification output interfaces
remain supported. Age/interval/group/scheme representations and the existing
calendar, elapsed-time and matching engines are retained.

See [the migration guide](api-migration-0.1.0.9018.md) for intentional pre-release
compatibility changes and [current state](CURRENT_STATE.md) for validation.
This is a development increment, not a CRAN release. Full tests and package
checks accompany this version-change commit; ordinary intervening changes use
targeted checks. Earlier dated inventories remain historical records.

## Date-based age-group construction — 2026-12-25

`age_group()` accepts Date and POSIXct birth dates through two new S3 methods.
A named `reference_date` is required, with scalar/equal-length recycling and
no current-date default. Methods delegate to `categorize_age_from_dates()`
with factor output fixed; definitions, unit rules, calendar/elapsed calculations,
optimized dispatch, diagnostics and metadata retain that engine's behavior.
Only named `unit`, `leap_day` and `multiple` controls are accepted alongside
`reference_date`. Numeric cuts/widths, output overrides and POSIXlt inputs are
not accepted by these methods. `intervals =` remains an alias for `by`.
The existing date function remains supported, including interval output.

This is an additive API change: two S3 registrations and method signatures;
existing exports, public signatures and representations remain unchanged.
Earlier dated descriptions rejecting all date inputs are superseded.

## Shared options reference — 2026-12-25

`agecraft_options` is a help-only topic describing the six supported session
options, their defaults, accepted values, scope and overrides. Affected function
help retains brief guidance and links to this topic. Display/diagnostic
settings are distinguished from selecting classification definitions through
`agecraft.schemes_file`. No exported function, signature, registration, default,
behavior or version changes.

## Missing date-pair diagnostics — 2026-12-25

`agecraft.missing_dates` accepts `"warn"` (default) or `"error"`. Pairs with
either or both dates missing are counted once after scalar recycling. Under
`"warn"`, they produce missing ages and one warning per call. When reversed
pairs also occur, that same warning reports each reason on a separate line.
The warning carries `reversed_dates` and `missing_dates` counts and inherits
`agecraft_warning_missing_dates` when missing pairs are present.
`"error"` stops with `agecraft_error_invalid_age` before returning a result.
`agecraft.end_before_start` independently controls reversed dates; a configured
error takes precedence over warnings. Empty inputs and complete ordered pairs
remain quiet. Date construction, legacy calculation, automatic units and
date-based classification share this behavior; ordinary missing numeric ages
are unaffected. This is an intentional default-diagnostic change, with no
public signature, representation, numerical policy or version change.

## Internal scheme validation — 2026-12-25

`validate_age_scheme()` is now internal with no public help alias. Its
implementation and internal call sites are unchanged. Constructors, registry
loading and supported operations continue validating automatically;
`interval_definitions()` retrieves validated definitions. This intentional
pre-release API change removes only the validator export and public signature
from the release fixture. No S3 methods, class representations or validation
rules change. Earlier dated sections record the previous public interface.

## Consolidated interval definition access — 2026-12-25

`group_intervals()` and `scheme_intervals()` are removed without compatibility
aliases by maintainer authorization. Call `interval_definitions()` instead.
Its existing group, scheme and interval-vector methods retain their validation,
empty-dots contract, return values and metadata. Group definitions remain
level-aligned and include unused categories; scheme extraction does not transfer
full provenance. Internal callers dispatch through the public generic. This is
an intentional pre-release breaking removal of two exports and signatures;
S3 registrations and representations are unchanged. Earlier dated entries
record the superseded class-specific accessor policy.

## Scheme discovery rename — 2026-12-25

`list_age_schemes()` replaces `age_schemes()` without a compatibility alias.
This intentional pre-release rename distinguishes registry discovery from the
`age_scheme()` constructor. The zero-argument signature, named list of validated
scheme objects, file option, validation and read-on-each-call behavior are
unchanged. `get_age_scheme()` uses the renamed loader. Earlier historical uses
of `list_age_schemes()` referred to a removed metadata-table interface; the
current function returns the complete named list, not a table. External
`mudnester::age_schemes` data is unaffected. The release API fixture changes
only the function name.

## Deprecated wrapper help topics — 2026-12-25

`calc_age()`, `age_cat()`, and `age.cat()` remain exported with unchanged signatures and
behavior, but have no help topics or aliases. Their migration guidance belongs
in the shared `calculate_age()` / `categorize_age()` help topic. This is an
intentional exception to documenting each export separately. No exports or
S3 registrations change.

## Interval definition accessor rename — 2026-12-25

The accessor `interval_definitions(x, ...)` replaces `age_intervals(x, ...)`
to distinguish definition access from the `age_interval()` constructor. This is
an intentional pre-release breaking rename with no compatibility alias. Callers
and custom S3 methods must use the new generic name. The four supplied methods,
validation, empty-dots contract and returned metadata are unchanged.
`group_intervals()` and `scheme_intervals()` remain supported.
`age_interval()` and `as_age_interval()` are unchanged. Earlier dated sections
record the former name. The release API fixture records only this rename.

## Age construction and conversion — updated 2026-12-27

`age(x = double(), end = Sys.Date(), unit = "year", ...)` dispatches on x.
Plain numeric/integer inputs assign a unit and reject explicitly supplied end.
Date, POSIXct and POSIXlt inputs calculate ages through calculate_age(), always
returning agecraft_age. Omitted end uses today for Date and the current instant
for date-times. Date methods accept leap_day; other dots must be empty.
Unsupported inputs error with conversion guidance. as_age() retains numeric,
existing-age and supported units conversion, including approximation safeguards;
it does not calculate ages from dates. Existing positional numeric unit calls
must name unit instead. Class representations and calculation policies are unchanged.

## Approved age-group construction generic — 2026-12-25

`age_group(x = character(), by, ..., intervals)` is an S3 generic dispatching
on `x`. Every successful method returns an `agecraft_group` ordered factor.
Numeric inputs (including integer), `agecraft_age`, numeric `units`,
`agecraft_interval`, and bare `ivs_iv` observations reuse `categorize_age()`
with factor output fixed. Existing classification defaults and policies apply;
numeric widths, cut points, intervals and schemes are supported in `by`.
`output` is not accepted by this constructor.

Character and factor inputs retain exact label matching. They accept interval
definitions or schemes, require empty dots and retain unused definitions.
Ordered factors fall through to the factor method. Existing groups are rejected
to avoid silently changing their definitions; explicit label extraction or the
original ages are required. Unsupported observations, including dates and
logical values, are rejected.

Existing positional definition calls and named `intervals =` calls remain
supported. `intervals` is a compatibility alias for `by`; supplying both errors.
Empty default character input remains supported. The function signature and
nine new S3 registrations are intentional API additions; existing exports and
all other public signatures remain unchanged. `categorize_age()` remains an
ordinary, supported function, including its interval-output option.
No `as_age_group()` or group-to-interval conversion is introduced.

## Mixed-unit duration scheme extension — 2026-12-15

The requested experimental branch adds `mixed_age_scheme()` and
`is_mixed_age_scheme()`, plus print, format and data-frame methods. Its class vector
is `c("agecraft_mixed_scheme", "agecraft_scheme", "agecraft_interval_scheme")`.
It stores normalized day intervals plus separate source-band and conversion-rule
metadata. Construction explicitly selects fixed-duration semantics and supplies
conversion consent for this class only. Existing public signatures, ordinary
scheme conversion defaults, age/interval representations and date calculations
are unchanged. The release API fixture was extended only after asserting that
all existing exports, signatures, registrations and method formals were intact.
The maintainer subsequently authorized integration into main as development
version 0.1.0.9007. Existing ordinary-class defaults remain unchanged.

## Age interval endpoint tables — 2026-12-23

`as.data.frame.agecraft_interval()` returns `start`, `end`, `unit`, and `label`
columns in original interval order. Bounds remain doubles and use [start,end);
units and labels remain character vectors. Unspecified units and absent names
produce character NA. Explicit blank or missing names are preserved. Empty
inputs have zero rows with stable types. No sorting, merging, conversion or
formatting occurs. `row.names` and `optional` follow data-frame conventions;
`stringsAsFactors` is accepted for base calls but character columns remain
character. `validRN` is accepted for base calls; row names are always validated
by the data-frame constructor. Other dots must be empty. Malformed stored
intervals error.

Base `data.frame()` expands interval arguments through this method. Native
interval columns are created by assigning the vector to a data frame after
construction, preserving class-aware binding and unit checks. The new S3
registration and method signature are recorded in the release API fixture.

## Approved pre-CRAN scheme policy simplification — 2026-12-12

`age_scheme(..., allow_overlap = FALSE)` replaces the former character `type`
argument and stored field. Only a nonmissing logical scalar is accepted. FALSE
rejects overlaps; TRUE permits them. Both permit gaps. `domain` controls the
assessment range and `complete` remains calculated. Scheme summaries expose
`complete` alone; `covered` is removed. Registry rows also use `allow_overlap`.
New calls must replace `type = "partition"` with `allow_overlap = FALSE`, and
`type = "classification"` with `allow_overlap = TRUE`. There is no argument alias.
Saved development objects with the old field remain readable without mutation;
validated edits convert the policy field to the new schema without creating
ancestry merely for that conversion. Earlier historical audit inventories describe
the API before this separately approved change.

# Public API policy

## Shared scheme architecture — 2026-12-12

New age schemes have class vector `c("agecraft_scheme", "agecraft_interval_scheme")`.
The concrete class remains first. The parent describes a scalar, documented
interval classification system: nonempty valid definitions in one coordinate
domain, unique labels, identity, source metadata, first ancestry, classification
policy, and effective-domain coverage. It supplies citation, overlap inspection,
and atomic validated replacement. It does not supply interval arithmetic.

Age validation, units, numeric domains, definition keys, formatting, extraction,
and classification remain concrete responsibilities. Schemes still contain an
ivs-backed interval vector and retain their existing list schema and attributes.
Interval and assignment inheritance are unchanged. Older schemes lacking the
parent retain concrete forwarding methods. Inspection never adds a parent;
replacement retains the input class, while reconstruction with age_scheme()
adds the parent. Forward reading of pre-change objects is tested; older package
versions are not guaranteed to support every newly constructed object.

See [the implementation report](SHARED_SCHEME_IMPLEMENTATION_REPORT.md) for
private extension contracts, method ownership, evidence and deferred decisions.


## Package-prefixed S3 class naming — 2026-12-12

All Agecraft-owned formal S3 class identifiers must begin with `agecraft_`.
Keep the suffix concise and avoid redundant terminology. The four concrete domain classes
are `agecraft_age`, `agecraft_interval`, `agecraft_group` and `agecraft_scheme`.
Summary results use `agecraft_summary_age`, `agecraft_summary_interval` and
`agecraft_summary_scheme`. Existing condition classes already use the prefix.

Public constructors, predicates, coercions, accessors and generics retain their
concise names, such as `age_interval()` and `is_age_interval()`. S3 method
implementations use the actual formal class identifier. Inheritance from external
classes must be intentional and documented. The scheme parent
`agecraft_interval_scheme` is intentional; no old class alias is introduced. User-facing type labels may differ from formal class identifiers.
Encourage public predicates rather than hard-coded class strings.

The [vctrs S3 vector vignette](https://vctrs.r-lib.org/articles/s3-vector.html)
explains how package prefixes prevent conflicting class definitions. This naming
convention does not introduce a dependency or require adopting a new object system.
The existing vctrs dependency and ivs representations are retained.

This is an authorized breaking change before the initial CRAN release. Saved
objects and user-written methods using old class tags require explicit rebuilding
or method renaming. No automatic migration or legacy S3 registrations are supplied.
See [the implementation report](s3_class_prefix_refactor.md). Earlier dated naming
transitions below and in archived audit documents describe their original states.

## Earlier class naming transition — 2026-11-12 (superseded)

The interval class is `agecraft_interval`. The assignment class is `agecraft_group`, an
integer ordered-factor subclass, replacing `age_category`. Its constructor is
`age_group(x, intervals)`, its predicate is `is_age_group()` and its definitions
are accessed with `group_intervals()`. The phase-one category names are not kept
as aliases. Factor codes, levels, names, units and matching rules are retained.
Schemes still contain age intervals and expose `scheme_intervals()`.

Before phase one, `age_group` meant an ivs interval record. That representation
is not a valid assignment object: `is_age_group()` returns FALSE and it requires reconstruction using `age_interval()`.
A class tag alone does not establish the new representation. Arbitrary base or
inherited operations cannot all be intercepted; old objects must be reconstructed
before use. See `age_class_naming_migration.md`.

The built-in catalog consists of fourteen documented schemes, with no numeric preset
datasets, compatibility aliases or migration mappings. See `age_scheme_catalog.md`.

# Public interface and compatibility

## Authorized generic integration — 2026-12-11

The refinement adds age_intervals(x, ...) with validated identity, group and
scheme methods and an unsupported-input default. Supplied methods require empty
dots. Old class-specific accessor signatures and validation remain; they delegate
directly to their corresponding method, so they do not gain other input classes.
Interval extraction does not transfer a scheme's complete provenance.

base::units(x) dispatches to four read-only agecraft methods. These return the
units package's symbolic_units object or NULL for unspecified interval units.
Group units identify category coordinates rather than the legacy observation
attribute. Arbitrary nonblank interval unit strings remain representable as
unvalidated single symbols; they are not parsed or registered as conversions.
The units convention for the string "1" is specified dimensionless units,
distinct from unspecified NULL. Constructors are not tightened and no setters
or implicit conversions are added.

summary(age) returns agecraft_summary_age: six named numeric statistics, character unit
and total/nonmissing/missing counts. Empty/all-missing input gives six NA values.
Missing includes NaN. digits controls printing without rounding stored statistics;
quantile.type follows stats::quantile. Fractional display options do not affect
statistics. summary(age_interval) returns agecraft_summary_interval with counts,
Min/Max/Unique_n, coordinate unit, overlap/internal-gap/open-ended flags and bare
ivs gap intervals. Extrema exclude missing records; no present records gives NA
extrema, empty gaps and FALSE coverage flags. Unique_n includes a missing record
when present. This deliberately changes the inherited numeric summary to a list;
field names remain, but numeric indexing/coercion may require changes. Bare ivs
compatibility summaries are unchanged. Neither interval summary nor type labels
infer an external domain; scheme completeness remains separate.

format(age_scheme) returns one title/ID/count/unit/overlap-permission string, truncating titles
to 60 characters and replacing line breaks/tabs. It does not claim completeness
or source verification. Existing scheme print/summary output remains unchanged.
New summary/format methods reject unused dots. Existing dots contracts and
inherited factor-to-interval coercion remain unchanged, pending separate review.

## Correctness follow-up — 2026-12-11

Character interval labels retain complete nonnegative integer tokens, including
standalone ages longer than three digits. Numeric values in text must be below
`2^53`, preserving both whole-age values and their exclusive end-plus-one bounds
as doubles. Larger tokens error rather than truncating or overflowing; this
corrects formerly accepted erroneous boundaries. Colon separators remain
unsupported. Numeric endpoint construction retains its existing contract.

`categorize_age(output = "interval")` retains the observation unit inherited by
unitless definitions, matching factor-output definition metadata. Explicitly
unit-bearing definitions retain original coordinates in both conversion
directions. This intentionally changes previously unitless result metadata.

Scheme data-frame inspection returns the six documented columns: `scheme_id`,
`group_index`, `label`, `start`, `end`, and `unit`. The accidental `optional`
column is removed; the argument controls name checking under the base generic
convention. Code depending on that extra column needs adjustment.

Exports, signatures, defaults and class representations are unchanged. The
release API fixture therefore needs no update. Base age-to-factor conversion
retains display-based labeling; exact-value factors require explicit numeric
extraction. Reserved-dot validation and broader generic/accessor changes remain
deferred.

## Current API refinement policy

The maintainer has lifted the release freeze for deliberate API simplification.
The reviewed fixture still guards against accidental changes: intentional changes
require an explicit difference review, regression tests and a fixture update.
That review recorded 30 function exports and 109 S3 registrations. The
integrated 0.1.0.9010 surface has 33 exports and 115 S3 registrations.
No additional removals or representation changes are implied by this decision.

## Explicit numeric boundaries and classification consolidation — 2026-12-11

`categorize_age()` is the recommended ordinary classification interface. The
older classification generic and its ten methods have been removed, without a
deprecation period, by explicit maintainer authorization before general use.
Date-based and all-membership interfaces retain their specialized roles.
`categorize_age()` remains an ordinary function; its signature and defaults are
unchanged.

`as_age_interval()` numeric input now defines only consecutive boundary pairs,
matching `age_interval(by = cuts)` and explicit cut vectors in classification.
A finite last cut is an exclusive upper bound, never an inferred top category.
`Inf` must be explicit for an open-ended top band. Empty numeric input remains
an empty vector; one numeric boundary errors. Integer and double inputs agree.
Character completed-age labels retain their own semantics: `"18"` is `[18, 19)`,
and `"18+"` explicitly specifies `[18, Inf)`. Scalar `by` in `categorize_age()`
continues to mean a band width, not a one-boundary vector.

## Primary workflow

The ordinary workflow uses `age()`, `as_age()`, `age_interval()`,
`as_age_interval()`, `age_group()`, `age_scheme()`, `interval_definitions()`,
`list_age_schemes()` and `get_age_scheme()`, with their public predicates.
`calculate_age()`, `categorize_age()` and `categorize_age_from_dates()` retain
specialized output formats. Automatic units, comparisons, exact mappings,
all-membership classification and overlap inspection remain supported.
Registered S3 methods are infrastructure. `age_interval_to_char()` formats
labels; `as.character()` is suitable for ordinary display.
`valid_age_interval_symbol()` screens symbols, while `as_age_interval()` performs
validated conversion. Scheme validation is internal; class-specific definition
accessors have been replaced by `interval_definitions()`.

## Age precision and return formats

Session options are read at call time and validated without changing the
caller's settings. `agecraft.end_before_start` defaults to `"warn"`: reversed
date pairs yield missing ages and one warning per call with their count, in
every `calculate_age()` output format, `calc_age()` and `age_auto_unit()`.
`"error"` restores strict rejection. This deliberately changes the previous
error default. Missing date pairs warn by default under `agecraft.missing_dates`;
set that option to `"error"` to stop instead.

`agecraft.display.fractional` defaults to FALSE and supplies omitted `fractional`
arguments in `format.agecraft_age()` and `as.character.agecraft_age()`, including print/tibble
display. TRUE shows fractions without changing storage or classification.
`agecraft.compare.ambiguous` defaults to `"allow"` and supplies omitted
`ambiguous` arguments in `compare_age_intervals()`; `"warn"` and `"error"`
control multiple memberships and unresolved ordering. Explicit arguments
override these session defaults.

`agecraft.classify.unmatched` defaults to `"warn"`. One warning per call
reports unmatched observations outside the effective domain and within it.
`"allow"` opts out; `"error"` provides strict classification. This deliberately
changes the previous quiet default. Numeric within-domain failures are coverage
gaps; interval inputs can also span categories without fitting any one category.
Explicit scheme domains are respected in the chosen comparison coordinates;
otherwise the interval span supplies the domain. Empty definitions have no
effective domain and are reported separately. Unmatched conditions expose
`counts` (outside_domain, within_domain, no_domain); multiple-match errors expose
the number of affected observations through `count`.
This applies to `categorize_age()` and `classify_age_scheme()`.
Missing input is excluded; interval input requires full containment. Multiple
matches remain governed by existing policies. Unset options retain their
documented defaults; invalid settings error when the option is used.

`calculate_age()` defaults to `output = "age"`, retaining fractional precision
with one explicit time unit per vector. Printing shows the unit once in the
class or tibble column header and displays completed whole units without suffixes.
`format()` returns numeric strings without unit suffixes (also with
`fractional = TRUE`), an intentional change from unit-suffixed strings;
`as.numeric()` extracts the fractions and `as.integer()` extracts completed units.
`as.character()` follows `format()` with completed-unit labels by default and
`fractional = TRUE` for fractional labels. It preserves names and missing values
and drops age and unit metadata; character labels are a display format.
Years and months use calendar anniversaries; finer units use elapsed time.
For yearly ages of February 29 births, `leap_day = "mar1"` is the default
and `leap_day = "feb28"` uses February 28 in non-leap years. The choice sets
the anniversary for both completed and fractional years.

This default changed during development in 0.1.0.9013. Use `output = "units"`
for the previous completed-age units vector or `output = "numeric"` for plain
completed ages. `calc_age()` and `age_auto_unit()` retain completed-age outputs.
Converting those completed values to `agecraft_age` cannot recover discarded fractions.

Age values must be nonnegative and finite, or missing. Combining and comparing
age vectors requires matching units; use `as_age()` to convert explicitly.
Conversions between month and year, or between either calendar unit and finer
units, require `allow_approx = TRUE`
and do not reconstruct exact elapsed time from the original dates.

## Age-interval bounds and names

Age-interval bounds may be nonnegative whole numbers or fractions. Fractional
bounds are preserved without rounding in direct construction, numeric cut points,
and supported interval conversions. Only upper bounds may be `Inf`. Missing
intervals require both bounds to be missing; reversed bounds are rejected.

Intervals include their lower bound and exclude their upper bound. Whole-number
intervals retain completed-age labels: `[1,5)` is labelled `1-4`. Intervals with
fractional bounds use explicit right-open notation, such as `[0, 0.077)`.
Legacy character input continues to describe whole completed ages; use numeric
bounds or intervals for fractional definitions.

Group names are optional. Nonblank names supply ordered-factor labels; blank or
missing names fall back to interval labels. Distinct intervals must have unique
resulting labels to prevent categories from silently merging. Names do not change
interval equality or ordering. Vector operations preserve names and units;
coverage set operations discard names because they may merge or split intervals.
Concatenation repairs NA names to blank names, as recorded in the Phase 1 review;
both retain formatted-label fallback. Do not promise byte-identical missing-name
metadata after concatenation.

Classification uses stored fractional values, regardless of the displayed age.
`categorize_age()` defaults to ordered-factor output; `output = "interval"`
retains matched intervals and category names per observation. Missing and
unmatched ages return missing assignments. Multiple matches error by default;
`multiple = "first"` or `"last"` resolves them in sorted interval order.

The `units` attribute on `categorize_age()` factor output records the original
observation unit, normalized to a supported name. Category boundaries and their
units belong to the grouping definition. Comparisons use group units for
`"age_to_group"` and observation units for `"group_to_age"`; the factor attribute
does not identify those internal coordinates. Factor integer codes are category
identifiers, not ages. The attribute is not a complete or durable provenance
record and ordinary factor operations may discard it. Retain the scheme or use
`output = "interval"` for matched boundaries and definition units.

Unspecified group units inherit the input ages' unit for classification.
Unitless ages with explicitly unit-bearing groups are rejected. When specified
units differ, `convert_units` chooses conversion of ages or groups, or rejects
conversion with `"none"`. Approximate conversions require `allow_approx = TRUE`.
`compare_age_intervals()` requires matching units and does not convert implicitly.

## Compatibility commitments

Use `vctrs::vec_rbind()` or `dplyr::bind_rows()` to validate units and interval
definitions when combining tables. Base factor binding and direct data.table
binding are not substitutes for those compatibility checks. The Phase 3 probes
showed that `data.table::rbindlist()` can retain the first age-unit attribute
without rejecting mixed units, and can strip age_group class/definitions even
for matching factor levels. Raw ivs-backed age_interval records are not supported
as native data.table columns in the tested workflow. Use ordinary start/end/unit
columns for that representation and retain the original definition separately.
Numeric age and age_group subsetting was verified in a table without interval
record columns. This is a scoped interoperability contract, not a guarantee
that arbitrary third-party operations preserve metadata.

`age_cat()` warns once per session. `calc_age()` and `age.cat()` retain their
once-per-session messages and direct users to the primary functions. All three
remain available through the next non-development release. The built-in catalog
is independent and contains only the documented current identifiers.

Agecraft does not register `as.character()` or `summary()` methods for bare
`ivs_iv` objects. Their behavior is supplied by ivs, vctrs and base R; those
dependencies may not implement these operations for bare intervals. Use
`format()` to inspect bare interval boundaries. Agecraft specializes its own
`agecraft_interval` class for age labels and coverage summaries. Removal of the
former bare-ivs registrations is an approved pre-CRAN compatibility change;
callers relying on their output must adapt.

## Age schemes

`categorize_age_from_dates(birth_date, reference_date, by, unit = NULL,
leap_day = c("mar1", "feb28"), multiple = c("error", "first", "last"),
output = c("factor", "interval"))` is an additive date-based interface.
It requires explicit reference dates and a scheme or interval vector. Its results match
`calculate_age(output = "age")` then `categorize_age(convert_units = "none")`.
Units are inferred from the definition, or required explicitly for unitless
intervals; conflicting units error. Existing date recycling, calendar, leap-day,
missingness, reversed-date, unmatched, overlap-resolution, and output policies
apply. Numeric grouping specifications and date cross-products are not supported.
Existing `categorize_age()` and direct Date rejection there remain unchanged.

Scheme construction appends `warn_overlap = TRUE` and `warn_incomplete = TRUE`.
These logical scalar controls are retained as warning preferences (separate
from definition/provenance); older objects default to TRUE. Overlapping
classifications warn, and uncovered ranges in explicit domains warn. Inferred
domains do not trigger coverage warnings. Changed overlapping bounds and changed
explicit-domain gaps warn on validated edits, while descriptive edits, inspection,
classification, and routine validation remain quiet. FALSE opts out of its
diagnostic; it never bypasses validation. This intentionally changes the previous
quiet construction/edit defaults. Raw interval operations remain unchanged.

`has_overlaps(x, ...)` is an additive S3 generic with `agecraft_interval` and
`agecraft_scheme` methods returning one nonmissing logical value. Adjacent right-open
intervals do not overlap; duplicates and nesting do. Missing intervals are ignored,
so empty and all-missing vectors return FALSE. The supplied methods require empty
dots and validate their inputs. Schemes delegate to their underlying intervals.
This predicate does not assert completeness or change classification policies.

`age_scheme()`, `is_age_scheme()`, `validate_age_scheme()`, `scheme_intervals()`,
`classify_age_scheme()`, `get_age_scheme()`, and `age_schemes()` are additive
public interfaces. A scheme contains the existing interval vector; it does not
change `agecraft_interval` equality or vector semantics. It requires nonempty named
intervals with an explicit supported time unit. Validation checks the complete
stored `agecraft_interval` representation, including actual display symbols, interval
fields and category metadata, without repair or default substitution. Custom
scalar-string display symbols remain valid. `allow_overlap = FALSE` prohibits overlaps;
coverage is independently calculated against the right-open domain. NULL (the
default) infers the interval span using `ivs::iv_span()`; an explicit numeric
domain declares intended coverage and must contain every interval. The stored
NULL retains inference after edits. Summaries expose effective `domain` bounds
and `domain_inferred`. `complete` is no longer a constructor argument or editable
field: new objects and replacements calculate it from uncovered domain intervals.
`summary(x)$complete` reports the calculated result; the duplicate `$covered`
summary field has been removed.
Inference detects internal gaps but cannot detect omitted outside ages.

This intentionally removes the constructor's completeness assertion. Remove
named `complete` arguments and check `isTRUE(summary(x)$complete)` when complete
coverage is required. Positional arguments after `domain` shift left; use named
metadata arguments. Older schemes retain their list schema and remain readable;
legacy NA completeness is calculated for summaries and normalized on edits,
without inferring historical ancestry. Existing explicit completeness claims
must still agree with coverage. Organization identifies the original issuer;
source identifies its document, dataset or specification.

Identical intervals overlap and are invalid when `allow_overlap = FALSE`.
`allow_overlap = TRUE` permits identical intervals with distinct labels as separate semantic categories. Every
scheme requires unique, nonblank category labels, independently of interval
equality; bare `agecraft_interval` vectors retain their more permissive naming rules.
Duplicates do not extend coverage or fill gaps. The all-membership table preserves
original category order and indices. Single-assignment classification resolves
matches in interval order; its factor output represents one selected membership,
not all memberships. Interval ordering does not imply a semantic ranking of labels
that share identical boundaries.

`categorize_age(..., by = scheme)` retains its existing default outputs and
multiple-match policy. `classify_age_scheme()` explicitly returns every match in
a long data frame, with original observation/category indices and separate
missing/unmatched statuses. Present negative or nonfinite numeric ages are
rejected by the new all-membership interface. Intervals require full containment.
Unit-bearing schemes do not silently assign units to plain numeric observations.
Existing explicit conversion and approximation controls apply.

The registry stores a named list of scheme objects in an RDS file. Keys match
unique IDs. Compact metadata comprises ID, title, purpose, provenance (issuer
and geographic context), bibliographic source, URL/DOI reference, edition,
optional publication date, verification attestation and notes. Dates preserve
known precision as YYYY, YYYY-MM or YYYY-MM-DD character scalars.

`age_schemes()` returns the list and `get_age_scheme(id)` selects an object. The option
`agecraft.schemes_file` selects an external file; NULL uses the bundled RDS.
Every call reads and validates the registry without caching or fallback.
Local edits do not write files. Invalid keys and objects error. Empty lists
are valid. Provenance and publication-date edits track derivatives and clear
verification under the ordinary asserted-source rules.

Ordinary `$<-`, `[[<-` and `[<-` edits now validate the completed candidate and
track derivatives. Bounds, units, ordered labels, category order, overlap permission and domain
changes capture first ancestry in protected `derived_from`,
assign a local `_derived` ID and clear current verification/version. Title,
purpose, notes and cosmetic symbols preserve status. Identical definition
assignments preserve status. Source/provenance/reference/publication-date/ID/version edits also
capture ancestry and clear verification; explicit replacement IDs/versions are
retained. A later explicit verification assignment remains a caller claim.
Batch replacement supports jointly valid edits; recursive `[[<-` is rejected.
Older objects without ancestry remain valid; no historical lineage is inferred.
Deliberate reconstruction bypasses tracking. No snapshots or full histories are
stored. Interval coverage/set operations alone do not preserve scheme provenance.

## Calendar conversion safeguard — 2026-11-11

Month-to-year and year-to-month conversion now require explicit approximation
consent in `as_age()`, `categorize_age()`, and
`classify_age_scheme()`, including conversion of observations or boundaries.
This intentionally tightens the public default: previous calls must supply
`allow_approx = TRUE` to retain numerical unit-factor conversion. Calendar month
and year coordinates cannot generally be converted exactly without the original
dates. Near boundaries, conversion can classify differently from calculating age
directly in the target unit. For exact calendar classification, calculate age
from original dates in the scheme's unit. Matching units and supported
elapsed-time conversions retain existing behavior. No date or calculation-basis
metadata is added to `agecraft_age`.

## Unit-bearing observation validation — 2026-11-11

A unit-bearing age must have a supported simple time unit or existing alias:
second, minute, hour, day, week, month or year. `units` inputs to `as_age()`,
`categorize_age()`, and `classify_age_scheme()` are checked using
their complete unit expression before numeric extraction or same-unit shortcuts.
Compound, squared, inverse, dimensionless, non-time and unsupported expressions
are rejected even when empty or missing, regardless of conversion options.
Plain numbers may be assigned a known unit with `age(x, unit = ...)`; numeric
constructors retain their default year unit. Schemes still require explicit
observation units. This fixes acceptance of invalid dimensions; valid simple
units and aliases, calendar approximation safeguards and representations remain
unchanged. Error messages for previously rejected quantities now identify the
invalid expression and supported simple-time requirement.

## Optional mudnester interoperability — 2026-11-11

Additive public APIs `import_mudnester_scheme(id)` and `mudnester_catalogue()`
read the optional package's public dataset using `utils::data()` in a private
environment. Exact upstream IDs are required; returned IDs use `mudnester_`.
Imports are separate from the built-in catalog. Adjacent numeric breaks
construct validated right-open groups; years/days map to year/day without
coordinate conversion. Schema, breaks, labels and band counts are validated.
Imported definitions are unverified; provenance and external edition remain
unknown. Source/source URL populate source/reference when present. Package
snapshot versions live in companion metadata and notes, separately from the
scheme's guidance-edition field. Companion rows preserve upstream provenance
and expose conservative issue diagnostics. Save the table with the scheme; it
reflects the installed catalogue, not historical imports or derivatives.
Imports warn about applicability and identified issues without correcting them.
Numerical completeness cannot establish clinical applicability or eligibility.
Ordinary edits retain existing derivative tracking; no extra scheme fields or
undocumented attributes are introduced. This is optional interoperability,
not an independently authoritative built-in catalogue.

## Age arithmetic

Plain numeric addition/subtraction offsets use the age operand's unit and return
validated nonnegative ages. Numeric plus age is supported; numeric minus age and
age minus age are unsupported. Age plus age treats the right age as an elapsed
offset and converts it to the left unit via existing `as_age()` safeguards.
This left-unit precedence is specific to arithmetic; common types, casts,
concatenation and comparisons continue to require matching units. Calendar
conversion requires explicit `as_age(..., allow_approx = TRUE)` before arithmetic.
No operator silently opts into approximation. Values retain fractions, names,
class and units, with vctrs size/recycling rules and missing-value propagation.
Mean, median, extrema, absolute values and rounding retain the class. Invalid
infinite extrema error; sums, multiplication, division, logs and exponentials
remain unsupported. Age-group and scheme arithmetic are outside this contract.

## Age-category assignments — 2026-11-11

Age-group standalone printing shows class, common unit and vector length in a
header. `format.agecraft_interval()` returns interval labels without unit suffixes;
this intentionally changes previously unit-suffixed formatted strings.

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


## Scheme summaries and BibTeX export

Use `summary(scheme)` to inspect source, provenance, reference, version,
verification claim, notes and derivative ancestry alongside interval coverage.
The result remains a field-accessible list, now of class `agecraft_summary_scheme`
with a readable print method. Existing field names and values are preserved;
exact class comparisons and printed output intentionally change.

`utils::toBibtex(scheme)` exports one `@Misc` entry identifying the current
scheme by ID and name. Recorded provenance/source appear in `howpublished`;
reference, version, verification claim, purpose, notes and ancestor metadata
appear in `note`. HTTP(S) references also populate `url`. Authors and publication
years are not inferred, including from version strings. Unknown source,
reference and version remain explicit. Derivatives say "Adapted from" and retain
current identity separately from ancestor metadata. Export validates the object
but does not verify external sources or fetch references. No new dependency,
metadata field, generic or change to interval/classification semantics is added.


## Interval construction and grouping argument — 2026-12-22

Use `by` for widths and cut-point vectors in `age_interval()` and
`categorize_age()`. The interval constructor replaces its former final
`breaks` argument with `by = NULL` and appends `lower = 0, upper = 80`.
This is an intentional pre-release named-argument change; replace
`breaks = cuts` with `by = cuts`. Earlier positional arguments remain unchanged.
The default upper limit for regular categorization (including legacy wrappers)
is intentionally raised from 70 to 80. Pass `upper = 70` (or `.upper = 70`
for `age.cat()`) to retain earlier default definitions. Explicit vectors and
preset scheme boundaries do not change.

Scalar `by` is a positive finite width. The finite nonnegative limits satisfy
`lower <= upper`; generate `c(seq(lower, upper, by = by), Inf)`, exactly as
in existing classification. The last generated cut point starts the open-ended
group, so an unaligned upper limit does not create a shortened final interval.
Explicit vectors require at least two increasing nonnegative numeric cut points,
no missing values, and Inf only last. No boundary is appended to an explicit
vector. Non-NULL `by` excludes explicit start/end arguments. Lower and upper
are used only for scalar widths in the interval constructor. Paired bounds,
empty construction, endpoint recycling, classes and numeric coercion remain
unchanged. Categorization uses the same constructor for numeric specifications.

## Exact interval mapping — 2026-12-22

Add the ordinary exported function `map_age_intervals(source, target, unit = NULL)`.
It normalizes explicit cut points, completed-age labels and existing interval,
group or scheme definitions. The result is a list containing both normalized
vectors and a target-ordered mapping table. Exact derivability requires a
whole-source, gap-free, nonoverlapping tiling; ambiguity is reported without
selecting a mapping. The optional unit fills unspecified coordinates but never
converts or overrides an existing unit. No change to existing signatures,
S3 methods, class representations, comparison options or dependencies.
See [the approved design](age_interval_mapping.md) for detailed contracts.

## Mapping mixed-unit schemes — integration 0.1.0.9010

Mixed-unit schemes are mapped through their already stored day intervals.
Mapping performs no conversion of source bands or observations and does not
compare or reconcile saved conversion policies. Exact day-coordinate agreement
does not establish that two duration policies or their associated values are
analytically compatible. Retain the schemes and assess that compatibility
separately before aggregation.
