# agecraft 0.1.0.9023 (development version)

* Fix duplicate `trim` arguments when formatting age columns in data viewers
  and `dplyr::glimpse()`.
* Clarify age class and interval-definition accessor documentation.

# agecraft 0.1.0.9022 (development version)

* Combine `age()` and `calculate_age()` in one help topic, with a short
  choosing-a-function section and shared date calculation rules.
* Keep `as_age()` and `is_age()` on the shared page, move deprecated
  classification guidance to `age_group()`, and update reference navigation.
* Documentation only: function behavior and public interfaces are unchanged.

# agecraft 0.1.0.9021 (development version)

* Present scheme summaries with age-group labels, readable coverage statements,
  purpose, source and recorded verification status. Describe gaps, overlaps and
  inferred domains explicitly; show the saved policy for mixed-unit schemes.
* Preserve existing summary metadata and coverage fields, and add ordered
  `group_labels`. Full references, notes, provenance and conversion rules remain
  accessible through the returned summary list.
* Update scheme help and add regression coverage for readable output, coverage
  statements, metadata preservation and invisible print returns.

# agecraft 0.1.0.9020 (development version)

* Simplify `categorize_age()` to `ages` and `by`, with the explicit default
  `age_interval(by = 10, above = " +")`. Numeric widths and cut points use
  the interval constructor; existing default labels and matching are preserved.
* Give `age_group()` the same ten-unit default and remove its `intervals`
  alias without deprecation. Replace named `intervals =` calls with `by =`.
* Move boundary and formatting customization into `age_interval()` objects.
  Use `age_group()` for `multiple`, `convert_units`, and `allow_approx`;
  both ordinary interfaces return groups. Retrieve matched intervals with
  `interval_definitions(x)[as.integer(x)]` from a resulting group `x`.
* Share one help page between `categorize_age()` and `age_group()`, with
  guidance on choosing the convenience wrapper or advanced constructor.
  Update examples, vignettes, migration guidance, and regression coverage.
* Preserve date-classification output controls, deprecated wrapper behavior,
  mixed-scheme conversion rules, class representations, and accelerated matching
  through a shared internal classifier.

# agecraft 0.1.0.9019 (development version)

* Refine argument names for semantic clarity: `age(x, end, unit, ...)`
  replaces `y` with `end` in the generic and all five methods;
  `age_interval_to_char(intervals, ...)` replaces `groups`; and
  `valid_age_interval_symbol(labels)` replaces `x`.
* These are breaking changes for named and partial-name calls, with no
  transitional aliases. For example, replace
  `age(x = birth_date, y = diagnosis_date, unit = "year")` with
  `age(birth_date, end = diagnosis_date, unit = "year")`. Downstream wrappers
  and S3 methods must update their named forwarding and formals. Positional
  order, defaults, supported inputs and computational behavior are preserved.
* Retain polymorphic `x`, conventional external generic formals, comparable
  `x`/`y` interval operands, and classification `by`. Defer paired interval
  bound renaming because `lower`/`upper` already control regular generation.
  Record all 254 reviewed function bindings in `docs/argument-naming-audit.md`.
* Update constructor/help examples, README and Getting Started; correct older
  positional numeric-unit examples in the arithmetic vignette and regenerate
  the precomputed guides. Keep the existing class-centered help structure.

# agecraft 0.1.0.9018 (development version)

## Construction and classification

* Accept named numeric cut points in `mixed_age_scheme(by = ...)` for contiguous
  mixed-unit bands, with optional `labels`. Names identify boundary units.
  Automatic labels use completed ages or explicit right-open notation for
  fractional or misleading ranges. Preserve explicit bands, saved duration
  rules, normalized day intervals and all existing classification behavior.

* Make `age(x, y, unit, ...)` an S3 constructor. Name `unit` when supplying
  one for numeric ages; Date, POSIXct and POSIXlt inputs calculate fractional ages.
  Omitted reference values use today for Date input or the current instant for
  date-times. Use `as_age()` for conversion of existing ages and units.
* Make `age_group(x, by, ...)` an S3 constructor for numeric and unit-bearing
  ages, observed intervals, and existing character/factor labels. Date and
  POSIXct methods require a named `reference_date` and interval or scheme
  definitions. All methods return `agecraft_group` assignments, retain unused
  definitions and reject `output` overrides. Keep `intervals =` as an alias
  for `by`.
* Retain `calculate_age()`, `categorize_age()` and
  `categorize_age_from_dates()`, including their specialized output formats.
  Reuse the existing calendar, elapsed-time and classification engines; age
  precision, right-open interval boundaries and class representations are
  unchanged.

## API simplification and migration

* Rename `age_intervals()` to `interval_definitions()` to distinguish definition
  access from interval construction. Remove `group_intervals()` and
  `scheme_intervals()`; use the shared generic for intervals, assignments and
  schemes. Existing validation and metadata behavior is retained.
* Rename `age_schemes()` to `list_age_schemes()` to distinguish registry
  discovery from scheme construction. Preserve its named-list result and
  registry-loading behavior. These renamed/removed accessors have no aliases.
* Make `validate_age_scheme()` internal. Construction, registry loading and
  supported operations continue validating automatically.
* Keep `calc_age()`, `age_cat()` and `age.cat()` exported, but remove their
  standalone help topics. Find migration guidance in the shared
  `calculate_age()` / `categorize_age()` topic.
* Document pre-release compatibility changes and replacements in
  `docs/api-migration-0.1.0.9018.md`.

## Diagnostics and documentation

* Add `agecraft.missing_dates`, accepting `"warn"` (default) or `"error"`.
  Pairs with either or both dates missing count once after recycling. A single
  warning reports missing and reversed date-pair counts on separate lines;
  configured errors stop before returning a result. Date constructors,
  automatic units and date classification share the policy without duplicate
  warnings. Ordinary missing numeric ages are unaffected.
* Add `?agecraft_options` as the reference for all six session options, their
  defaults, overrides and restoration. Link affected function help to it.
* Audit all 26 help topics. Display small inputs, labels alongside interval
  bounds, assignments, and relevant results. Prefer `age()` and `age_group()`
  in ordinary examples while retaining specialized-interface examples. Use
  fixed dates, explain intentional warnings, and restore temporary settings.
* Synchronize the editable vignette sources and precomputed guides, update
  README workflows, and retain the reviewed API fixture for intentional changes.

# agecraft 0.1.0.9017 (development version)

* Give age, interval, group, scheme, and mixed-scheme classes separate help
  topics beside their constructors. Keep function help focused on inputs,
  conversion and validation requirements, and return values. Preserve detailed
  operation contracts on the class pages, with links in both directions.
