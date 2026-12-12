# API refinement and generic integration

> Historical refinement report at the 0.1.0.9002 commit. Later maintainer-approved
> [classification consolidation](classification_consolidation.md) supersedes the
> deferred-removal decision, numeric terminal-cut rule and counts below. Raw
> evidence remains unchanged for its original baseline.

Implementation date: 2026-12-11 (America/Chicago). Development version 0.1.0.9001.

## Packaging follow-up — 2026-12-11

After implementation review, the maintainer authorized the next development
version, commit and push. DESCRIPTION now records 0.1.0.9002; NEWS separates this
refinement from the earlier 0.1.0.9001 correctness baseline. The validation records
below describe implementation at 0.1.0.9001 and remain unchanged historical
evidence. Targeted version/API verification at 0.1.0.9002 passed 30 assertions with no
failures, warnings or skips. The complete suite/check was not repeated for this
metadata-only version update.
This follow-up supersedes the earlier uncommitted/no-push instruction, while
release, CRAN submission and website publication remain unauthorized.

## Repository state and authorization

The task started on `main` at `55d9dd2b6527df4a4baca49ba854e666c5d27a9c`,
version 0.1.0.9000, with the audit and correctness work uncommitted. Following the
maintainer's explicit instruction, that work was summarized in NEWS, the version
was incremented to 0.1.0.9001, and the complete baseline was committed as
`a7f125d9bff9b622c4716f6fea99fc36af0f934f` (Advance to 0.1.0.9001 with API review
and correctness fixes). A targeted version/API check passed 30 assertions before
that commit. No push was performed.

Refinement started from that clean baseline on `main`, four commits ahead of the
local origin/main tracking ref. No fetch was performed. Everything described
below remains uncommitted. The complete 932-line refinement brief and the agreed
defaults authorize these specific additions despite the existing API freeze.
No unrelated existing changes were overwritten or reverted.

The required architecture/class contracts, coding/documentation standards,
API policy, release roadmap, function review and detailed method inventory were
consulted. The code graph service returned Transport closed, so source/runtime
inspection supplemented the earlier graph results. No graph absence was treated
as evidence that a function had no dependencies.

## Stage 1: verification of existing correctness fixes

The pre-existing F4, F2 and F1 corrections were retained, without rewriting them.
The focused interval-contract, classification-output and scheme-method suites
passed 139 assertions, no failures/warnings/skips.

- F4 tests check actual start/end values for long integer labels, standalone
  ages, less-than ranges, open ends, leading zeros, factors and missing input.
  Text values at or above 2^53 error; supported values do not truncate or
  overflow. Colon syntax remains rejected. The documented range is unchanged.
- F2 tests retain day units inherited by unitless interval definitions for age,
  units and interval observations, including empty/missing/unmatched cases,
  all three conversion policies and date-based classification. Explicit
  definition coordinates/units remain unchanged under both conversion directions.
- F1 tests require the six intended table columns, preserve scheme_metadata,
  row names, bounds and units, and exercise data.frame(value = scheme).
- Age help and README retain the distinction between display-based base factor
  conversion and factor(as.numeric(x)). as.character.age remains display-oriented.

## Stages 2–6: implemented interfaces

| Interface | Signature | Return contract |
| --- | --- | --- |
| Common accessor | age_intervals(x, ...) | Validated existing age_interval definitions |
| Accessor methods | age_intervals.age_interval(x, ...), .age_group(x, ...), .age_scheme(x, ...), .default(x, ...) | Identity; per-level definitions including unused levels; contained scheme definitions; unsupported-input error, respectively |
| Unit methods | units.age(x), units.age_interval(x), units.age_group(x), units.age_scheme(x) | symbolic_units, or NULL for unspecified interval units |
| Measured-age summary | summary.age(object, ..., digits = NULL, quantile.type = 7, maxsum = 7L) | summary_age list of statistics, unit and counts |
| Age summary display | print.summary_age(x, ..., digits = attr(x, "digits") %||% 3L); format.summary_age with the same signature | Invisible input for print; named character vector for format |
| Interval summary | summary.age_interval(object, ..., digits = NULL, maxsum = 7L) | summary_age_interval list of counts, extrema, unit and coverage |
| Interval summary display | print.summary_age_interval(x, ...); format.summary_age_interval(x, ..., digits = attr(x, "digits") %||% 3L) | Invisible input for print; bounded named character vector for format |
| Scheme formatting | format.age_scheme(x, ...) | One character description of title, ID, category count, coordinate unit and type policy |

