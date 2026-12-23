# Age schemes

An `agecraft_scheme` contains an `agecraft_interval` vector backed by ivs and
inherits from `agecraft_interval_scheme`. It is one reusable definition, with
identity, purpose and provenance, rather than a vector of observations.

## Construction and validation

`age_scheme(intervals, id, name, ...)` accepts nonempty named intervals with a
single explicit supported time unit. Labels must be unique and nonblank; missing
intervals are rejected. Intervals are left-closed and right-open, `[start, end)`.
Fractional values and boundaries are retained.

`allow_overlap = FALSE` rejects overlaps and TRUE permits them. Either permits
gaps. `domain = NULL` infers the enclosing span; explicit bounds declare intended
coverage. `complete` is calculated from gaps in that domain and is read-only.
A partition is complete with no overlaps; summaries expose both properties.
Built-ins declare `domain = c(0, Inf)`, have complete coverage, and forbid overlap.

`validate_age_scheme()` validates structure, units, labels, bounds and metadata.
It cannot independently verify an external source. `verified = TRUE` requires
source, reference and version and records a verification claim.

## Identity and source metadata

`id` is the machine identifier; `name` is a concise display title; `purpose`
is analytical use. `organization`, `source`, `reference` and `version` identify
the issuer, primary resource, direct URL and edition. Optional `notes` retains
additional descriptive and source context.

The built-in catalog in `inst/extdata/age-schemes.csv` separates `description`
from name and purpose, and records source type, jurisdiction, programs, locator,
publication date where established, effective period, verification date,
discovery method, normalization and source status. These details are retained
as labeled paragraphs in retrieved schemes' existing `notes` field. No new
scheme schema properties or classes are needed. `list_age_schemes()` exposes
the structured catalog; `get_age_scheme(id)` constructs an independent value.
See [the catalog](age_scheme_catalog.md) for the ten definitions and references.

External classifications reproduce documented age bands for a stated program
and edition. Agecraft-defined classifications assert no external specification.
Source dates and effective periods must not be invented. Catalog verification
checks boundaries and source context; it is not clinical validation.

## Inspection and classification

`age_intervals()` and `scheme_intervals()` return validated definitions;
`units()` returns symbolic coordinate units. Keep the scheme for provenance.
`format()` gives a concise description. `summary()` reports completeness,
overlaps, gaps, domain and metadata. `as.data.frame()` gives one row per category
with remaining fields in its `scheme_metadata` attribute.

`categorize_age(ages, by = scheme)` returns ordered category assignments or
matched intervals. Unit-bearing schemes require unit-bearing ages. Missing ages
remain missing. `age()` rejects negative and nonfinite present values. For numeric
units inputs, `categorize_age()` reports such out-of-domain values as unmatched;
`classify_age_scheme()` rejects them. Exact boundaries
belong to the interval beginning there. Interval observations require full
containment. `classify_age_scheme()` explicitly returns every membership.
Existing unit-conversion, calendar approximation and overlap-resolution policies
apply. Matching category intervals does not authorize splitting aggregate counts.

## Edits and durability

Schemes follow ordinary R value semantics. Validated `$<-`, `[[<-` and `[<-`
edits are atomic. The first substantive or asserted-source change captures
first ancestry in `derived_from`, assigns a local derivative identity, clears
version and resets verification. Subsequent edits retain first ancestry.
Descriptive title, purpose, notes and cosmetic display changes preserve status.
Invalid edits leave the original unchanged. Reconstruction bypasses ancestry
tracking and must be deliberate. No catalog histories or definition snapshots
are stored.

Serialization retains interval and scheme metadata. Reconstruction with
`age_scheme()` uses the existing constructor and explicit metadata. Factor
assignments retain interval definitions, not full scheme provenance. Data-frame
operations may discard metadata attributes; retain the source scheme separately.

## Regular age classifications

Use `age_interval(by = 5, upper = 85, unit = "year")`, assign names,
and pass the result to `age_scheme()` for a local five-year scheme. Other widths
and terminal bands use the same API and do not require extra constructors.

## Mixed-unit duration schemes

`mixed_age_scheme(bands, id, name, ...)` adds an `agecraft_mixed_scheme`
subclass of the existing age scheme. Source bands have `start`, `end`,
`start_unit`, `end_unit` and `label` columns. Normalized intervals retain the
existing ivs-backed age interval representation in days. Separate `bands` and
`conversion_rules` fields preserve original units and explicit assumptions.

Construction chooses fixed-duration semantics; months and years are approximate
unit durations, not anniversaries. Default factors are captured from units and
saved, with provider/version metadata. They are reused for observation conversion
and after serialization. Explicit saved or alternative rule lists can be supplied.
Changing bands or rules through validated replacement rebuilds intervals and
creates derivative provenance. Direct interval replacement is prohibited.

Both classification interfaces reuse the existing engine and honor conversion
direction; the new class supplies approximation consent through its stored
policy. Ordinary schemes retain `allow_approx = FALSE`. Date classification uses
elapsed days and does not retain dates. Assignments store normalized definitions,
so retain the scheme separately for original units and conversion provenance.
See `?mixed_age_scheme` and [the implementation report](mixed_unit_scheme.md).

## Mapping mixed-unit schemes — integration 0.1.0.9010

Mixed-unit schemes are mapped through their already stored day intervals.
Mapping performs no conversion of source bands or observations and does not
compare or reconcile saved conversion policies. Exact day-coordinate agreement
does not establish that two duration policies or their associated values are
analytically compatible. Retain the schemes and assess that compatibility
separately before aggregation.