* Reorder the ten vignettes to start with getting started, age measurement,
  class concepts, and a worked reporting analysis. Revise explanations and
  examples, including calendar age, data quality, and age-group terminology.
  Understanding age is now `v02-understanding-age`; the reporting workflow is
  `v04-age-workflow`.
* Maintain editable `.orig` vignette sources and precompute their `.rmd`
  counterparts. Save generated plots beside the vignettes, remove redundant
  background drafts and duplicate plot output, and update guide navigation.
* Update README, package-help links, and website reference navigation. Public
  functions, S3 registrations, and computational behavior are unchanged.

# agecraft 0.1.0.9016 (development version)

* Document standard R operations as prose on the age, interval, group, scheme
  and mixed-scheme class pages. Remove all 47 method-specific help aliases,
  including summary printing/formatting and internal interoperability entries.
* Reduce generated help topics from 28 to 23 and total aliases from 96 to 44.
  Find specialized arguments, return values and metadata rules through the
  class help; individual S3 implementation names no longer have help entries.
* Preserve all 33 public exports, 116 S3 registrations, function signatures
  and computational behavior. Update class links and documentation guidance.

# agecraft 0.1.0.9015 (development version)

* Organize display, coercion and summary help around age and interval classes;
  combine scheme inspection, formatting and citation help. Preserve existing
  help aliases and document specialized arguments and metadata behavior.
* Link the class overview, class contracts and workflow guides to the consolidated
  topics. Organize the website reference by measuring, defining, classifying,
  inspecting and comparing ages. Routine interoperability methods remain
  registered without separate public help pages.
* Preserve mixed-unit schemes and the R-devel interval data-frame fix when
  integrating the class documentation. The preceding registry simplification
  removes `list_age_schemes()`; use `age_schemes()` for scheme discovery.

# agecraft 0.1.0.9014 (development version)

* Accept the standard `validRN` argument forwarded by R-devel when converting
  age intervals inside `data.frame()`. Endpoint columns and row-name validation
  retain their existing behavior.

# agecraft 0.1.0.9013 (development version)

* Integrate the shared RDS registry and interval endpoint tables with mixed-unit
  duration schemes, saved conversion rules, optimized elapsed-age calculation,
  compiled interval classification and the precomputed Getting Started guide.
* Preserve both ordinary and mixed schemes in shared registries. Catalog views
  describe normalized coordinates; mixed schemes retain original bands and rules.
* Keep all fourteen bundled definitions and the compact provenance/date model.

# agecraft 0.1.0.9012 (development version)

* Add `as.data.frame()` for age intervals, returning paired `start` and `end`
  numeric bounds, `unit`, and assigned `label`. Preserve order, precision,
  gaps, overlaps, missing intervals and open ends. Unspecified units and
  unnamed categories use character NA values; empty input has typed columns.
* Base `data.frame()` expands interval arguments into endpoint columns. To
  retain a native interval vector column, create the table and then assign
  the vector with `$<-` or `[[<-`.

# agecraft 0.1.0.9011 (development version)

## Scheme objects and shared registries

* Store the bundled registry as a named list of scheme objects in RDS, with
  machine identifiers as list keys. `age_schemes()` returns the list for direct
  use and IDE completion. `list_age_schemes()` derives its table from objects.
* Select a complete shared registry with `options(agecraft.schemes_file = path)`;
  NULL selects the bundled file. Calls read and validate the selected file
  without caching. Local edits require an explicit save to publish them.
* Scheme metadata comprises identity, intervals and coverage policy, analytical
  purpose, combined provenance, citation, reference, edition, optional
  publication date, verification attestation and general notes. Partial dates
  retain their precision; source-field edits participate in derivative tracking.


# agecraft 0.1.0.9010 (development version)

## Parallel branch integration

* Consolidate validated age schemes and exact interval mapping with main's
  optimized elapsed-age calculations, compiled interval search and direct
  categorical construction.
* Retain mixed-unit duration schemes and their saved conversion rules alongside
  the unified `by` API, scalar widths, explicit cuts and default upper limit 80.
* Reconcile documentation, the reviewed API baseline and Getting Started's
  precomputed vignette source and generated output.
* Mapping mixed-unit schemes uses their stored day intervals exactly. It does
  not convert units or establish compatibility of different conversion policies.

# agecraft 0.1.0.9009 (development version)

## Additional published age schemes

* Add EPA childhood exposure (2005), National Academies DRI life-stage ages
  (2019 summary tables), Diaz et al. health-data disaggregation (2021), and
  WHO world standard population age bands (2001), bringing the catalog to 14.
* Preserve EPA's finite childhood domain and use months for EPA and DRI.
  Normalize the DRI infant bands to two six-month periods. Diaz et al. uses
  exact neonatal day boundaries and an explicitly documented 365-day year
  approximation thereafter. WHO population weights are not included.
* Existing scheme definitions and function signatures are unchanged. Catalog
  consumers must inspect each row's unit, coverage and normalization.

## Exact age interval mapping

* Add `map_age_intervals(source, target, unit = NULL)` to determine whether
  whole source intervals can exactly reproduce target age bands without gaps,
  overlap, or subdivision. Accept numeric cut points, character labels,
  interval vectors, age-group definitions and age schemes.
* Return normalized definitions and one mapping row per target, retaining
  original source positions, containment and partial overlap diagnostics,
  uncovered portions, complete coverage, candidate overlap and derivability.
  Distinguish unique, ambiguous and nonderivable targets; never select a
  mapping when multiple valid alternatives exist.
* Require matching age units (or explicit resolution of unspecified units).
  No conversions, statistical aggregation, new class or dependency are added.
* Document the new interface and grouped-data workflow; preserve existing
  public signatures and S3 registrations.

# agecraft 0.1.0.9008 (development version)

## Consistent interval construction

* Replace the named `age_interval(breaks = ...)` argument with `by`; existing
  paired-bound and positional calls remain valid. Explicit cut-point vectors
  retain their boundary semantics.
* A single positive `by` now specifies a regular interval width, using
  `lower = 0` and `upper = 80` by default, with an open-ended final interval.
  `categorize_age()` and `age_interval()` share this boundary generation.
  The default upper limit for categorization (including legacy wrappers)
  changes from 70 to 80; specify `upper = 70` for the previous bands
  (`.upper = 70` in `age.cat()`).
  For example, `age_interval(by = 5, upper = 85, unit = "year")`.

* Update the Getting Started vignette to introduce regular widths and custom
  cut points before supplied schemes. Update reference help, README and
  workflow vignettes to use the current API.

## Validated built-in age schemes

* Replace the legacy preset catalog with ten named schemes, including seven
  externally documented classifications and three Agecraft-defined schemes.
  Use `list_age_schemes()` to inspect their metadata and `get_age_scheme(id)`
  to retrieve the validated definition. Legacy numeric preset datasets and
  their aliases are removed; use `age_interval(by = ...)` for custom bands.