Exact namespace registrations and formals are retained in
[evidence/s3-methods.csv](evidence/s3-methods.csv). The new user-facing export is
only age_intervals; registered methods are supporting interfaces.

### Definition accessor and compatibility wrappers

The identity method validates the stored record and returns the original vector
unchanged, including supported custom metadata. Group/scheme methods retain
existing full validation. The default rejects numeric, character, ordinary factor,
measured-age and other unsupported inputs. Supplied methods require empty dots;
the generic permits external extension methods to define their own contracts.

The two compatibility wrappers keep their old signatures and call their specific
method directly. They therefore do not gain additional accepted classes, do not
form a delegation cycle, and validate once. No deprecation warning is introduced.
Tests cover identity/metadata, missing/empty vectors, unused/dropped levels,
overlap/fractional/open-ended definitions, unsupported inputs, malformed records,
S3 registration and wrapper class restrictions.

Inherited as_age_interval(age_group) factor dispatch is intentionally unchanged.
It parses observation labels and can drop definition units; it is not a substitute
for age_intervals(). No new group/scheme coercion methods were added.

### Unit return representation

The generic belongs to base R; no competing generic or unit setter is introduced.
All four methods return the units package's symbolic_units representation,
constructed through its public as_units API and extracted using base::units.
The accessor does not convert coordinate values or silently assign years.

The public construction call uses check_is_valid = FALSE and
force_single_symbol = TRUE. This preserves inspectability of arbitrary permitted
nonblank interval unit metadata without registering unknown units, interpreting
compound-looking strings, or strengthening the constructor. Recognized names
follow units-package symbol conventions (day may become d). Unknown expressions
such as year/day are retained as single symbols. The special string "1" follows
the units convention for explicitly specified dimensionless units, distinguishable
from unspecified NULL. A returned symbol is not certification of age suitability
or udunits convertibility. The source object and its stored string are unchanged.

Age getters validate the supported unit string. Definition getters use the common
accessor, then one shared private symbol helper, avoiding repeated record or scheme
validation. Tests cover every supported time unit, aliases, empty/missing inputs,
unitless definitions, differing observation versus category units, unusual metadata,
immutability, method ownership and absence of replacement registrations.

### Summary structures and standard arguments

Measured-age summary uses stored fractions, not formatting labels. Its statistics
vector contains Min., 1st Qu., Median, Mean, 3rd Qu. and Max.; the list also exposes
normalized character unit, n, n_nonmissing and n_missing. NA and NaN are missing.
Empty/all-missing data has six NA statistics, including the mean, rather than
constructing an invalid age vector or inheriting summary.default's NaN mean.
quantile.type delegates to the existing stats quantile algorithms. digits affects
formatting/printing only and never rounds stored statistics; this intentional
difference from explicit summary.default digits is documented.

Interval summary reuses age_scheme_coverage for interval mechanics without
inventing an external domain. Missing records are excluded from coverage and
extrema. Internal gaps are relative to the enclosing present span. The result
contains n_intervals, n_nonmissing, n_missing, Min, Max, Unique_n, unit, overlaps,
has_gaps, open_ended and gaps. Empty/all-missing input has NA extrema, FALSE flags
and empty gaps. Unique_n uses existing bounds-based equality and includes the
missing record when present. Printing lists counts and flags, not every interval.

