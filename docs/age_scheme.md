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
Built-ins declare their domain from their cut points, have complete coverage
within that domain, and forbid overlap. EPA ends at 252 months; other built-ins
extend to infinity.

`validate_age_scheme()` validates structure, units, labels, bounds and metadata.
It cannot independently verify an external source. `verified = TRUE` requires
source, reference and version and records a verification claim.

## Identity, provenance and storage

`id` is the machine identifier and registry key; `name` is the display title.
`purpose` describes analytical intent. Optional `provenance` combines the issuer
and geographic context. `source` is the bibliographic citation, including table,
figure or page locators when needed; `reference` is its URL or DOI. `version`
identifies the edition. `publication_date` is NULL or a character date with known
precision: YYYY, YYYY-MM or YYYY-MM-DD. `verified` records the creator's
attestation and requires source, reference and version. `notes` contains general
explanations, approximations, qualifications and source inconsistencies.

The registry is a named list of complete scheme objects stored in
`inst/extdata/age-schemes.rds`. Keys must equal object IDs and be unique.
`data-raw/age-schemes.R` constructs the bundled definitions and generates that
artifact. Each scheme is the single source of its metadata and intervals.
`age_schemes()` returns the named list; `get_age_scheme(id)` selects one object;
`list_age_schemes()` derives a metadata table from the same objects.

All three functions read the selected file on every call. The option
`agecraft.schemes_file` selects a complete external RDS registry; NULL selects
the bundled file. Unreadable files, malformed objects and inconsistent keys
error. Files are not cached or silently substituted. Local lists and edited
schemes follow R value semantics; saving them requires an explicit `saveRDS()`.
An empty list is valid and yields an empty catalog with the same column types.
See [the catalog](age_scheme_catalog.md) for definitions and primary references.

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