* Document source context, boundaries, labels, units and verification in the
  catalog and scheme-selection vignette.

## Validation

* Before the version bump, development and installed tests each passed 6,671
  assertions, with zero failures or warnings and one optional mudnester skip.
  R CMD check completed with zero errors, zero warnings and four unrelated
  notes. Examples and all nine vignette rebuilds passed.

# agecraft 0.1.0.9007 (development version)

## Mixed-unit duration age schemes

* Add `mixed_age_scheme()` as an age-scheme subclass with original endpoint units
  and separate, serialized fixed-duration conversion metadata. Reuse day-based
  ivs intervals, validation, classification, coverage and derivative tracking.
* Capture default conversion factors from units. The new scheme explicitly opts
  into duration approximations; ordinary scheme defaults remain unchanged.
* Support inspection, policy/band replacement and date classification using
  elapsed days without retaining birth or reference dates.

* Integration validation for 0.1.0.9007 passed 6,845 development assertions,
  installed tests, examples and vignette rebuilds. Package check reported zero
  errors and warnings, with three existing development/dependency/compiler notes.
  Refreshed mixed-scheme benchmarks preserve the newer classification engine;
  initial branch measurements are archived separately.

# agecraft 0.1.0.9006 (development version)

## Existing-age classification and elapsed-age performance

* `categorize_age()` constructs categorical assignments directly from integer
  group identifiers, avoiding observation-sized label vectors and repeated
  factor construction. Disjoint numeric classification shares the compiled
  binary interval search used by `categorize_age_from_dates()`.
* Matching retains exact left-closed, right-open boundaries, fractional ages,
  missing values, unused levels, ordered-factor behavior, interval definitions,
  observation units and names. Overlapping definitions, interval observations
  and unmatched-value diagnostics retain the general classification path.
  Current scheme definitions are validated on each call; no validity cache is
  introduced for mutable S3 objects.
* `calculate_age()` uses vectorized seconds arithmetic for ordinary Date and
  POSIXct inputs in seconds, minutes, hours, days and weeks. Fractional Date
  rounding, time-zone/DST conventions, recycling, reversed-date handling and
  numeric, age and units outputs are preserved. Date/time subclasses retain
  `difftime()` dispatch. Calendar year/month calculations are unchanged.
* On the investigation host, classification of one million ages into five-year
  groups with the default unmatched-value policy decreased from 254.9 to
  43.9 ms; cumulative R-visible allocation decreased from 210.5 to 11.5 MiB.
  With unmatched values allowed, time decreased from 125.6 to 45.0 ms and
  allocation from 118.3 to 11.5 MiB. Numeric day/week calculations for 100,000
  dates decreased from approximately 2.47 to 1.98 ms, with allocation falling
  from 9.54 to 6.49 MiB. These are host-specific measurements, not guarantees.
* Added 72 regression assertions, 1,914 complete-result differential comparisons,
  profiling evidence, 206 paired scaling cases through ten million observations,
  external package comparisons, peak-memory measurements, six reports and
  resumable reproduction scripts under `benchmarks/elapsed_and_classification/`.
  Arithmetic classification was rejected after decimal-boundary errors; elapsed
  arithmetic remains in R rather than adding another compiled calculation engine.
* Integration checks for version 0.1.0.9006 passed 6,137 installed assertions,
  examples and all nine vignette rebuilds. Package check reported zero errors,
  zero warnings and the two previously recorded dependency/compiler notes;
  one optional mudnester test was skipped.
* Public function signatures, formal classes, metadata, unit-conversion policies,
  interval semantics and runtime dependencies are unchanged. Source builds
  exclude the `.git` file used by linked Git worktrees.

# agecraft 0.1.0.9005 (development version)

## Scheme overlap permission and completeness

* Replace `type = "partition"` with `allow_overlap = FALSE` (the default),
  and `type = "classification"` with `allow_overlap = TRUE`. The new constructor
  argument, scheme field and registry column are logical; NA is rejected.
  Gaps are allowed independently. No `type` argument alias is retained.
* Scheme summaries report calculated `complete`; the duplicate `covered` field
  is removed. Use `summary(scheme)$complete` in existing code.
* Saved development schemes with the old `type` field remain readable without
  inspection changing them. Validated edits write the new policy field; schema
  conversion alone does not create derivative ancestry.

## Bare interval inspection

* Removed Agecraft's `as.character.ivs_iv()` and `summary.ivs_iv()` methods.
  Ordinary ivs objects use dependency/base behavior; with the current
  dependencies, bare `as.character()` and `summary()` are unsupported. Use
  `format()` to inspect their boundaries. Code relying on the former output may
  need adaptation. Agecraft interval character labels and coverage summaries
  retain their class-specific methods. The removed summary could misrepresent
  a unique-interval count as a Date for Date-backed intervals.

## Shared interval scheme architecture

* New age schemes inherit from `agecraft_interval_scheme` after
  `agecraft_scheme`. Citation, overlap inspection and validated replacement
  share parent methods. Stored fields, public signatures, interval and group
  classes, classification, units and provenance rules are preserved.
* Older schemes without the parent retain concrete method compatibility;
  inspection does not upgrade them and edits preserve their class vector.

# agecraft 0.1.0.9004

## Performance benchmarking and optimization

This development version integrates the `benchmarking` branch. It adds a
reproducible performance baseline, two measured optimizations, regression tests,
and cross-platform validation. Public functions, arguments, class representations,
calendar and interval semantics, approximation controls, and dependencies are
unchanged by this performance work.

### Calendar ages and category assignments

* `categorize_age_from_dates()` combines calendar age calculation and disjoint
  interval matching for supported year/month workflows. It avoids intermediate
  age vectors and repeated categorical reconstruction while retaining interval
  definitions, labels and observation units.
* The existing staged workflow remains the reference and fallback for overlapping
  definitions, elapsed units, unsupported dates and diagnostic cases. Leap-day
  policies, fractional precision, exact half-open boundaries, missing values,
  recycling rules and warning/error behavior are preserved.

### Age-unit conversion

* Conversion of supported age vectors reuses a zero-offset scale obtained from
  `units`, avoiding per-observation conversion setup. There are no hard-coded
  calendar conversion factors, persistent caches or new compiled dependencies.
* Scalar, empty, nonstandard-unit and unsupported conversions keep their existing
  path. Month/year approximation still requires explicit consent. All 49 supported
  unit pairs matched the original conversion, including raw double representations,
  across 2,009 edge and random values.

### Measured results

Paired measurements on the development host include complete public workflows:

| Workflow | Observations | Before | After | Speedup | R-visible allocation reduction |
| --- | ---: | ---: | ---: | ---: | ---: |
| Calendar date classification | 1,000,000 | 230.32 ms | 106.73 ms | 2.16x | 81.1% |
| Calendar date classification | 10,000,000 | 3.13 s | 1.21 s | 2.58x | 81.1% |
| Day-to-hour age conversion | 100,000 | 1.165 s | 3.17 ms | 367x | 30.6% |
| Mixed-unit classification | 1,000,000 | 11.71 s | 155.58 ms | 75x | 11.7% |

These are host-specific measurements collected with version 0.1.0.9003 before
this integration/version increment. R-visible allocation is cumulative allocation,
not peak memory or total native allocation. Important acceptance cases use ten
measured iterations; the ten-million-row date and million-row unit-reference cases
use three to bound runtime. GC-sensitive timing variation in unchanged operations
is documented in the full report; no uniform speedup is claimed for every operation.
The optimized unstripped native library increased by 76,384 bytes (6.6%).

### Benchmark infrastructure and validation

* `benchmarks/` contains permanent runners, reproducible fixtures, profiling tools,
  raw CSV/RDS measurements, environment and source metadata, figures and reports.
  The final sweep preserves all 898 baseline cases and adds ten arithmetic cases,
  for 908 measurements across 100–1,000,000 observations and 5–1,000 categories.
  Date-specific acceptance tests additionally reach ten million observations.
* Correctness coverage includes randomized equivalence, leap/calendar boundaries,
  exact interval membership, missing and empty inputs, unit policies, metadata,
  diagnostics and compatibility. The completed implementation passed 5,803
  assertions with no failures or warnings and one optional mudnester skip.
  Package checks passed with zero errors and warnings and two pre-existing notes;
  examples and all nine vignette rebuilds passed.
* CI passed on Linux release, oldrel-1 and devel, macOS release and Windows release.
  CI checkout now excludes already-build-ignored reference PDFs with filenames
  incompatible with Windows, using a checkout-scoped Git configuration override.
  Reference documents were not renamed or restructured.
* Benchmark dependencies remain development-only and `benchmarks/` is excluded
  from source packages. Results, methodology, limitations and future opportunities
  are preserved in `benchmarks/reports/performance_summary.md`.

# agecraft 0.1.0.9003

## Breaking changes

* Formal S3 classes are package-prefixed: `age` becomes `agecraft_age`,
  `age_interval` becomes `agecraft_interval`, `age_group` becomes `agecraft_group`,
  and `age_scheme` becomes `agecraft_scheme`. Summary classes become
  `agecraft_summary_age`, `agecraft_summary_interval`, and `agecraft_summary_scheme`.
  Public function names, arguments, data representations and ordinary type labels
  are unchanged. User-written S3 methods and direct class-string checks must use
  the new identifiers; prefer public predicates. Rebuild saved objects using the
  producing version and public constructors, including nested interval definitions.
  Old class tags are not retained as parents or registered methods. There is no
  automatic migration layer.

* Consolidate ordinary classification on `categorize_age()`; remove the older
  classification generic, its methods and current reference help without a
  deprecation period, as authorized before general use.
* Numeric `as_age_interval()` input now uses consecutive boundaries only. A
  finite last cut is exclusive; specify `Inf` for an open-ended top band. One
  numeric boundary now errors; empty input stays empty. Character completed-age
  labels and scalar classification widths retain their documented meanings.

# agecraft 0.1.0.9002

* Add `age_intervals()` for validated definition access across intervals,
  assignments and schemes; retain both class-specific accessors without warnings.
* Add read-only `units()` methods for the four classes, returning symbolic units
  (NULL when unspecified). Group units describe definitions, not observations.
* Add fractional-age statistics and interval coverage summaries with readable
  print methods, and a concise scheme formatter. Interval summaries intentionally
  change from a numeric vector to a list retaining Min, Max and Unique_n fields;
  bare ivs summaries are unchanged. Explicit summary digits affect printing only.

# agecraft 0.1.0.9001

* Complete the function-by-function review of 30 exports and 104 registered
  S3 methods. Record class behavior, interoperability boundaries, compatibility
  implications and generic-integration recommendations under docs/.
* Correct character interval parsing to retain complete numeric boundaries,
  including single-age labels longer than three digits. Values in character
  labels must be below `2^53` to preserve exact whole-age boundaries; larger
  values now error instead of being truncated, rounded or becoming infinite.
  Colon-separated labels remain unsupported; the help no longer advertises them.
* Preserve inherited observation units in `categorize_age(output = "interval")`
  when supplied intervals have no unit. Explicit definition units and coordinates
  remain unchanged, including with `convert_units = "group_to_age"`. Code that
  expected unitless output from unit-bearing observations must account for the
  retained unit.
* Remove the unintended `optional` column from scheme data-frame conversion.
  `optional` controls column-name checking rather than becoming table data.
  Consumers of the previous seven-column schema must use the six documented
  group columns. Scheme metadata remains attached separately.
* Explain that base factor conversion of ages uses displayed labels and can
  merge distinct fractional values; use `factor(as.numeric(x))` for stored values.

# agecraft 0.1.0.9000

* Use cli for package-owned errors, warnings and existing informational notices.
  Invalid age values and interval bounds, reversed date pairs and classification
  failures include bounded offending indices and corrective guidance. Existing
  condition metadata, validation rules and calculation policies are retained.
* Add condition classes for invalid ages, invalid intervals and guarded unit
  conversions. Exact text/layout and simpleError/simpleWarning inheritance change;
  existing classification and scheme condition classes remain available.

# agecraft 0.1.0

- Move dplyr from Imports to Suggests and remove unused namespace imports.
  It remains optional for the workflow vignette and interoperability tests;
  Agecraft runtime functions do not require it.

- Replace the validation dependency with checkmate. Date-pair validation in
  `calculate_age()` accepts the same inputs and runs at the same point. Invalid
  pairs now produce a checkmate diagnostic naming Date/POSIXct compatibility
  (`is.Date` / `is.POSIXct`); errors no longer inherit `assertError`.

- Complete the release documentation audit: register a cultural/measurement
  background vignette with restored citations, correct introductory examples
  and diagnostic defaults, expand help navigation, and add contribution guidance.

- Clarify validated table binding and the metadata limitations of direct
  data.table binding and native interval record columns. Correct the interval
  coercion help title to distinguish definitions from age-group assignments.

- Speed up numeric-age matching against disjoint intervals with a sorted
  boundary search and exact exclusive-end checks. Retain ivs matching for
  overlaps, missing definitions, and interval-valued observations. Existing
  units, diagnostics, category order, and output contracts are unchanged.