Both summaries are small programmatically accessible lists, analogous to the
existing scheme-summary architecture, with readable print methods. Base
summary.data.frame forwards maxsum and digits, so those standard arguments are
explicitly accepted. maxsum has no limiting effect for these summaries. Two
supporting format methods preserve one formatted entry per summary-list field;
the interval formatter reports the number of gap records rather than expanding
all of them. This was added after a runtime table-summary probe identified the
forwarding requirement. Unknown dots are still rejected. The new tests include
base data-frame summaries and bounded formatting.

The new class-specific interval result deliberately replaces the inherited numeric
vector. Legacy Min, Max and Unique_n names remain as list fields, but callers using
numeric indexing/coercion must adapt. Extrema now ignore missing records. Bare
ivs_iv summary code and behavior were not changed. The source/reference review
found legacy summary expectations for bare ivs, protected by existing and new tests;
no package use requiring a numeric age_interval summary was found.

### Scheme format

format(scheme) validates once and returns a single description. It collapses title
line breaks/tabs and truncates titles to 60 characters. type=partition identifies
the validation policy without claiming coverage completeness. It does not infer
verification, rewrite provenance or replace serialization. Existing print, summary,
data-frame and BibTeX methods remain distinct and unchanged. Tests cover type,
units, incomplete domains, overlapping classifications, verified schemes,
derivatives, long titles, invalid objects and input preservation.

## Stages 7–10: compatibility, documentation and dots review

Classification interfaces remain separate: ordinary single assignment, explicit
birth/reference-date classification, and all-membership classification have
different row cardinalities and diagnostics. age_cat_iv remains an advanced,
lower-level ordered-factor interface; it does not preserve the same definition
metadata as categorize_age. No removal, new deprecation or signature change was
made. Comparison/set mechanics, finite-terminal numeric cut semantics, arithmetic,
conversion guards, data aliases and bare-ivs methods remain unchanged.

The [dots inventory](reserved_dots_inventory.csv) covers 97 exported/registered
interfaces with dots. The [recommendation](reserved_dots_recommendations.md)
separates ignored reserved dots from formatting/repetition/data arguments,
NextMethod and extension protocols. Existing contracts remain untouched. In
particular as_age(2, unti = "day") remains a known issue for separately approved
built-in-method validation; no global generic restriction was imposed.

Updated roxygen/help, README, getting-started/workflow/classes/math/groups/schemes
vignettes, architecture/class specifications, API_POLICY, NEWS and release roadmap
introduce the shared accessor and standard inspection operations. Documentation
keeps observation units distinct from definition units and interval internal gaps
distinct from scheme-domain completeness. Historical audit evidence is preserved.

The existing _pkgdown.yml now organizes core, supporting, advanced and compatibility
interfaces. All referenced help topics resolve. Its description explicitly
identifies which legacy wrappers are deprecated; advanced helpers remain supported.
No website infrastructure, build or publication was introduced. The .gitignore
exception makes the requested docs/api_review report and evidence visible to git.

## API fixture review

The [explicit review](evidence/api-snapshot-review.txt) verifies:

- Function exports: 30 -> 31; only age_intervals added, none removed.
- S3 registrations: 104 -> 119; 15 reviewed additions, none removed.
- All existing function and method formals/defaults unchanged.
- All four class hierarchies and three preset data names/values unchanged.
- Migration test export allowlist adds only age_intervals; historical numerical
  migration fixtures were not regenerated.

The additions are four accessor methods (including default), four unit methods,
two summary methods, two summary print methods, two summary format methods and
one scheme format method. The supporting format methods are necessary for useful
base data-frame summary integration and account for the count beyond the brief's
illustrative list. Only the export/formal/method portions of the release fixture
were updated after focused tests and explicit assertions against the old fixture.

The initial full run before fixture review reported five failures: four deliberate
release API mismatches and the migration export allowlist. No behavioral failures
were found. Targeted fixture/migration tests passed 95 assertions after review.
Final full-suite/package-check results are recorded below.

## Performance

No native code or classification algorithm was changed. Old accessor wrappers
forward to class-specific methods with one validation; they do not add a second
full validation or change matching coordinates.