- Unmatched classification now warns by default. Set
  `options(agecraft.classify.unmatched = "allow")` to opt out, or `"error"`
  for strict classification. Diagnostics distinguish outside-domain ages from
  within-domain failures, respect explicit scheme domains and conversion
  coordinates, and exclude missing inputs. Multiple-match errors count affected
  observations; membership and output policies are unchanged.

- Add `categorize_age_from_dates()` for birth/reference date pairs and a scheme
  or interval definition. Calculate fractional ages directly in the definition's
  unit, preserving existing leap-day, missingness, overlap, and output policies.
  Reference dates are explicit; unitless intervals require an explicit unit.

- Scheme construction now warns about overlaps and incomplete explicit-domain
  coverage. Use `warn_overlap = FALSE` or `warn_incomplete = FALSE` for
  intentional conditions; preferences persist through edits. Meaningful edits
  also warn, while routine validation and inspection remain quiet. Inferred
  domains do not trigger coverage warnings; partition overlap errors remain.

- Add `has_overlaps()` methods for age intervals and schemes. Adjacent
  right-open intervals do not overlap; duplicate and nested intervals do.
  Missing intervals are ignored. Reuse the existing overlap algorithm for
  scheme validation without changing its policies.

# agecraft 0.1.0.9025

- Add a right-margin table of contents to each HTML vignette, with an in-flow
  layout on narrow screens and in print. Rename vignette 02 to
  `v02-age-workflow` and organize it into a quick workflow and a deeper analysis
  covering fractional ages, schemes, provenance, and a frequency table of age groups.

- Clarify that age intervals and schemes may overlap, that completeness is
  relative to an explicit or inferred domain, and that a mathematical partition
  requires both complete coverage and non-overlap. Preserve existing validation
  policies, metadata and classification behavior; document the distinction from
  the existing `type = "partition"` policy, which permits gaps.
- Rename the eight vignettes with letter-prefixed sequence numbers (`v01` through
  `v08`) to preserve reading order and satisfy installed-document filename rules.
  Update README links, cross-vignette links and direct vignette references.
- Replace the public-health introduction with `v02-age-reporting-workflow`, a
  connected surveillance reporting example covering event-date choice, date
  review, interval definitions, reusable schemes, coverage checks, record
  accounting, empty groups and interpretation of counts. Use age-group and
  age-interval terminology consistently and dplyr pipelines, including
  `case_when()` and `count(.drop = FALSE)`. Add dplyr to Suggests for the vignette.
- Explain legacy event-date selection and the proposed calculated case counting
  date using CSTE guidance; retain onset as the worked example's age reference.
- Align age-display tests with parenthesized units, accepting optional spacing
  before the vector length. Refresh generated reference documentation.

# agecraft 0.1.0.9024

- Add `age_group-class` and `agecraft-classes` help topics. Clarify that
  `age_group()` constructs category assignments together with their interval
  definitions, and link constructor and package help to the class references.
- Simplify `age_scheme()`: infer the domain from the interval span by default,
  retain explicit domains for intended coverage, and calculate read-only
  completeness. Remove `complete` arguments from calls; use
  `isTRUE(summary(scheme)$complete)` to require coverage. Summaries distinguish
  inferred domains with `domain_inferred`. Metadata arguments after `domain`
  move one position left; name them explicitly. Clarify organization versus source.
- Reversed date pairs in `calculate_age()` return `NA` and warn once with the
  affected count instead of stopping by default. Set
  `options(agecraft.end_before_start = "error")` to retain strict validation.
  This also applies to `calc_age()` and `age_auto_unit()`.
- Add session defaults `agecraft.display.fractional = FALSE`,
  `agecraft.compare.ambiguous = "allow"`, and
  `agecraft.classify.unmatched = "allow"`. Explicit display/comparison arguments
  override their options; unmatched diagnostics exclude missing input ages.
- Add `as.character()` for age vectors, showing completed units by default or
  stored fractions with `fractional = TRUE`, without unit suffixes. Names and
  missing values are preserved.
- Show the age unit in parentheses in console type headers, for example
  `<age (year)[3]>`, while retaining square brackets for the vector length.
- Number all eight vignette titles and index entries in the intended reading
  order, from getting started through interval comparisons. Number filenames
  as well so the installed HTML vignette index uses the same order. Direct
  vignette names and HTML links now include the numeric prefix.
- Expand the example script with calendar/elapsed-age timing comparisons and
  optimized development loading. Ignore locally compiled native libraries and
  object files under `src/`.
- Refresh the package description and contributor documentation guidance.

# agecraft 0.1.0.9023

- Speed up completed and fractional calendar-year and calendar-month
  calculations in `calculate_age()` with a vectorized RcppDate backend.
  Elapsed-time calculations use the full time of day supplied in `POSIXct`
  inputs.
- Add `calculate_age(leap_day = "feb28")` to count the yearly anniversaries of
  February 29 births on February 28 in non-leap years. The default uses
  March 1. The selected anniversary applies to both completed and fractional
  years.
- Restore the package overview help topic and add the agecraft logo. Update
  the README badge and clarify calendar-day terminology in the age calculation
  help.
- Rework the age-groups vignette around an example reporting workflow, and
  revise the getting-started, classes, and public-health guides. Expand the
  example script with scheme catalogue and interval overlap examples.
- Update the build script to regenerate documentation and build source and
  binary packages.

# agecraft 0.1.0.9022

- Add `age_interval(breaks = cuts)` for adjacent age bands. Each consecutive pair
  defines one right-open interval, with no appended boundary. Include `Inf` for
  an open-ended final band. Existing paired-bound calls and legacy numeric
  `as_age_interval()` conversion remain unchanged. Help, README and vignettes
  introduce the cut-point form and explain the finite-final-cut distinction.

- Add a conceptual guide to age values, interval definitions, assigned groups
  and schemes, including fractional precision and calendar-age semantics.
- Add a worked guide to selecting age intervals or schemes for an analysis.
  Expand interval-comparison examples to explain containment, overlap,
  crosswalks, coverage and the limits of allocating aggregate counts.
- Revise vignette titles, examples and explanations for the current class names
  and cut-point constructor; remove the superseded age-and-age-interval guide.
- Clarify that `age_interval` is an S3 subclass of `ivs_iv`, and that classification
  accepts supported `units` objects and performs explicit unit conversion.
  Describe default classification results as `age_group` ordered factors with
  definitions available through `group_intervals()`. Give deprecated wrappers
  accurate return documentation without unsupported output options.
- Refresh the README, package badges and example script. Expand contributor
  guidance for class references, connected examples and reader-focused vignettes.

# agecraft 0.1.0.9021

## Breaking changes: age intervals and assigned groups

- Rename the interval class and constructor from `age_group` to `age_interval`. Use `as_age_interval()`, `is_age_interval()` and `compare_age_intervals()` instead of `as.age_group()`, `is.age_group()` and `compare_age_groups()`. Formatting helpers use `age_interval_to_char()` and `valid_age_interval_symbol()`.
- Reuse `age_group` for categorical assignments, replacing `age_category`. Construct assigned groups with `age_group(labels, intervals)` and identify them with `is_age_group()`. `categorize_age()` returns this ordered-factor subclass by default; `output = "interval"` still returns age intervals.
- Retrieve assignment definitions with `group_intervals()` instead of `category_groups()` or the phase-one `category_intervals()`. Use `scheme_intervals()` instead of `scheme_groups()` for scheme definitions. Schemes and assignments take and store `intervals`; `age_cat_iv()` also uses `intervals` as its second argument.
- Reconstruct saved objects from earlier versions before use. Old ivs interval records carrying the `age_group` tag are rejected by assignment methods with migration guidance. Removed function names are not retained as aliases; the dataset aliases listed above remain available.

Interval boundaries, numerical calculations, classification rules, factor codes, labels, unit handling and scheme provenance retain their existing behavior. Reference help, vignettes, method registrations and tests use the final names. The migration guide documents script and saved-object changes; a separate `tarr.pop` migration plan identifies downstream call sites and safeguards.

This version is the first distinct development version for the completed refactor. Downstream packages can require `agecraft (>= 0.1.0.9021)` rather than relying on 0.1.0.9020, which was also used before and during the transition.

# agecraft 0.1.0.9019

- Print age-group class, common unit and vector length in a header, without repeating units on each interval. `format()` now returns interval labels without unit suffixes.
- Scheme summaries now print provenance and coverage clearly while retaining existing list fields (with a new `summary_age_scheme` class). The standard `utils::toBibtex()` generic exports scheme metadata and derivative ancestry without inferring authors or publication years.

## Age-category assignments

- Show class, length and definition unit when printing age categories; add vctrs full and abbreviated type descriptions using definition units.
- Return `age_category`, an ordered-factor subclass, from `categorize_age()` factor output. Retain readable labels and a level-aligned `age_group` definition available through `category_groups()`; matching policies and interval output are unchanged.
- Add `age_category()` and `is_age_category()`. Preserve unused categories on subset; explicit `droplevels()` removes levels and intervals together. Support validated relabeling, replacement, repetition, concatenation, comparison and vctrs slicing/casting/binding.
- Require matching ordered bounds, labels and definition units when combining. Normalize conflicting cosmetic symbols to package defaults; reject implicit merging and reordering. Original exact ages and scheme provenance are not stored.
- Keep the legacy observation `units` attribute separate from definition units and drop it when combined inputs differ. Document base factor coercion/binding limitations, explicit conversions, and the intentional default subclass change.
- Add contract tests, generated help and the age-categories vignette.
- Validation at 0.1.0.9019: all 3,178 assertions passed with no failures or warnings and one optional mudnester skip. R CMD check completed with 0 errors, 0 warnings and 0 notes, including installed tests, examples and vignette rebuilds.

# agecraft 0.1.0.9018

- Show standalone age headers as `<age [year][6]>`, separating the class and unit with a space and square brackets. Tibble headers remain `<age-year>`; stored values and metadata are unchanged.

- Abbreviate age tibble column headers as `<age-year>`, `<age-month>`, etc. Standalone printing and stored class/unit metadata are unchanged.

## Age arithmetic

- Support addition and subtraction of plain numeric offsets in an age vector's unit, and numeric plus age. Preserve fractional precision, names, class and unit metadata; reject negative or infinite age results rather than clamping.
- Support age plus age by converting the right operand to the left operand's unit. Exact elapsed-unit conversions are automatic. Calendar conversions, including month/year, still require explicit `as_age(..., allow_approx = TRUE)` before addition. Result units depend on operand order; existing common-type, concatenation and comparison rules remain unchanged.
- Leave age minus age, numeric minus age, multiplication, division, sums, logarithms and exponentials unsupported. Age-group and scheme arithmetic remain outside the contract.
- Add unit-preserving medians and verify existing rounding, absolute values, means and extrema. Preserve missing values and vctrs recycling rules; reject invalid infinite extrema from empty or all-missing inputs with removal.
- Complete the arithmetic implementation plan with regression tests for central validation, conversion safeguards, vector sizes and half-open classification boundaries after arithmetic. Update help, README, vignette and API policy.
- Validation before this version increment: 3,091 assertions passed with no failures or warnings and one optional mudnester skip. Package check completed with 0 errors, 0 warnings and 0 notes, including installed tests, examples and vignette rebuilds. Tests and package check were not rerun for this version bump.

# agecraft 0.1.0.9017

- Print `age` units once in the class or tibble column header. `format(age)` now returns numeric strings without unit suffixes, including when `fractional = TRUE`; stored precision and units are unchanged.

## Optional mudnester catalogue interoperability

- Add `import_mudnester_scheme(id)` to convert exact upstream catalogue IDs into validated Agecraft schemes with `mudnester_` identifiers. Preserve numeric boundaries, fractional precision, category order, labels and year/day units. Validate catalogue schema, breaks, labels and band counts; report missing dependencies, unknown IDs and malformed definitions with actionable errors.
- Add `mudnester_catalogue()` for structured upstream provenance, installed package snapshot versions and known issues. Imports remain unverified; package snapshots are distinct from unknown external guidance editions. Preserve missing source information without inferring organizations or authority.
- Warn about known label/boundary inconsistencies, approximate neonatal year coordinates, illustrative definitions, missing source URLs and applicability. Import faithfully without corrections: numerical completeness does not establish clinical applicability or eligibility. Ordinary edits retain existing derivative tracking.
- Add attributed offline fixtures, optional installed-catalogue parity tests, generated help, vignette examples and provenance/policy documentation. Feature validation passed the full suite and package check before this version-only update; tests and package checks were not rerun for the bump.

# agecraft 0.1.0.9016

## Classification documentation and regression coverage

- Clarify that identical intervals overlap and are invalid in partitions, while classifications permit them as separate categories with distinct labels. All schemes require unique, nonblank labels; bare age-group naming rules are unchanged. Explain all-membership output, explicit first/last selection, interval ordering, half-open boundaries and coverage with runnable examples.
- Clarify that the `units` attribute on classification factors records the original observation unit, not the category boundaries or a physical unit for factor codes. Explain comparison units, the limits of factor metadata, and how to retain scheme-unit intervals. Add a day-based scheme/hour-based age example.
- Regenerate function help and add 124 focused regression assertions covering duplicate memberships, labels, exact ties, coverage gaps, factor-unit metadata, equivalent inputs, missing/empty observations and scheme-unit interval outputs. Targeted tests passed 1,830 assertions with no failures, warnings or skips; the age-schemes vignette rendered successfully. Production behavior and public APIs are unchanged.