A process-local benchmark compared the original scheme accessor body against the
new forwarding body on identical 100,000-age classifications. Median elapsed times
for eight classifications over three repetitions were 0.391 seconds and 0.400
seconds respectively. A 100,000-interval coverage summary took about 0.042 seconds.
These are smoke timings on a shared machine during validation, not a rigorous
performance equivalence claim. They show no material regression in the sampled
path; no unrelated optimization was attempted. See [performance.csv](evidence/performance.csv).

## Reproducible examples

```r
library(agecraft)
x <- age(c(1.2, 1.8, 2.5, NA), "year")
summary(x)$statistics
units(x)

bands <- age_interval(breaks = c(0, 5, Inf), unit = "year")
names(bands) <- c("Young", "Older")
assigned <- categorize_age(x, by = bands)
age_intervals(assigned) # Both levels, including unused Older
units(assigned)         # Category-definition years
s <- age_scheme(bands, "example", "Example bands")
format(s)
age_intervals(s)        # Keep s separately for provenance

summary(age_interval(c(5, 15), c(10, 20), unit = "year"))$gaps
# [10, 15); no coverage claim outside [5, 20)
```

## Validation results

- Final `devtools::test()`: 5,268 passing assertions, 0 failures, 0 warnings,
  one installed-mudnester skip; 72.7 seconds. This includes 539 new assertions.
- `devtools::check(document = FALSE, check_dir = "/tmp/agecraft-refinement-check",
  error_on = "never")`: 0 errors, 0 warnings, 2 pre-existing notes. Installed tests
  also passed 5,268 assertions with the same optional skip. Examples, dependency
  checks and rebuilding all nine vignette outputs passed. The notes concern
  purrr's foreign-call symbols and the local -mno-omit-leaf-frame-pointer flag,
  already recorded before this task. No new check diagnostic was introduced.
- Roxygen documentation regenerated; all Rd topics checked and the nine affected
  help-topic example sets executed. Rendered text for new help was inspected.
  The existing scheme examples intentionally emit overlap/incomplete-domain
  warnings; these are not unexpected test/check warnings. A final documentation
  clarification of summary-format return types was regenerated and rechecked
  after the package check; it changes no executable expressions or signatures.
- Public API audit: 31 function exports documented and all 119 registrations
  resolve. Every old formal/default, class hierarchy and preset value matches
  the release baseline. The fixture additions are explicitly enumerated above.
- Interoperability audit: all 30 properties observed, including four documented
  metadata-loss/unsupported data.table boundaries. No supported route regressed.
- The implementation-report examples execute; existing/new fixture checks pass.
  pkgdown YAML parses and all reference topic names resolve. No website built.
- `git diff --check` passes. HEAD remains the sole authorized baseline commit
  a7f125d; refinement files are unstaged/uncommitted and no push occurred.

Evidence includes [final suite output](evidence/tests-final.txt),
[package-check log](evidence/R-CMD-check.log),
[interoperability results](evidence/interoperability.csv),
[API export inventory](evidence/exports.csv),
[method inventory](evidence/s3-methods.csv), and
[session details](evidence/sessionInfo.txt). Other temporary logs remain under
/tmp/agecraft-refinement-*.log, including phase1, stage2–6, summary-interop,
fixture-tests, document-final, help-final and examples. Source changes do not
alter native C++ code, dependencies, the four data classes or their inheritance.

## Deferred work and release limitations

Unit replacement/conversion, cut.age, new base coverage-set methods,
classification consolidation, constructor/coercion redesign, additional
deprecations and broad existing dots validation remain deferred. External source
editions have not been independently verified. Existing optional-provider and
cross-platform/downstream limitations remain; local passing checks are not CRAN
certification. No downstream population-cube integration or remote CI was run.
No push, merge, release or CRAN submission was performed.

Choices made under the authorized defaults were validating identity access,
class-specific forwarding wrappers, empty dots for new supplied methods, literal
symbolic representation of unusual units, the two list-summary structures,
missing/empty behavior, print-only digits, supporting table-summary format methods,
and the scheme title limit. These decisions and their compatibility effects are
documented above; none changes classification semantics or existing class storage.