# agecraft 0.1.0.9015

## Validation performance

- Detect Boolean scheme overlap by sorting temporary start coordinates and comparing each with the maximum preceding end, avoiding quadratic-size overlap enumeration. Exact half-open comparisons, category order and `ivs` domain-gap detection are unchanged.
- Reuse the validation assessment in scheme summaries instead of computing coverage twice. Public validation still returns its input invisibly. No public APIs, representations, dependencies or development version changed.

## Lightweight derivative provenance

- Track ordinary scheme edits through `$<-`, `[[<-` and atomic `[<-` replacement. Exact substantive comparisons include ordered labels; title, notes and cosmetic formatting preserve status. First changes record protected `derived_from` identity/source metadata and a local `_derived` ID; verification and inherited version are cleared. Later edits retain ancestry. Source/identity edits also clear verification. Recursive replacement is explicitly rejected.
- Keep catalog/original copies independent and accept older serialized schemes without invented ancestry. No snapshots, full histories, dependencies or development-version increment are introduced. Invalid edits now fail on assignment; use batch edits when policies and groups must change together.

## Floating-point precision documentation

- Document retained double-precision conversion and classification behavior: near-boundary results can depend on conversion direction. Recommend consistent units and explain that `convert_units = "none"` avoids additional conversion but cannot recover earlier precision loss. Add the 11-second example and focused regression tests; half-open semantics have no implicit tolerance. No numerical algorithms, public APIs, dependencies or version changed.

## Complete scheme interval validation

- Validate the actual stored `age_group` record inside schemes, including its display symbols, field layout, endpoints, units and category metadata. Missing or malformed display metadata now errors during construction or revalidation, rather than failing later during classification or slicing.
- Reuse constructor checks with actual metadata instead of defaults. Valid custom display strings, fractional intervals, legacy schemes, coverage policies and the existing S3/ivs representation are unchanged. Structural validation does not independently verify source provenance.

## Dimensional validation

- Validate the full unit expression before converting or classifying ages in `as_age()`, `categorize_age()`, `age_cat_iv()`, and `classify_age_scheme()`. Compound, squared, inverse, dimensionless, non-time and unsupported expressions now fail with an informative error, including empty or missing quantities. Matching a numerator to the group unit no longer bypasses validation.
- Share the supported simple time-unit and alias contract with the `age()` constructor. Valid time quantities, precision, missingness, explicit conversion options and calendar approximation safeguards retain their behavior.

## Calendar conversion safeguard

- Month/year conversion in either direction now requires `allow_approx = TRUE` in `as_age()`, `categorize_age()`, `age_cat_iv()`, and `classify_age_scheme()`. This intentional compatibility change prevents silent boundary changes between calendar age coordinates. Opting in preserves numerical conversion behavior; exact calendar classification requires age calculation from the original dates directly in the scheme's unit. Matching units and elapsed-time conversion behavior are preserved.

## Reusable age schemes

- Add the S3 `age_scheme` metadata object containing existing `age_group` intervals, with validated category names, time units, provenance, partitions, domain coverage and completeness claims. Add identification, validation, group access, printing, summary, and data-frame inspection interfaces.
- Allow schemes in `categorize_age(..., by = scheme)` while preserving existing factor/interval outputs, overlap policies, conversion rules, and legacy inputs.
- Add `classify_age_scheme()` for every membership in overlapping classifications, preserving original observation/category indices and distinct missing/unmatched statuses. Unit-bearing schemes require unit-bearing observations.
- Add an age-schemes vignette with user-defined partitions, illustrative overlaps, and legacy reporting definitions. No newly verified WHO/CDC definitions or downstream population-array integration are included in this increment.

# agecraft 0.1.0.9014

## Documentation and examples

- Update the package Description to summarize fractional age calculation, explicit units, named interval groups, classification, and range comparisons.

- Refresh README around the current date-to-age-to-named-category workflow, documenting fractional ages, output choices, both classes, conversion rules, interval analysis, automatic reporting units, and migration paths.

- Add a beginner-friendly introductory vignette covering the age class, calculation from birth and reference/event dates, selectable units, all three output formats, supplied group definitions, named and fractional groups, frequency tables, and explicit unit conversion. Link the guide from README.

- Add a companion class guide using a shared fictional visit data frame to explain age construction and calculation, precision versus display, extraction, unit conversions, vector operations, interval definitions, names, classification, factor and interval outputs, and interval comparison functions.

- Verify both new vignettes render and are included in the built source package. Execute all 10 README workflow example blocks and verify local documentation links. This increment updates documentation and package metadata; calculation and class behavior remain as introduced in 0.1.0.9013.

# agecraft 0.1.0.9013

## Date calculation returns age vectors

- Change `calculate_age()` to return the fractional `age` class by default. Add `output = c("age", "units", "numeric")`: `units` preserves the previous completed-age units output and `numeric` returns completed ages as doubles. `as.numeric()` on the default result now extracts fractions; `as.integer()` extracts completed units. This is an intentional development API change.
- Calculate fractional years using completed birthdays plus elapsed civil days between consecutive birthdays, and fractional months using calendar month anniversaries. Anchor both anniversaries to the original birth date. Preserve March 1 for leap birthdays in non-leap years and end-of-month rollback for shorter months. Calendar calculations use the start time zone and ignore time of day; finer units retain fractional elapsed time, including daylight saving.
- Preserve the completed-unit output formats of `calc_age()` and `age_auto_unit()`. Document migration choices and end-to-end fractional named-group classification.

## Fractional age vectors

- Add the numeric S3 `age` class using vctrs, with fractional precision and one explicit time unit per vector. Export `age()`, `as_age()`, and `is_age()`. Normalize common time-unit aliases; reject negative, infinite, nonnumeric, multidimensional, and unsupported-unit inputs while retaining missing ages.
- Display completed whole units by default without truncating stored values. Use `format(x, fractional = TRUE)` for fractional display, `as.numeric()` for full-precision extraction, and `as.integer()` for completed units.
- Preserve units, names and precision through vector slicing, sorting, repetition, concatenation, casts, and data-frame binding. Combining and comparing age vectors requires matching units; bare numbers are not implicitly combined.
- Convert numeric ages and time-units vectors with `as_age()`. Require explicit unit conversion and guard approximate month/year-to-finer-unit conversions with `allow_approx`. Means, extrema and rounding retain the class; unsupported arithmetic and mathematical transformations require explicit numeric extraction.
- Integrate `age` vectors with `categorize_age()` and `age_cat_iv()`, including fractional named groups, unit alignment, missing and unmatched observations, and interval output. Classification always uses the stored fractional values.
- Document numeric construction, date-based calculation, display, extraction, and the distinction between calendar fractions and approximate unit conversions.
- Add regression coverage for class validation, precision, display, metadata, conversions, calendar fractions, elapsed time, output options, compatibility, missing and empty inputs, and named-group classification. All 416 assertions pass. The 0.1.0.9013 built-package check, examples and vignettes pass with zero errors and warnings; remote clock verification produces one environment note.

# agecraft 0.1.0.9012

## Fractional age groups

- Allow fractional nonnegative endpoints in `age_group()`, internal construction, numeric `as.age_group()` cut points, interval conversion, and casts. Preserve bounds without rounding; retain validation of negative, reversed, infinite, and incompletely missing bounds.
- Display intervals with fractional endpoints using explicit right-open notation, such as `[0, 0.077)`, while preserving existing whole-number age labels. Fractional numeric widths and cut points also work in `categorize_age()`. Legacy character input continues to describe whole completed ages.

## Named categories

- Support reading, assigning, and clearing category names with `names()`. Preserve names through slicing, sorting, repetition, concatenation, data-frame binding, casts, and conversion of existing age groups. Names do not affect interval equality or ordering; interval set operations discard names because they may create different intervals.
- Use nonblank category names as ordered-factor labels in `categorize_age()` and `age_cat_iv()`, and as labels in `generics::as.factor()` and `generics::as.ordered()`. Missing or blank names fall back to interval labels. Reject label collisions between distinct intervals to prevent silent merging of factor levels. Preserve chronological level ordering and existing handling of missing, unmatched, and multiply matched observations.
- Preserve matched category names in `categorize_age(output = "interval")`. Character conversion continues to describe interval boundaries.
- Add examples for approximate neonatal, infant, toddler, and young-child groups. Explain that sub-year classification requires fractional input ages; `calculate_age()` and `age_auto_unit()` still return completed units. No new calendar-year convention or mixed-unit representation is introduced.

## Validation

- Add regression coverage for exact fractional boundaries, half-open matching, missing and unmatched ages, interval operations, named factor labels, label collisions, metadata preservation, and unchanged whole-number behavior.
- Full suite: 307 passing assertions. Built-package check, examples, and vignettes pass with zero errors and zero warnings; remote clock verification is unavailable in the restricted environment and produces one check note.

# agecraft 0.1.0.9011

## Public interface

- Add exported `age_group(start, end, unit = NULL, below = "0-", sep = "-", above = "+")` for direct construction from whole-number bounds. Gaps and overlaps are retained. Intervals include the lower bound and exclude the upper: `[1,5)` prints `1-4`. Only upper bounds may be infinite; fractions are rejected without rounding. A scalar end is recycled to the length of start.
- Add `output = c("factor", "interval")` to `categorize_age()`. The default remains an ordered factor. Interval output returns a matched `age_group` for each observation, preserving input order, repeated assignments, missing and unmatched observations, and the grouping definition's units.
- Expose `multiple`, `convert_units`, and `allow_approx` through `categorize_age()`, and support interval inputs with complete-containment matching. Numeric cut points inherit input age units. Overlap resolution uses sorted group order. `age_cat_iv()` remains available with its existing API.
- Retain `age_cat()` with a real once-per-session deprecation warning. `calc_age()` and `age.cat()` retain once-per-session messages; all legacy guidance now directs users to `calculate_age()` or `categorize_age()`. Wrappers remain available through the next non-development release; removal requires a later announced breaking release.

## Presets and script migration

- Include the targeted `tools/migrate-age-groups.R` helper in the installed package. Preview replacements of code references before writing; writes keep `.bak` backups and refuse to overwrite existing backups. Preserve comments, strings, tabs, and Windows line endings. Flag strings, local bindings, member names and other package namespaces for manual review. This helper operates on R scripts and does not perform a general rage migration.

## Automatic age units

- Add `allowed_units` to `age_auto_unit()` to opt into weeks while preserving the existing day/month/year default and named numeric return structure. With weeks enabled, select completed years, then completed calendar months, then completed weeks, otherwise days. Missing ages retain blank unit names.
- Explain the surveillance value/unit use case and add a `tibble::enframe()` example with `age_unit` and `age` columns. Automatic hours remain unsupported.

## Interval analysis

- Add `compare_age_groups()` with operations for source-labelled crosswalks, definite/possible membership, definite ordering, possible age-gap bounds, coverage intersection/union/difference, and interval widths.
- Crosswalks retain both source row identifiers and labels and nonempty intersections. Optionally retain empty/missing pairs with explicit status. Coverage set operations may merge touching groups while preserving gaps.
- Definite membership requires containment; possible membership requires nonempty overlap. Optional warnings or errors flag multiple memberships and unresolved ordering. Touching right-open intervals do not overlap.
- Age-gap bounds describe the second age minus the first, with exclusive endpoints and explicit units. Widths use the age-coordinate unit rather than inferring elapsed calendar durations. Comparisons require matching units.
- Explain that crosswalks cannot allocate aggregate counts without additional data or assumptions. Calendar shifting remains deferred pending explicit reference-date semantics.

## Validation and documentation

- Validate nonnegative whole-number endpoints and metadata, reject malformed and fractional labels/cuts, and require both endpoints of missing intervals to be missing. Handle empty and scalar conversions; reject unordered, duplicate and missing numeric cut points.
- Preserve missing character, factor, and interval observations and existing display metadata. Missing formatted ages do not acquire unit text. Include units in full vector type names and accept the documented `plus` suffix.
- Keep temporary fractional unit-conversion boundaries separate from stored age groups, preserving original labels without rounding.
- Expand the README migration guide, retain S3 infrastructure and compatibility exports, update preset references, and add genealogy, sociology and economics worked examples with explicit units, endpoints, uncertainty and reference dates.
- Add regression tests covering constructor contracts, both categorization outputs, unit negotiation, migration edits, automatic weeks and comparisons.

# agecraft 0.1.0.9010

- Rename the original rage package to agecraft; require R \>= 4.1.0.
- Retain age_group class, units, and display metadata through vector operations. Incompatible units and implicit mixing with bare intervals/numbers now fail.
- Preserve observation order during factor conversion; order only factor levels.
- Reject end dates before start dates. Calendar years use March 1 for leap birthdays in non-leap years; month anniversaries use the last day of shorter months. Document time-zone and daylight-saving behavior.
- Select automatic units with non-overlapping rules: days through day 30, then completed calendar years, completed calendar months, or days.
- Fix runnable examples, dependency declarations, partial argument matching, and once-per-session deprecation messages. Keep legacy wrappers documented.
- Add regression tests, a public-health vignette, data provenance, portable build/release instructions, and an R CMD check CI matrix.
