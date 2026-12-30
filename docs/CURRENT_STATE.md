## Development version 0.1.0.9023 — 2026-12-30

Fix age-column formatting when a data viewer or `dplyr::glimpse()` supplies
`trim`, retaining default display and stored fractional precision. Include
regression coverage and clarify age-class and definition-accessor help.
Public signatures, class representations and calculation policies are unchanged.

Validation:

- Regenerated roxygen help and rendered the three affected topics as text;
  `git diff --check` passed.
- `devtools::test()`: 8,866 passing assertions, no failures or warnings,
  one skip for unavailable optional `mudnester`.
- `devtools::check(document = FALSE, manual = FALSE)`: zero errors, zero
  warnings and six notes. Installed tests, examples and vignette rebuilds passed.
  Notes concern `.lintr`, top-level `air.toml`/`experiments`, clock verification,
  apparent `age.cat` method, `purrr_eval` registration and compiler flags.
  Optional suggestions were not required; PDF manual generation was disabled.
- Built `/tmp/agecraft-9023-check/agecraft_0.1.0.9023.tar.gz` and installed
  into the local R user library. A fresh session confirmed version 0.1.0.9023,
  successful data-frame/glimpse formatting and retained fractional values.

Logs: `/tmp/agecraft-9023-tests.log`, `/tmp/agecraft-9023-check.log`,
`/tmp/agecraft-9023-install.log`.

## Age formatting fix — 2026-12-30

Age formatting now accepts caller-supplied `trim` through `...`, avoiding
duplicate-argument errors in data viewers and `dplyr::glimpse()`. The default
remains `trim = TRUE`; stored values, units and public signatures are unchanged.
Regression coverage includes explicit trim settings, fractional display,
character coercion, empty input and data-frame/glimpse formatting.

Validation: `devtools::test(filter = "^age-class$")` passed 215 assertions
with no failures, warnings or skips. Interactive `View()` was not run in this
headless session. No full package check was run for this targeted fix.

## Shared age help — 2026-12-27, development version 0.1.0.9022

`age()`, `calculate_age()`, `as_age()` and `is_age()` share the `age`
help topic, with a short function-choice section and consolidated date rules.
Deprecated calculation help remains there; deprecated classification guidance
and aliases now belong to `age_group()`. Reference navigation follows the
shared topics. This is a documentation-only change; runtime behavior and
public interfaces are unchanged.

Validation:

- Roxygen regeneration, Rd validation, HTML rendering and examples for both
  affected topics passed. `git diff --check` passed.
- `devtools::test()`: 8,856 passing assertions, no failures or test warnings,
  one skip for unavailable optional `mudnester`.
- `devtools::check(document = FALSE, manual = FALSE)`: zero errors, zero
  warnings, seven notes. Examples, installed tests and vignette checks passed.
  Notes concern `.lintr`, `experiments`, unavailable clock verification and
  system bus, apparent `age.cat` method, `purrr_eval` registration and compiler
  flags. PDF manual generation was disabled.
- `devtools::build(path = "/tmp")` produced
  `/tmp/agecraft_0.1.0.9022.tar.gz`. `R CMD INSTALL` installed it into the local
  R 4.5 user library. A fresh R session confirmed version 0.1.0.9022 and that
  `help("age")` and `help("calculate_age")` resolve to the same installed topic.

Logs: `/tmp/agecraft-9022-tests.log`, `/tmp/agecraft-9022-check.log`,
`/tmp/agecraft-9022-build.log`, `/tmp/agecraft-9022-install.log`.

## Readable scheme summaries — 2026-12-27, development version 0.1.0.9021

Scheme summary printing presents ordered group labels, coverage, purpose,
source and recorded verification status. Limited domains, inferred domains,
gaps and overlaps receive explicit prose. Mixed-unit coverage remains in days
with the saved conversion policy identified. Existing summary fields and class
are preserved; `group_labels` is an additive character field. Full provenance,
references, notes and saved rules remain accessible through the summary list.

Validation: scheme and mixed-unit tests passed after correcting the label
expectation and restoring unchanged ordinary scheme printing; the provenance
suite passed on rerun. Regenerated class help was rendered as text and its
examples executed successfully, with the documented incomplete-domain warning.
`git diff --check` passed. No full package check was rerun, as requested by the
maintainer; the previous full-check results remain recorded below.

## Classification interface — 2026-12-27, development version 0.1.0.9020

Validation: full development tests pass; installed tests pass 8,838 assertions
with one optional mudnester skip and one environment timezone warning. After
compatibility-help aliases were added, the documentation check passes with
0 errors, 0 warnings and 7 tooling/repository notes. Shared-help examples and
vignette rebuilds pass. Million-observation timing medians remain within about
1% of the previous classifier; executable R source is reduced by five lines.
The maintainer authorized committing, rebuilding, and pushing this development
update after documentation completion.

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

# Argument-naming refinement — 2026-12-27

Development version `0.1.0.9019` follows `0.1.0.9018`. The
[argument-naming audit](argument-naming-audit.md) records 254 function bindings:
30 exported functions, 132 registered methods and 92 internal helpers.
Three exported signatures and five associated age methods change argument names:
`age(y)` becomes `age(end)`, `age_interval_to_char(groups)` becomes
`age_interval_to_char(intervals)`, and `valid_age_interval_symbol(x)` becomes
`valid_age_interval_symbol(labels)`. No aliases are added. Positional order,
defaults, input support, algorithms, ivs/S3 representations, units and validation
policies remain unchanged. External methods and named/partial calls require
migration. TerraPop was not modified or tested.

Retain polymorphic and external-generic conventions, comparable interval
operands, existing semantic date-classification names and classification `by`.
Defer paired interval boundary renaming because `lower`/`upper` already govern
regular generation, and defer legacy display-control spelling changes.
Constructor/help examples, README, API policy, architecture, Getting Started
and arithmetic examples were updated; all nine precomputed guides regenerated.
Stale captured failures from earlier interfaces are replaced by current outputs.

Validation: 8,750 test assertions passed, with zero failures/test warnings and
one skip for unavailable mudnester. Package check (`--no-manual`) completed with
zero errors, one warning and six notes, matching the baseline issue categories;
examples and all ten vignettes passed. All nine authoritative guides were
executed and all 26 help topics rendered. See the audit's validation section
for commands, logs and the pre-existing check issues.
The user's existing `R/Age_calculation.r` edits were preserved and excluded from
the task commit; validation ran against that working tree.

# Named mixed-unit cut points — 2026-12-26

`mixed_age_scheme()` now accepts named-only `by` and `labels` arguments,
retaining positional and named explicit-band construction. Unit names may
repeat. Cut points are validated chronologically under the saved duration
rules and translated into the existing bands representation. Classification,
ivs-backed day intervals, provenance, validated edits and serialization are
unchanged. The only public signature change is this additive constructor
extension; its release fixture has been updated deliberately.

Automatic labels follow completed-age conventions using original endpoint
values and units; fractional or misleading completed ranges use right-open
notation. Explicit labels are preserved. Constructor/class help, README,
mixed-scheme vignette, architecture, API policy and NEWS describe the feature.
No dependencies, class identifiers or package version changed.

Validation:

- Focused mixed-scheme tests: 217 passing assertions, no failures, warnings or
  skips. Full `devtools::test()`: 8,700 passing assertions, no failures or
  warnings; one optional `mudnester` skip because it is not installed.
- `devtools::document()` completed. Constructor and class help rendered to HTML;
  the updated scheme vignette rendered with its new executable example. The
  acceptance example constructed successfully. Unrelated roxygen line wrapping
  in `calculate_age.Rd` was excluded from this change.
- `devtools::check(document = FALSE, manual = FALSE)` completed with 0 errors,
  1 warning and 5 notes. Examples, installed tests (8,700 passing assertions,
  one optional skip) and vignette building/rebuilding passed. The warning is
  the existing missing help for legacy exports `age_cat`, `age.cat` and
  `calc_age`. Notes concern the existing `.lintr`, `experiments` directory,
  apparent `age.cat` method, `purrr_eval` registration and compiler flag.
  The wrapper exits nonzero because of that warning. Optional unavailable
  suggestions were permitted with `_R_CHECK_FORCE_SUGGESTS_=false`; PDF manual
  generation was disabled. No remote or cross-platform validation is claimed.
- `git diff --check` passed. The initial build caught a missing namespace in
  the new executable vignette chunk; the corrected final build passed.

Local validation logs: `/tmp/agecraft-mixed-cuts-targeted.log`,
`/tmp/agecraft-mixed-cuts-tests.log`, `/tmp/agecraft-mixed-cuts-check-final.log`,
`/tmp/agecraft-mixed-cuts-docs.log`, and
`/tmp/agecraft-mixed-cuts-acceptance.log`. Rendered help and vignette artifacts
are under `/tmp/agecraft-mixed-cuts-*`.

# Development version 0.1.0.9018 — 2026-12-25

The package version advances from 0.1.0.9017 to 0.1.0.9018 for the approved API
simplification and documentation rewrite. NEWS separates these changes from
the earlier documentation-only 0.1.0.9017 increment. README leads with `age()`
and `age_group()` workflows, describes migration and strict date policies, and
links to the shared options reference and
[development migration guide](api-migration-0.1.0.9018.md). The architecture,
API policy, release roadmap and contributor/test guidance reflect this state.
Historical audit inventories below remain dated records.

## Current interface

- `age()` constructs numeric ages and calculates from supported dates;
  `as_age()` handles existing values and conversions. Name `unit` when supplying
  it for numeric construction.
- `age_group()` handles numeric/unit-bearing ages, observed intervals, existing
  labels, and Date/POSIXct births with an explicit named `reference_date`.
  All methods return assignment factors; specialized output functions remain.
- `interval_definitions()` replaces `age_intervals()`, `group_intervals()` and
  `scheme_intervals()`. `list_age_schemes()` replaces `age_schemes()`.
  Removed names have no aliases. Scheme validation is internal and remains
  automatic at construction, registry and supported operation boundaries.
- `calc_age()`, `age_cat()` and `age.cat()` remain exported without standalone
  help topics. Missing dates warn by default under `agecraft.missing_dates`,
  with an independent error policy. `?agecraft_options` describes all six options.
- The reviewed surface has **30 exports and 132 S3 registrations**, compared
  with 33 exports and 116 registrations in the 0.1.0.9017 baseline (`860fa61`).
  The API fixture matches the current implementation. Existing class/storage
  representations, age precision and calculation/matching policies are retained.

## Version validation

- `devtools::document()` completed. The full development suite passed
  **8,634 assertions**, with zero failures or test warnings and one optional
  `mudnester` skip. The installed full suite passed the same 8,634 assertions.
- `devtools::check(document = FALSE, manual = FALSE)` completed with
  **0 errors, 1 warning and 5 notes**, including examples, installed tests and
  vignette building/rebuilding. The warning is the intentional missing help
  for exported `calc_age`, `age_cat` and `age.cat`. Notes concern remote clock
  verification, the existing `experiments` directory, apparent `age.cat` S3
  dispatch, `purrr_eval` foreign-symbol registration and compiler flags.
  The check wrapper exits nonzero because of the warning. This is a checked
  development increment, not a zero-warning CRAN-readiness claim.
- The unavailable optional suggestion was permitted with
  `_R_CHECK_FORCE_SUGGESTS_=false`; PDF manual generation was disabled.
- README workflow examples and the migration guide examples executed; README
  installation/development commands were excluded from example execution.
  Fixed an undefined `reporting_groups` input using
  `interval_definitions(reporting_scheme)`. The expected missing-date warning
  remains in the automatic-unit example. README and the migration guide rendered
  to HTML; Pandoc supplied fallback document titles. Migration examples restored
  the original session options.
- `git diff --check` passed. No production R expressions, NAMESPACE entries or
  release-API fixture changed in this version/summary commit.

Validation logs and rendered documents are local artifacts:
`/tmp/agecraft-0.1.0.9018-tests.log`,
`/tmp/agecraft-0.1.0.9018-check.log`,
`/tmp/agecraft-0.1.0.9018-docs.log`, and
`/tmp/agecraft-0.1.0.9018-docs/`.

## Reference example visibility audit — 2026-12-25

Audited all 26 help topics and revised examples to display small inputs, named
interval definitions, age/group objects and relevant results. Key interval
naming examples use endpoint tables because vector printing omits assigned
category names. Ordinary workflows use `age()` and `age_group()` where
appropriate; specialized calculation output, interval output, all-membership,
conversion and mapping examples retain their respective functions. Replaced
the random date example with three fixed dates, clarified expected warnings,
and made temporary-registry cleanup and option restoration reliable on exit.
Documentation guidance records these example-writing conventions.

All 26 generated example scripts evaluated successfully in separate environments
and left all six Agecraft options unchanged. The optional `mudnester` branch
was not exercised because the package is unavailable. Five example warnings
are intentional demonstrations of missing dates, unmatched classification and
incomplete scheme coverage. All help topics and executed-example transcripts
rendered to standalone HTML. Roxygen regeneration and Rd checks completed;
all R expression trees, NAMESPACE and the release fixture are unchanged.
Targeted API tests passed 27 assertions with no failures, warnings or skips.
`git diff --check` passed. No full suite, package check or version change ran.
See [the topic-by-topic audit](help-example-audit.md) for coverage and temporary
verification artifact locations.

## Date-based age-group construction — 2026-12-25

Added `age_group.Date()` and `age_group.POSIXct()` as registered S3 methods.
They require a named `reference_date` and delegate to
`categorize_age_from_dates(..., output = "factor")`. Optional named `unit`,
`leap_day` and `multiple` retain that engine's definition-unit rules, time-zone
and calendar/elapsed semantics, mixed-unit duration rules, optimized path,
recycling, missing/unmatched diagnostics and metadata. No current-date default
is introduced. Numeric cut points/widths, output overrides and POSIXlt inputs
remain unsupported for date methods. `intervals =` remains a definition alias.
The standalone date function remains supported for both output types.

Existing exports and public function signatures are unchanged; the API fixture
adds exactly two S3 registrations and method signatures. Class representations,
calculation/classification engines and version are unchanged. Updated
constructor/class help, the standalone date-function help, options reference,
package help, README and the age-group guide.

Validation: 1,155 targeted assertions passed with no failures, warnings or skips
across date/group construction, definition aliases, numeric/label compatibility,
units, leap-day rules, overlap resolution, mixed schemes, missing/reversed-date
and unmatched policies, empty/scalar-recycled inputs, optimized dispatch and the
API inventory. An exact fixture comparison confirms only the two method
additions; source expression comparisons confirm the date calculation and
classification engines are unchanged. Roxygen help regenerated, constructor
examples ran, five affected help topics rendered to HTML, and the guide was
precomputed from its authoritative source with errors fatal and rendered to
HTML. `git diff --check` passed. Per maintainer instruction, no full test suite
or package check ran. Logs: `/tmp/agecraft-group-dates-targeted.log`,
`/tmp/agecraft-group-dates-review.log`, and
`/tmp/agecraft-group-dates-docs.log`.

## Shared options reference — 2026-12-25

Added the help-only `agecraft_options` topic for all six supported session
options, organized by display, validation/diagnostics and scheme registry
selection. It documents defaults, accepted values, scope, argument overrides,
independent error policies, temporary changes and restoration. Registry
selection is distinguished from display/diagnostic settings because selecting
different definitions can change analytical results. Affected function pages
retain brief guidance and cross-links; package help, README and the pkgdown
reference index expose the new topic. No new exported function or API fixture
change is needed.

Validation: roxygen help regenerated without diagnostics on the final pass.
Existing R source expression trees and NAMESPACE are identical to the committed
baseline; the new R documentation source evaluates only NULL. The topic example
ran and restored all options. Targeted option, missing-date, registry-storage
and API tests passed 629 assertions with no failures, warnings or skips.
Eleven affected help topics rendered to standalone HTML, and the central topic
also rendered to text. Help alias inspection, all reference-index entries and
links from the ten affected help pages were verified. Styled pkgdown rendering
was blocked by external asset downloads because network DNS was unavailable;
no styled-site visual review is claimed. `git diff --check` passed. No full test
suite, package check or version change was performed, following the maintainer
instruction. Logs: `/tmp/agecraft-options-help-verify.log` and
`/tmp/agecraft-options-help-render.log`; standalone help is under
`/tmp/agecraft-options-help-html/reference/`.

## Missing date-pair diagnostics — 2026-12-25

Age calculations now warn when either or both dates are missing, counting each
affected pair once after recycling. Reversed and missing counts appear on
separate lines within one warning. `options(agecraft.missing_dates = "error")`
stops instead; the default is `"warn"`. This option is independent of
`agecraft.end_before_start`. Configured errors stop before returning results.
The existing invalid-age error class is retained; missing-date warnings carry
`agecraft_warning_missing_dates` and both warning/error conditions report
`reversed_dates` and `missing_dates` counts. Ordinary missing numeric ages and
empty date vectors remain unaffected.

The shared date check covers Date/POSIXct construction and legacy calculation.
Automatic units calculate year/month values only for present day results to
avoid repeating warnings. Successful fused classification emits diagnostics
once after fallback eligibility is known; staged paths diagnose themselves.
Stored values, age units, calendar/elapsed arithmetic, public signatures and
the version are unchanged.

Updated help, README, both class-guide source forms and getting-started guidance.
Existing comparison tests explicitly suppress only the newly expected
missing-date warning; dedicated tests assert warning multiplicity, separate
lines, counts, missing pairs, recycling, empty inputs, units/output formats,
constructor and classification paths, option validation and error precedence.
Targeted tests passed 1,542 assertions with zero failures, warnings or skips,
including the API fixture tests. Roxygen regenerated help; three affected help
topics rendered to HTML, the class guide was precomputed from its authoritative
source, and both affected guides rendered successfully. `git diff --check`
passed. Per maintainer instruction, no full test suite or package check was
run; those are reserved for a version change. Logs:
`/tmp/agecraft-missing-dates-targeted.log` and
`/tmp/agecraft-missing-dates-docs.log`.

## Internal scheme validation — 2026-12-25

Removed the public export and help alias for `validate_age_scheme()`, retaining
its implementation and all internal calls. Constructors, registry loading and
supported operations validate automatically. Public documentation directs
definition access through `interval_definitions()`. Developer registry-building
and benchmark scripts explicitly access the private validator. Internal tests
retain direct validation coverage; export inventories and the API fixture
remove only the validator. No signatures of remaining exports, S3 methods,
class representations or validation rules change.

Validation: roxygen documentation regenerated and scheme help rendered to HTML.
Parsed expressions in `R/age-scheme-class.R` are identical to the committed
baseline. The API fixture differs only by the validator export/formals removal.
Targeted tests passed 298 assertions; the full development and installed suites
each passed 7,818 assertions with no failures or test warnings and one optional
`mudnester` skip. R CMD check completed with zero errors, one warning and five
notes; examples and vignette building/rebuilding passed. The warning reports
the intentionally undocumented deprecated exports `calc_age`, `age_cat`, and
`age.cat`. Notes concern remote clock verification, `experiments`, `age.cat`
generic detection, `purrr_eval` registration and compiler flags. Optional
suggestions were permitted to be unavailable and PDF manual generation was
disabled; the check wrapper exited nonzero because of the warning.
`git diff --check` passed. Logs: `/tmp/agecraft-internal-validator-tests.log`
and `/tmp/agecraft-internal-validator-check.log`.

## Consolidated interval definition access — 2026-12-25

Removed `group_intervals()` and `scheme_intervals()` with no compatibility
aliases. All current internal calls, user documentation, runnable examples and
tests use `interval_definitions()`. Its existing S3 methods retain validation
and metadata, including unused group definitions and normalized mixed-scheme
intervals. No representations or matching algorithms change. Legacy objects
with unsupported old class tags now reach the generic default rejection rather
than a removed class-specific wrapper. Older dated entries retain the previous
accessor names as history.

The release API fixture removes only the two exports and their formals; all
other exports, signatures, S3 methods and class hierarchies are unchanged.

Validation: roxygen documentation regenerated; four affected help topics
rendered to HTML and generated help contains no removed-accessor references.
After updating the export-count assertion from 33 to 31, targeted API, accessor,
legacy-object and class tests passed 296 assertions with no failures, warnings
or skips. The final installed full suite passed 7,817 assertions with no
failures or test warnings and one optional `mudnester` skip. R CMD check
completed with zero errors, one warning and five notes; examples and vignette
building/rebuilding passed. The warning is the intentional missing help for
exported `calc_age`, `age_cat`, and `age.cat`. Notes concern remote clock
verification, `experiments`, `age.cat` generic detection, `purrr_eval`
registration and compiler flags. Optional suggestions were permitted to be
unavailable and PDF manual generation was disabled. The check wrapper exited
nonzero because of the warning. `git diff --check` passed. Logs:
`/tmp/agecraft-accessor-removal-targeted.log` and
`/tmp/agecraft-accessor-removal-final-check.log`.

## Scheme discovery rename — 2026-12-25

Renamed `age_schemes()` to `list_age_schemes()` without an old-name alias.
The function still returns the full named list of validated scheme objects,
reads the selected RDS registry on every call, and honors
`options(agecraft.schemes_file = path)`. `get_age_scheme()` uses the renamed
loader. Constructors, class representations, registry contents and external
`mudnester::age_schemes` data are unchanged. Earlier dated entries describe
the historical names; an older removed `list_age_schemes()` returned a table,
whereas the current function returns the named list.

Updated references, examples, both vignette source forms and regression tests.
The release API fixture was verified to differ only by this export/formals
rename; S3 methods and class hierarchies are identical.

Validation: roxygen documentation regenerated and registry help rendered to
HTML. The full development suite passed 7,818 assertions with no failures or
test warnings and one optional `mudnester` skip. R CMD check completed with
zero errors, one warning and five notes, including successful examples,
installed tests and vignette building/rebuilding. The warning reports the
intentionally undocumented exports `calc_age`, `age_cat`, and `age.cat` from
the preceding help cleanup. Notes concern remote clock verification,
`experiments`, `age.cat` generic detection, `purrr_eval` registration and
compiler flags. Optional suggestions were permitted to be unavailable and PDF
manual generation was disabled. The check wrapper exited nonzero because of
the warning. `git diff --check` passed. Logs:
`/tmp/agecraft-scheme-rename-tests.log` and
`/tmp/agecraft-scheme-rename-check.log`.

## Deprecated wrapper help topics — 2026-12-25

Removed standalone help topics and pkgdown reference entries for `calc_age()`,
`age_cat()`, and `age.cat()`. All three remain exported with unchanged behavior
and signatures. Their migration guidance appears in the shared
`calculate_age()` / `categorize_age()` topic.

Validation: `devtools::document()` completed. All parsed source expressions
in `R/Age_calculation.r` and the entire NAMESPACE are identical to the
committed baseline. Help alias inspection confirms the three deprecated topics
are absent and replacement topics remain. The shared help rendered to HTML.
The release API tests passed 27 assertions with no failures, warnings or skips.
`devtools::run_examples()` completed all 25 example files, with the existing
overlap, incomplete-coverage and unmatched-observation warnings.
`git diff --check` passed. No full test suite or R CMD check was rerun for this
documentation-only change. Log: `/tmp/agecraft-deprecated-help-verify.log`.

## Interval definition accessor rename — 2026-12-25

Renamed `age_intervals()` to `interval_definitions()`, including its four S3
methods, class-specific accessor delegation, examples and reference navigation.
No old-name alias is retained; callers and custom methods must rename their
uses. Validation and return behavior, constructors and class representations
are unchanged. Earlier dated entries retain the historical name.

Validation: `devtools::document()` completed; the full `devtools::test()` suite
passed 7,813 assertions with no failures or test warnings and one optional
`mudnester` skip. `devtools::check(document = FALSE, manual = FALSE)` completed
with zero errors, zero warnings and six notes concerning remote clock
verification, the existing `experiments` directory, `age.cat` method detection
and usage markup, `purrr_eval` registration, and compiler flags. Examples,
installed tests, vignette building and rebuilding passed. The unavailable
optional suggestion was permitted with `_R_CHECK_FORCE_SUGGESTS_=false`.
The API fixture was verified to differ only by accessor/method renaming;
constructor and coercion source expressions are identical. The accessor help
rendered to HTML, and `git diff --check` passed. Logs are in
`/tmp/agecraft-accessor-tests.log` and `/tmp/agecraft-accessor-check.log`.

## Age construction and conversion — 2026-12-25

Validation: the full development test suite passed with no test failures or
warnings and one optional installed-mudnester skip. Constructor/conversion and
release API tests passed 72 assertions; the historical shared-scheme API test
also passes after recording the approved signature change. Roxygen help was
regenerated, age help rendered to HTML, and git diff --check passed. Vignettes
built and package examples passed. The final R CMD check ran with tests and
vignettes skipped after their separate validation: zero errors, zero warnings,
seven notes (environment/dependency/build findings plus apparent-method and
help-usage findings for the retained legacy age.cat name). age.cat remains a
standalone exported compatibility wrapper, explicitly guarded against accidental
age() dispatch; its signature is unchanged. The earlier full package check used
stale tests and failed on the corrected floating-point expectation and historical
API snapshot; it is not the final validation result. Logs and rendered help:
/tmp/age-generic-verified-tests.log, /tmp/age-generic-contract-final.log,
/tmp/age-generic-shared-tests.log, /tmp/age-generic-final-check.log,
/tmp/age-generic-help.html. No calculation engine, dependency, class representation
or development version change was introduced.

`age(x = double(), y = Sys.Date(), unit = "year", ...)` dispatches on x.
Plain numeric/integer inputs assign a unit and reject explicitly supplied y.
Date, POSIXct and POSIXlt inputs calculate ages through calculate_age(), always
returning agecraft_age. Omitted y uses today for Date and the current instant
for date-times. Date methods accept leap_day; other dots must be empty.
Unsupported inputs error with conversion guidance. as_age() retains numeric,
existing-age and supported units conversion, including approximation safeguards;
it does not calculate ages from dates. Existing positional numeric unit calls
must name unit instead. Class representations and calculation policies are unchanged.

# Age-group construction generic — 2026-12-25

`age_group(x, by, ...)` dispatches on observation type and always returns an
`agecraft_group`. Numeric/integer ages, Agecraft ages, numeric units vectors,
and Agecraft/bare ivs observed intervals reuse the classification engine with
factor output fixed. Character and factor labels match interval or scheme
definitions directly. Widths and numeric cut points are supported for age
inputs. Existing `intervals =` and positional label-constructor calls remain
compatible. Existing groups and unsupported types are rejected explicitly.
`categorize_age()` remains supported without signature or behavior changes.
The release API fixture records the intentionally changed constructor signature
and nine new S3 methods. No group-to-interval coercion is added.

Validation: `devtools::test(stop_on_failure = TRUE)` passed 7,766 assertions
with no failures or warnings; one optional mudnester test was skipped because
the package is unavailable. The constructor/class help was regenerated with
`devtools::document()`; constructor examples executed and affected help rendered
to HTML. The age-groups vignette was precomputed from its authoritative `.orig`
source and rendered to HTML. `devtools::check(document = FALSE, manual = FALSE,
args = "--no-tests")` completed with zero errors and warnings, including examples,
S3 consistency and all vignette rebuilds. Its four notes concern unavailable
clock verification, the top-level `experiments` directory, purrr foreign-call
registration diagnostics and a compiler flag. Tests were run separately as
reported above. Logs are in `/tmp/agecraft-age-group-tests-final.log` and
`/tmp/agecraft-age-group-check.log`. A final wording refinement in the affected
help was regenerated, checked with `tools::checkRd()` and rendered after the
package check. The API fixture review confirmed unchanged exports and existing
method signatures, with only the constructor signature and its nine new
registrations added. Historical API assertions were adjusted for that approved
change while retaining checks against obsolete class identifiers.

# Development version 0.1.0.9017 — 2026-12-25

## Separate class references and revised vignette sequence

All five concrete classes have separate help topics beside their constructors:
`agecraft_age`, `agecraft_interval`, `agecraft_group`, `agecraft_scheme`, and
`agecraft_mixed_scheme`. Constructor and coercion help retains calling
requirements, defaults, conversion consent, validation, and return values.
Class pages describe representation, standard operations, metadata, inspection,
and relevant limitations. Existing `age_group-class` and
`agecraft_interval_scheme` aliases resolve to the appropriate class pages.
The prose follows the Humanizer guidance while retaining technical contracts.

Since the 0.1.0.9016 version bump, the ten vignettes were revised and reordered
from getting started through age measurement, class concepts, reporting,
focused operations, schemes, interval comparisons, and benchmarks. Editable
`.orig` sources produce precomputed `.rmd` files. Plot paths, guide links,
README navigation, package help, and pkgdown navigation follow that order.
Redundant background drafts and duplicate plot output were removed.

This is a documentation and tooling update. All executable R expressions match
commit `218b4c4`, which introduced version 0.1.0.9016. The 33 exports, function
signatures, and all S3 registrations are unchanged in the installed package.

## Validation and installation

Roxygen regenerated the function and class topics. The package has 28 Rd topics
and 44 unique aliases. The new class topics resolve separately from their
constructors, while `age_group-class` and `agecraft_interval_scheme` retain
working aliases. Eleven affected help topics parsed and rendered, and their
examples executed successfully. Constructor/class links resolve in both
directions. Vignette reference links and generated plot paths were checked.

The full archive test run passed 7,678 assertions with zero failures, one
sandbox timezone warning, and one optional mudnester skip. Initial checks also
flagged the reserved `vignettes/figure/` name. Generated plots now live in
`vignettes/figures/`, and the precompute script preserves that path. The final
archive was rebuilt with an explicit timezone. `R CMD check --no-manual
--no-tests` completed with Status: OK, including examples, cross-references,
and all ten vignette builds/rebuilds. Tests are checked separately below.
The optional mudnester suggestion was unavailable and permitted; PDF manual
generation was disabled.
A second full run against the installed package, with `TZ=America/Chicago`,
passed with zero failures or warnings and the same optional mudnester skip.
The installed run used `testthat::test_dir()` with `load_package = "installed"`
and both failure and warning stops enabled.
Pkgdown rebuilt the eleven affected reference pages. Constructor/class links
resolve in both directions, and their local section anchors resolve. Package
help, source examples, and website navigation expose the separate class topics.
`git diff --check` passed.

The final `agecraft_0.1.0.9017.tar.gz` archive is installed in
`/home/russ/R/x86_64-pc-linux-gnu-library/4.5`. A fresh R process confirmed the
version, class help lookup, retained aliases, and unchanged runtime API.
Build, check, install, and help-validation logs are under
`/tmp/agecraft-0.1.0.9017/` and `/tmp/agecraft-class-help-review/`.

---

# Development version 0.1.0.9016 — 2026-12-23

## Class-centric help index, Phase 2

Standard S3 operations are documented as prose on the age, interval, group,
scheme and mixed-scheme class pages. All 116 registered implementations use
`@noRd` with their original registration tags. Individual method aliases and
usage entries are removed, including summary-result print/format methods.
Agecraft-specific public generics and functions retain documentation.

Generated topics decrease from 28 to 23; dedicated method topics from four to
zero; method-bearing topics from nine to zero; method-specific aliases from 47
to zero; total aliases from 96 to 44. `help(package = "agecraft")` lists 21 topics
instead of 26. All 33 exports and 116 S3 registrations are unchanged. NAMESPACE
is byte-identical, all parsed R expressions are identical, and API fixtures and
tests are unchanged. Specialized arguments, results, validation, conversion and
metadata rules remain in the class contracts. The conceptual overview remains
`agecraft-classes`; class aliases remain discoverable.

Validation: roxygen regenerated help with no warnings or unresolved links. The
full development and installed suites each passed 7,678 assertions with zero
failures/warnings and one optional mudnester skip. Full R CMD check completed
with zero errors, warnings or notes, including examples and all ten vignette
builds/rebuilds. The final prose-only documentation check also completed cleanly,
skipping repeated tests. PDF manual generation was disabled; the unavailable
optional suggestion was permitted. The complete final-version website built,
and generated reference/article links and anchors resolve. Installed help
metadata, alias lookup, runtime exports, registrations and method signatures
were checked independently of pkgdown. `git diff --check` passed.

The validated 0.1.0.9016 archive is installed in the regular Linux R library.
A fresh R process confirms the new help index and unchanged runtime API.

See [the Phase 2 audit](class-documentation-phase2.md) for counting definitions,
before/after evidence, class coverage and validation commands. Logs and site
output are under `/tmp/agecraft-doc-phase2/`.

---

# Integration development version 0.1.0.9015 — 2026-12-23

Merge the class documentation refactor with main while retaining mixed-unit
schemes, elapsed-age optimizations and the R-devel `validRN` argument.
Mixed-scheme inspection methods share the scheme-method reference. The prior
registry simplification removes `list_age_schemes()` while retaining mixed
scheme exports and all 116 main-branch S3 registrations. Validation is recorded
in the integration section of `class-documentation-refactor.md`.

Development and installed suites each passed 7,678 assertions with zero
failures/warnings and one optional mudnester skip. Full R CMD check completed
Status: OK with zero errors, warnings or notes, including examples and all
vignette builds/rebuilds. PDF manual generation was disabled. The complete
pkgdown site built; reference and affected-article links/anchors resolve.
All main implementations remain unchanged except the incoming registry
simplification. All 116 S3 registrations and the `validRN` signature are
preserved; all 33 exports are documented. `git diff --check` passed.
Logs are under `/tmp/agecraft-main-doc-merge-*`.

---

# Development version 0.1.0.9014 — 2026-12-23

The merged main branch accepts the standard `validRN` argument that R-devel
forwards to interval data-frame conversion. The four endpoint columns, character
metadata and row-name validation remain unchanged. Regression tests exercise
forwarded arguments, custom and missing row names, and empty intervals. Only the
interval method signature changed in the reviewed API fixture; the 34 exports
and 116 registered methods remain intact. Reference help and API policy reflect
the accepted argument.

Validation: the development suite passed with one optional mudnester skip.
The installed suite passed 7,824 assertions with zero failures/warnings and the
same skip. Full package check completed Status: OK with zero errors, warnings
or notes, including examples and all ten vignette builds/rebuilds. Reference
help was rendered and inspected. The API fixture differs only by the accepted
`validRN` formal; `git diff --check` passed. Local logs are
`/tmp/agecraft-9014-tests.log` and `/tmp/agecraft-9014-check.log`.

The preceding merged snapshot passed Windows, Linux release and Linux oldrel
checks on GitHub; its R-devel failure identified the argument addressed here.
The macOS job was cancelled before running. A replacement GitHub workflow is
to be dispatched for this commit; those remote results remain pending.

---

# Integrated development version 0.1.0.9013 — 2026-12-23

Integrate `revision/validated-age-schemes` with main's mixed-unit duration
schemes, saved conversion rules, elapsed-age optimizations, compiled interval
classification and precomputed Getting Started workflow. The RDS registry,
compact provenance/date metadata, fourteen definitions and interval endpoint
tables coexist with the retained main functionality. The combined API includes
34 exports; mixed schemes can be saved and loaded through the shared registry.

Development and installed suites each passed 7,819 assertions with zero
failures/warnings and one optional mudnester skip. Full package check completed
Status: OK with zero errors, warnings or notes, including examples and all ten
vignette builds and rebuilds. `_R_CHECK_FORCE_SUGGESTS_=false` accounts for the
unavailable optional suggestion. Rendered Getting Started, class and scheme
guides were inspected. `git diff --check` passed. Manual/PDF generation was not
requested. See [the integration report](branch_integration_0.1.0.9013.md) for
pinned inputs, conflict resolutions, API-fixture reconciliation and validation.
Logs: `/tmp/agecraft-main-full-tests.log`, `/tmp/agecraft-main-merge-check.log`.

The following entries record validation of their respective development snapshots.

---

# Development version 0.1.0.9012 — 2026-12-23

## Age interval endpoint tables

`as.data.frame()` on an `agecraft_interval` returns four columns in original
order: double `start` and exclusive `end`, character `unit` and assigned `label`.
It preserves fractional precision, gaps, overlaps, duplicate definitions,
missing intervals and infinite ends. Unspecified units and absent names become
character NA. Explicit blank/missing names are retained. Empty inputs have zero
rows with stable column types. Stored intervals are validated before extraction;
no display symbols or arbitrary attributes are exported to the endpoint table.

The method supports data-frame row names, optional column-name checking and
base's stringsAsFactors argument while keeping character columns. Base
`data.frame()` expands interval arguments through this method; native interval
columns are assigned after table creation. Tests preserve class-aware binding
and incompatible-unit rejection with that workflow. The S3 method and signature
are included in the reviewed release API fixture. Help, README, the classes
guide, interval contract, API policy and architecture describe the endpoint table.

Validation: the development suite passed 7,544 assertions, zero failures or
warnings, and one optional installed-mudnester skip. The installed suite also passed 7,544 assertions with the same optional skip.
`devtools::check(document = FALSE, vignettes = FALSE, manual = FALSE, cran = FALSE,
args = "--no-build-vignettes")` completed Status: OK with zero errors, warnings
or notes; installed tests and examples passed. The affected vignette was rendered
separately, and `_R_CHECK_FORCE_SUGGESTS_=false` allowed the unavailable optional
suggestion.
The new help topic and affected classes guide rendered successfully; the HTML
usage and endpoint example were inspected. `git diff --check` passed.

Logs: `/tmp/agecraft-interval-frame-tests.log`,
`/tmp/agecraft-interval-frame-check.log`,
`/tmp/agecraft-interval-frame-render-final.log`.

---

# Development version 0.1.0.9011 — 2026-12-23

## Scheme objects and shared RDS registries

Schemes contain identity (`id`, `name`), named ivs-backed age intervals with
units, domain and overlap policy, calculated completeness, analytical `purpose`,
combined issuer/geographic `provenance`, bibliographic `source`, URL/DOI
`reference`, edition `version`, optional `publication_date`, creator attestation
`verified`, general `notes`, and tracked `derived_from` ancestry. Publication
dates preserve known precision as YYYY, YYYY-MM or YYYY-MM-DD strings; unknown
metadata remains NULL. Source-field edits track ancestry and clear verification.
Summary, data-frame metadata and BibTeX expose the recorded provenance and date.

`inst/extdata/age-schemes.rds` contains a named list of fourteen complete scheme
objects. `data-raw/age-schemes.R` constructs those objects and derives list keys
from their IDs, generating the bundled artifact reproducibly. Catalog tables
are derived from objects; no separate catalog metadata is maintained.

`age_schemes()` reads the list for direct use and IDE completion after local
assignment. `get_age_scheme(id)` retrieves one object; `list_age_schemes()`
derives a metadata/coverage table. All three select the entire registry with
`getOption("agecraft.schemes_file")`; NULL uses the bundled file. Every call reads
the file afresh and validates all objects and unique matching IDs. Invalid files
or keys error without fallback. Empty registries are valid. Local copies are
snapshots with ordinary R value semantics; publishing changes requires explicit
`saveRDS()`. Notes document storage-system-dependent atomic replacement for
shared-file updates.

The bundled fourteen definitions retain their names, IDs, units, interval
boundaries, labels and domains, including EPA's finite childhood scope and the
explicit Diaz fixed-year approximation. Help, package overview, README, four
guides, catalog, architecture and API policy describe the current design.

Version metadata was checked against DESCRIPTION and NEWS. This update changes
version/status documentation only; the implementation validation below was
completed for the scheme-registry implementation in 0.1.0.9010. The full suite
was not repeated for this metadata update.

Validation on the completed implementation:

- Development and installed suites each passed 7,512 assertions, with zero
  failures or warnings and one optional installed-mudnester test skipped.
- `devtools::check(document = FALSE, vignettes = FALSE, manual = FALSE,
  cran = FALSE, args = "--no-build-vignettes")` completed Status: OK with zero
  errors, warnings or notes, including installed tests and examples.
  `_R_CHECK_FORCE_SUGGESTS_=false` allowed the unavailable optional suggestion.
- `devtools::document()` regenerated help and registrations. Its two private
  S3-method export-tag diagnostics remain; package checks report no warnings.
- Four affected vignettes (v01, v03, v06, v07) and constructor/registry help
  rendered successfully; the rendered usage, metadata and sharing guidance
  were inspected. Vignette/manual rebuilding was disabled within package check.
- Rebuilding the registry from constructor code produced a byte-identical RDS.
  Independent expected definitions verify all fourteen schemes' boundaries,
  labels and units. External-file, fresh-read, empty-registry, invalid-key,
  date-precision, ancestry and serialization cases are covered.
- `git diff --check` passed. The reviewed public API fixture includes
  `age_schemes()` and the compact constructor signature.

Logs: `/tmp/agecraft-rds-verified-tests.log`,
`/tmp/agecraft-rds-verified-check.log`, `/tmp/agecraft-rds-render.log`,
`/tmp/agecraft-rds-document.log`, `/tmp/agecraft-rds-reproducibility.log`.

# Integrated development version 0.1.0.9010 — 2026-12-22

Integrated `revision/validated-age-schemes` with main's optimized fixed-duration
calculation, compiled interval classification and mixed-unit duration schemes.
The validated catalog, unified `by` construction, widths/cuts, default upper 80,
exact interval mapping and precomputed Getting Started workflow coexist with
saved conversion rules and existing provenance. Existing S3/vctrs and ivs-backed
representations remain. No runtime dependency was added.

The maintainer approved mapping mixed schemes through stored day intervals only:
no conversion or comparison of duration policies occurs. Callers assess policy
compatibility separately. The combined API fixture was reconstructed from the
historical fixtures and explicitly approved differences, with 33 exports and
115 S3 registrations. `breaks` callers must migrate to `by`; upper 70 remains an
explicit option for the former regular bands.

Development and final installed tests each passed 7,383 assertions with zero
failures/warnings and one optional mudnester skip. Final source-package
`R CMD check --no-manual` passed with zero errors, warnings or notes, including
examples and all ten vignette rebuilds. `_R_CHECK_FORCE_SUGGESTS_=false` accounts
for the unavailable optional package. No PDF-manual or cross-platform CI result
is claimed. Roxygen's existing private-hook advisories remain unchanged.

Representative fresh-process benchmarks preserved complete outputs and allocation;
median timings ranged from 0.999 to 1.034 times the starting branches. Historical
benchmark evidence remains untouched. The integration report documents all nine
conflicts, compatibility decisions, semantic review, new integration tests,
precomputed source regeneration and validation limitations:
[branch integration report](branch_integration_0.1.0.9010.md).

The entries below are historical branch and release records, not the status of
the integrated checkout. In particular, earlier unmerged/uncommitted statements
describe their original sessions.

---

# Development version 0.1.0.9009 — 2026-12-22

## Exact age interval mapping

Added `map_age_intervals(source, target, unit = NULL)` on the validated-schemes
branch. The maintainer-approved [design](age_interval_mapping.md) records the
scope, return contract, ambiguity handling and deferred work. Use existing
constructors/accessors and ivs overlap/set difference; for overlapping source
candidates, count boundary paths up to two and recover a unique path only.
The returned list retains normalized definitions and a target-ordered mapping
data frame. Coverage, candidate overlap and exact derivability are separate.
No statistical values are read or aggregated. No existing API signatures,
S3 registrations, class representations or dependencies change; one new export
is recorded in the release fixture and historical export checks.

Reference help, README, comparison vignette, pkgdown index, API policy,
architecture and interval documentation were updated. Development tests
passed 7,124 assertions, with zero failures or warnings and one optional
mudnester skip. The focused tests include an independent exhaustive-subset
oracle over 120 randomized cases. All nine vignettes built, and the mapping
examples in the rendered comparison vignette were inspected.

Local source and Linux native binary were built in Git-ignored `build/`:
`agecraft_0.1.0.9009.tar.gz` and
`agecraft_0.1.0.9009_R_x86_64-pc-linux-gnu.tar.gz`.
A fresh R 4.6.2 process loaded the staging installation from
`build/map-install-library`, verified version, native library, mapping
results and all nine vignettes.

Final offline `R CMD check --no-manual --no-build-vignettes` on the built
source archive finished Status: OK (zero errors, warnings or notes).
Installed tests passed 7,124 assertions with the same optional skip; examples
and all nine vignette code checks passed. Vignette rebuilding within check
was skipped because the source build had already rendered them. The initial
check required optional mudnester, which was unavailable, so the final check
used `_R_CHECK_FORCE_SUGGESTS_=false`. Logs:
`/tmp/agecraft-map-final-tests.log`, `/tmp/agecraft-map-check-offline.log`,
`/tmp/agecraft-map-build.log` and `/tmp/agecraft-map-binary.log`.

Git staging was blocked by the read-only .git mount; no commit or push was
made. Installation into the ordinary first R library was denied by filesystem
permissions; the staged copy is installed and verified, but the default library
remains unchanged. Build artifacts are available for local installation.
`git diff --check` passed.

---

# Development version 0.1.0.9008 — 2026-12-22

The validated-schemes branch advances from 0.1.0.9005 to 0.1.0.9008, above
main's 0.1.0.9007. NEWS groups the catalog and grouping API changes under
the new version. This version bump does not merge main or alter package code.

## Consistent grouping specifications

`age_interval()` uses `by = NULL` in place of `breaks` and accepts a
positive scalar width or a vector of exact cut points. Scalar widths use
`lower = 0, upper = 80` by default and append Inf to the generated cut
points. The last generated cut point starts the open-ended band, including
when the upper limit is not aligned with the width. Explicit vectors retain
their exact finite or infinite terminal boundary; paired endpoints retain
their existing positional interface. `categorize_age()` delegates numeric
group construction to the same constructor and defaults to upper 80, as
do the legacy wrappers. Specify upper 70 explicitly for the former default.
Scheme definitions and upstream mudnester fields remain unchanged.

Updated the public API fixture and adapted the historical scheme signature
test for the deliberate changes. Updated roxygen help, README, vignettes,
active examples/benchmark scripts and API policy. The focused final tests
passed 357 assertions, with no failures, warnings or skips. Roxygen help
regenerated; its existing private-method export-tag diagnostics remain.
The final development suite passed 6,671 assertions with zero failures or
warnings and one optional mudnester skip. All nine vignettes built; the new
Getting Started examples and rendered constructor help were inspected.
The final R CMD check completed with zero errors, zero warnings and four
notes (unverifiable remote clock, experiments directory, purrr_eval namespace
analysis and compiler flag). Installed tests passed 6,671 assertions with one
optional mudnester skip; examples and all vignette rebuilds passed.

---


# Mixed-unit scheme integration: 0.1.0.9007 — 2026-12-15

The maintainer approved retaining and publishing mixed-unit duration schemes.
Main now includes `mixed_age_scheme()` and `is_mixed_age_scheme()`, a concrete
age-scheme subclass with separately stored source bands and conversion rules.
Normalized day intervals reuse ivs and main's optimized classification engine.
Fixed-duration defaults apply only to the new class; ordinary age/scheme
approximation safeguards remain unchanged. Scheme serialization retains the
conversion factors; elapsed-day observations allow later classification without
retained birth dates. Policy/band edits rebuild intervals and track provenance.

Integration preserves main's classification/elapsed-age optimizations and local
age-conventions/benchmarking-vignette work. Version/date are 0.1.0.9007 and
2026-12-15. Initial evidence is archived separately from refreshed integrated
benchmarks. See [the integration report](mixed_unit_scheme.md) for results and
validation. The integrated development suite passed 6,845 assertions with no
failures/warnings and one optional skip. Package check passed with zero errors
and warnings, three existing notes, installed tests, examples and vignette
rebuilds. Historical branch-only status below
describes the pre-merge work.

# Mixed-unit duration scheme branch — 2026-12-15

Implemented on `codex/mixed-unit-scheme`, in an attached isolated worktree.
`mixed_age_scheme()` creates an `agecraft_mixed_scheme` subclass of the existing
age scheme, with source bands and separate saved fixed-duration conversion
metadata. The existing ivs day-coordinate engine handles classification and
coverage. The new class chooses duration conversion explicitly; ordinary scheme
and age defaults remain unchanged. Dates need not be retained. Validated policy
or band edits rebuild definitions and track derivatives atomically.

Full development suite: 6,773 passes, zero failures/warnings, one optional skip.
Paired synthetic benchmarks through one million observations and the class
architecture decision are in [the implementation report](mixed_unit_scheme.md).
No merge, version increment or dependency change is included. Package-check
passed with zero errors/warnings and three existing notes; installed tests,
examples and all nine vignette rebuilds passed. Details are in that report.

# Built-in scheme catalog

The package supplies ten complete nonoverlapping year-based partitions:
seven externally documented classifications and three Agecraft-defined schemes.
See [the catalog](age_scheme_catalog.md) for definitions, primary sources and
verification context. `list_age_schemes()` exposes structured metadata;
`get_age_scheme()` constructs independent values through the existing classes.
Detailed description and source context survive in scheme notes. General regular
bands use `age_interval()` and `age_scheme()`.

Integrated catalog validation on main (version 0.1.0.9006): development and
installed suites each passed 6,694
assertions, with no failures/warnings and one optional mudnester skip. R CMD check
completed with 0 errors, 0 warnings and three notes (existing experiments
directory, purrr_eval analysis and compiler flag). Examples and all nine vignette
rebuilds passed. See [the verification report](age_scheme_validation.md).

# Development version 0.1.0.9006 — 2026-12-14

## Elapsed-age and existing-age classification optimization

The maintainer approved integration of `optimization/elapsed-and-classification`
on 2026-12-14. The complete branch through 36fd3b5 has been merged into main.
The development version is incremented from 0.1.0.9005 to 0.1.0.9006; the recorded
performance measurements retain their original 0.1.0.9005 source identities.

Classification avoids observation-sized character/factor reconstruction and
membership tables for eligible disjoint numeric inputs. It constructs groups
from integer identifiers and shares binary interval search with the fused date
classifier. Current definitions and unit policies are still checked; overlaps,
interval observations and unmatched diagnostics retain the general path.
Fixed-duration Date/POSIXct calculations use vectorized seconds arithmetic,
retaining fractional rounding, subclass dispatch, recycling and all return types.
Calendar algorithms, public APIs, classes and runtime dependencies are unchanged.

On this host, one million five-year classifications under the default unmatched
policy improved from 254.9 to 43.9 ms and 210.5 to 11.5 MiB cumulative allocation.
With unmatched values allowed, time improved from 125.6 to 45.0 ms. Numeric days
and weeks at 100,000 observations improved from approximately 2.47 to 1.98 ms,
with allocation decreasing from 9.54 to 6.49 MiB. No meaningful regression was
found across 206 paired sweep cases; balanced acceptance found calendar and
fused-date calculations effectively unchanged. External comparisons retain
explicit distinctions between return values and metadata.

The optimization source passed 6,137 development assertions (zero failures or
warnings, one optional mudnester skip), 1,914 complete-result/diagnostic
comparisons, unchanged exports/formals/S3 registrations, and package check with
zero errors, zero warnings and two previously recorded purrr/compiler notes.
Version 0.1.0.9006 passed a fresh `devtools::check(document = FALSE)` with
0 errors, 0 warnings and the same two notes. Its installed test suite passed
6,137 assertions with zero failures/warnings and one optional mudnester skip.
Examples and all nine vignette rebuilds passed. Production-source hashes still
match the measured optimization implementation; all six reports and both figures
regenerate identically. The [integration validation record](../benchmarks/elapsed_and_classification/results/integration_0.1.0.9006_validation.txt)
links this version to the separately preserved check and installed-test logs.

The [investigation summary](../benchmarks/elapsed_and_classification/reports/optimization_summary.md)
and [reproduction guide](../benchmarks/elapsed_and_classification/README.md)
link all six reports, profiling, experiments, raw results and scripts. Original
comparative reports could not be located locally; historical figures were used
as context. Arithmetic indexing was rejected after boundary mismatches, and no
scheme-validation cache or compiled elapsed engine was adopted. The worktree
`.git` file is excluded from source builds. The separate mixed-age experiment
and untracked comparative pilot remain untouched.

---

# Development version 0.1.0.9005 — 2026-12-12

## Completed integration validation — 2026-12-12

Version 0.1.0.9005: full development and installed test suites each passed
6,065 assertions, zero failures/warnings, and one optional mudnester skip.
R CMD check completed with 0 errors, 0 warnings and the two existing
purrr_eval/compiler-flag notes. Examples and all nine vignette rebuilds passed.
[Cross-platform CI](https://github.com/RussJones007/agecraft/actions/runs/49033606278)
passed Linux release/devel/oldrel-1, macOS release and Windows release on 372144b.
The full run identified and resolved one historical-fixture constructor call;
its old type policy is normalized before reconstruction without changing its
behavioral assertions. S7 remains discussion only; no migration was introduced.
The maintainer has authorized integration into main with no new barriers.

## Logical overlap permission — 2026-12-12

Replaced the constructor argument, stored field and registry column `type` with
logical `allow_overlap = FALSE`. TRUE permits overlaps; NA/nonlogical values
are rejected. `complete` stays calculated; scheme summaries no longer expose
`covered`. Saved development `type` schemas are interpreted without mutating
inspection inputs, and real validated edits write the new field without
creating ancestry just for the schema conversion. Documentation and vignettes
use the new names. The batch has been committed and the maintainer has now
authorized full checks, cross-platform CI and merge if no barriers arise. Focused validation
passed 2,728 assertions, with no failures/warnings and one optional skip.

## Approved removal of bare-ivs inspection methods — 2026-12-12

Removed the two bare-ivs methods formerly in R/utils.r. Age-specific methods
remain independent. Bare intervals use dependency/base inspection behavior;
format() displays their boundaries. This follows separate maintainer approval
after the shared scheme refactor. Validation results are recorded in the
shared scheme implementation report's follow-up section. Development and
installed tests each passed 5,930 assertions with one optional skip; package
check passed with 0 errors, 0 warnings and the two existing notes, including
examples and all nine vignette rebuilds.

## Shared scheme architecture — 2026-12-12

Validation: 5,930 development and installed-test assertions passed, with one
optional mudnester skip. Package check: 0 errors, 0 warnings, the two existing
purrr/compiler notes; examples and all nine vignette rebuilds passed.
[Cross-platform CI](https://github.com/RussJones007/agecraft/actions/runs/49017443383)
passed Linux release/devel/oldrel-1, macOS release and Windows release on ff35c32.
Implementation remains on architecture/shared-scheme, pending review and merge.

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

Merged the completed `benchmarking` work into `main` after maintainer approval.
The version/date metadata and NEWS summary identify this integration separately
from the earlier class-prefix changes in 0.1.0.9003. Production algorithms are
identical to the already-tested performance branch; measured results retain their
original 0.1.0.9003 metadata rather than being relabeled as new benchmark runs.

NEWS records the complete infrastructure, fused calendar classification, R-only
unit conversion, measured gains, numerical/metadata safeguards, CI portability
work and remaining timing uncertainty. Full reports, figures and raw evidence
remain under `benchmarks/`.

Version 0.1.0.9004 passed `devtools::check(document = FALSE)` after integration:
0 errors, 0 warnings and the same two existing purrr/compiler notes. Its installed
suite passed 5,803 assertions with no failures or warnings and one optional
mudnester skip; examples and all nine vignette rebuilds passed. The source archive
has version 0.1.0.9004 and excludes benchmarks. Production R/C++ code and tests
match the validated `benchmarking` head `43f49fd`. The prior five-platform CI run
therefore covers the same algorithms; the metadata-only increment was checked
locally. See `benchmarks/results/integration_0.1.0.9004.txt` for the record.

---

# Performance benchmarking and optimization — 2026-12-12

Dedicated branch: `benchmarking`, based on clean/up-to-date main `95c3066`.
The maintainer approved the fused-engine proposal before production work.

- Permanent development benchmarks preserve the 898-case baseline, 908-case final
  sweep, paired acceptance measurements, profiling, environment/source metadata,
  figures and reports. Benchmark files are excluded from source packages.
- Date classification fuses shared calendar arithmetic with disjoint searching
  for supported year/month workflows. Existing staged calculation/classification
  remains the fallback and testing reference; public signatures, class/metadata,
  calendar precision, leap policies, unit rules and diagnostics are preserved.
  Paired million-row results improved about 2.2x with 81% less R-visible allocation.
- The R unit-conversion worker reuses the dependency-provided zero-offset scale
  across supported vectors. No hard-coded coefficients, caches, new dependencies
  or C++ unit system were added. Million-row mixed-unit classification improved
  about 75x in paired tests; all 49 supported unit pairs match original raw doubles.
- Final local development suite: 5,803 passing assertions, no failures/warnings,
  one optional mudnester skip. Final package check: 0 errors, 0 warnings, two
  existing purrr/native-compiler notes; installed tests, examples and nine
  vignette rebuilds pass. All five CI matrix jobs passed (Linux release/devel/
  oldrel-1, macOS release and Windows release).
- Windows CI checkout excludes already-build-ignored development reference PDFs
  with colon-containing filenames and scopes the index setting to checkout.
  Reference documents were not renamed or restructured.

See [the final performance report](../benchmarks/reports/performance_summary.md),
[fused-engine results](../benchmarks/reports/fused_engine_results.md),
[unit-conversion results](../benchmarks/reports/unit_conversion_results.md) and
[CI run](https://github.com/RussJones007/agecraft/actions/runs/48994527959).
The report explicitly records GC-sensitive timing variation in unchanged paths;
no uniform speedup across every operation is claimed. The maintainer approved
integration on 2026-12-12. The branch has been merged into main for development
version 0.1.0.9004, with no public API change.

---

# Package-prefixed S3 identifiers — 2026-12-12

Dedicated branch: `codex/package-prefixed-s3-classes`, based on main `a34f8f1`.
The four domain class identifiers are `agecraft_age`, `agecraft_interval`,
`agecraft_group` and `agecraft_scheme`; external parent order is preserved.
Summary-result classes also carry the prefix. Public constructors, predicates,
coercions, accessors and generics keep their existing names and signatures.

The audit verifies unchanged 30 function exports, 109 S3 registrations, method
signatures and numeric preset datasets. Ninety-eight methods have class-derived
renames, including both arithmetic dispatch stages. No old class parents or S3
registrations are retained. Old saved objects and downstream methods require
explicit reconstruction/renaming; no automatic migration is supplied. Historical
fixtures remain unchanged; the release API fixture contains only approved renames.
See [the implementation report](s3_class_prefix_refactor.md) and complete method
mapping for compatibility guidance, documentation and validation evidence.

Baseline: 5,303 passing assertions, no failures/warnings, one optional mudnester
skip; package check 0 errors, 0 warnings, two existing purrr/compiler notes.
Post-change full suite: 5,327 passing assertions, no failures/warnings, the same
optional skip. Final package check: 0 errors, 0 warnings, the same two notes; installed tests,
examples and all nine vignette rebuilds pass. Rendered class/summary help and
32 pkgdown reference targets were checked. Parsed-code comparison confirms all
30 R modules differ only in the approved identifiers.
The branch is prepared for review without merging into main.

---

# Development version 0.1.0.9003 — 2026-12-11

Incremented the development version to package classification consolidation and
explicit numeric-boundary conversion. NEWS separates these changes from the
0.1.0.9002 generic-inspection refinement. The maintainer authorized committing
and pushing this version to GitHub; this supersedes the prior uncommitted status
without authorizing a package release, CRAN submission or website publication.

Implementation validation at 0.1.0.9002 passed 5,303 assertions with no failures
or warnings and one optional dependency skip. Package check had 0 errors,
0 warnings and two existing notes, including nine vignette rebuilds. The
metadata-only 0.1.0.9003 update passes version verification and all 69 targeted
release-API/boundary assertions with no failures, warnings or skips. The complete
suite/check was not repeated for metadata-only changes; git diff --check passes.

---

# Classification consolidation and explicit numeric cuts — 2026-12-11

The maintainer lifted the API freeze for deliberate simplification. The redundant
ordinary classification generic and its ten methods are removed without a
deprecation period. categorize_age() is the recommended ordinary interface and
remains a single ordinary function with its existing signature and outputs.
Date-based and all-membership interfaces retain their specialized roles.

Numeric as_age_interval() input now uses consecutive boundaries only. A finite
last cut is exclusive; Inf is required for an open-ended top band. Empty numeric
input stays empty; one numeric boundary errors. Character completed-age labels
and scalar classification widths retain their existing meanings. Shared private
unit/matching helpers were retained under neutral names, and existing regression
coverage was moved to the primary interface. Current guides/help/navigation are
updated; historical audit records are preserved with superseding links.

The explicitly reviewed fixture contains 30 function exports and 109 S3
registrations, with no changes to surviving formals, classes or preset values.
See [the consolidation report](api_review/classification_consolidation.md) for
compatibility implications, boundary examples and validation results.

Validation: 5,303 passing assertions, no failures/warnings, one optional
installed-mudnester skip. Package check: 0 errors, 0 warnings, 2 pre-existing
purrr/compiler notes, including installed tests/examples and nine vignette
rebuilds. The API audit resolves all exports/methods; all 30 interoperability
properties are observed. Help examples, Rd checks and reference-topic checks pass.
Changes remain uncommitted and unpushed; the development version is unchanged.

---

# Development version 0.1.0.9002 — 2026-12-11

Incremented the development version to package the completed API refinement.
NEWS separates the shared accessor, read-only units, statistical/interval
summaries and scheme formatting from the 0.1.0.9001 audit/correctness baseline.
The maintainer has authorized committing these changes and pushing main to
GitHub. This supersedes the earlier instruction to leave refinement uncommitted;
it does not authorize a package release, CRAN submission or website publication.

The implementation was validated at 0.1.0.9001 with 5,268 passing assertions,
no failures/warnings and one optional dependency skip; package check had 0 errors,
0 warnings and two existing notes. The version-only 0.1.0.9002 update passes version verification and all 30
release API assertions with no failures, warnings or skips. git diff --check
also passes. The complete suite/check was not repeated for metadata-only changes.

---

# API refinement and generic integration — 2026-12-11

The audit/correctness baseline was committed as a7f125d at development version
0.1.0.9001. Subsequent authorized refinements remain uncommitted for review:

- age_intervals() validates existing interval, assignment and scheme definitions;
  class-specific accessors retain their signatures, validation and return values.
- Read-only base units() methods return symbolic_units or unspecified NULL.
  Assignment units describe category definitions rather than original observations.
  Unusual permitted interval labels remain inspectable as unvalidated symbols.
- Measured-age summaries use fractions and expose statistics, unit and counts.
  Interval summaries expose counts, extrema, overlap and internal-span gaps;
  they do not infer an external population domain. New supporting print/format
  methods preserve useful base data-frame summary behavior.
- Scheme formatting returns one concise description without changing identity,
  verification, coverage or existing print/summary responsibilities.

The reviewed release fixture now records 31 function exports and 119 S3
registrations (one export and 15 registrations added). Existing formals/defaults,
class hierarchies, classification semantics, preset data and compatibility
interfaces are unchanged. API policy, help, primary guides and the existing
pkgdown reference organization are updated. Broad dots/coercion changes, unit
setters, classification consolidation and cut.age remain deferred.

Validation: 5,268 passing assertions with no failures/warnings and one optional
installed-mudnester skip; installed-package tests match. Package check: 0 errors,
0 warnings, 2 pre-existing purrr/compiler notes, including examples and all nine
vignette rebuilds. API audit resolves all exports/methods; all 30 interoperability
properties are observed. Rd checks, affected help examples, report examples and
reference-topic checks pass. Final help return-type clarification was regenerated
and rechecked after the package check, with no runtime/signature changes.

See [the implementation report](api_review/api_refinement_implementation.md) for
signatures, design decisions, compatibility effects, explicit snapshot review,
performance smoke checks, evidence and remaining CRAN/downstream limitations.
No refinement commit, push, merge, website publication or release was performed.

---

# Development version 0.1.0.9001 — 2026-12-11

Incremented the development version after the public API/class-method audit and
its F4/F2/F1 correctness fixes. NEWS records the audit, numeric-boundary parsing,
inherited-unit retention, scheme table schema correction, and factor-conversion
documentation since 0.1.0.9000. Existing full-suite validation is recorded below.
This baseline is being committed before the separately authorized generic and
accessor refinement. Refinement implementation will remain uncommitted; no push
or publication is authorized.

---

# Public API review correctness follow-up — 2026-12-11

Implemented the authorized fixes in order F4, F2, then F1 against development
version 0.1.0.9000. The original function-review evidence remains a pre-fix
snapshot at commit 55d9dd2; it should not be interpreted as current behavior.

- F4: character interval parsing consumes complete numeric tokens. Standalone
  labels no longer have an arbitrary three-digit limit; ranges/open-ended labels
  no longer truncate endpoints to seven digits. Text values at or above `2^53`
  are rejected to prevent rounding, end-plus-one collapse or overflow. The stale
  colon-separator claim is removed; colon input remains unsupported.
- F2: interval classification output retains inherited observation units for
  unitless definitions. Explicit definition coordinates remain unchanged in
  either conversion direction. Regression cases cover age/units/interval inputs,
  missing and unmatched observations, empty inputs/definitions, date-based
  classification and preservation of original definitions.
- F1: scheme data-frame conversion has the six documented group columns;
  `optional` controls name checking and is no longer an extra data column.
  Tests protect row names, coordinates, units, provenance metadata and use
  inside `data.frame()`.

Compatibility implications are recorded in NEWS and API_POLICY: previously
incorrect long text bounds change, unrepresentable text bounds now error,
interval results gain previously missing inherited units, and consumers of the
accidental `optional` column must adjust. Base factor conversion retains its
existing display-dependent behavior, now explained in help and README.
Reserved-dot validation and broader API/generic/accessor proposals remain
deferred. No exports, signatures, defaults, class representations or dependencies
changed, and the release API snapshot is unchanged.

Roxygen documentation was regenerated. All four affected help topics passed
Rd checks and their extracted examples executed; rendered text was reviewed.
`devtools::test()` passes 4,729 assertions with zero failures/warnings and one
optional installed-mudnester skip (66 seconds), including the unchanged release
API snapshot. Each of the three focused regression suites failed against its
pre-fix implementation and passed after the corresponding correction. There
are 55 additional passing assertions versus the reviewed baseline.

`git diff --check` passes. No full package check or vignette rebuild was run for
this follow-up. Temporary logs: `/tmp/agecraft-f4-before.log`,
`/tmp/agecraft-f4-after.log`, `/tmp/agecraft-f2-before.log`,
`/tmp/agecraft-f2-after.log`, `/tmp/agecraft-f1-before.log`,
`/tmp/agecraft-f1-after.log`, `/tmp/agecraft-correctness-full-tests.log`,
`/tmp/agecraft-correctness-document.log`, and
`/tmp/agecraft-correctness-help.log`.
No commit, push, package release or external publication was performed.

---

# cli diagnostics migration — 2026-12-11

Development version 0.1.0.9000 adds cli to Imports and routes package-owned
errors, warnings and existing notices through private literal-safe helpers.
Invalid age values and interval bounds, reversed date pairs, unmatched ages and
multiple matches include bounded offending indices or values and remedies.
Existing classification/scheme condition classes and count metadata remain;
new invalid-age, invalid-interval and unit-conversion classes share an
agecraft_error parent. Public calls are attributed to package entry points.

Validation predicates, checkmate's date-class assertion, vctrs/ivs representations,
calendar/leap-day rules, conversion safeguards and overlap/gap/unmatched policies
are preserved. Dependency-owned conditions and the internal native equal-length
assertion remain unchanged. Message text/layout and simpleError/simpleWarning
inheritance change; callers matching exact text/classes may need adaptation.

The baseline inventory and trigger/treatment decisions are in
`cli_diagnostic_inventory.md`; contributor conventions are in
`coding_guidelines.md` section 12. README and NEWS summarize the changes.
The introductory vignette had two pre-existing execution failures (a mismatched
reference-date variable and six event names for five dates); these are corrected,
and event examples no longer overwrite the original birth-date sample.

Validation: devtools::test() passes 4,674 assertions with zero failures/warnings
and one optional installed-mudnester skip. The 25 focused diagnostic assertions
cover classes, literal braces, bounded indices/values, public calls, metadata,
ASCII/no-colour output and quiet successful computations. The introductory
vignette renders separately. devtools::check() rebuilds all nine vignettes and
passes installed tests/examples with 0 errors, 0 warnings and 2 existing notes
(purrr foreign-call registration and the local compiler flag). Logs are
`/tmp/agecraft-cli-tests-complete.log` and `/tmp/agecraft-cli-check-verified.log`.
No public signatures or exports changed; no release or remote push is performed.

---

# cli diagnostics migration preparation — 2026-12-11

Started development version 0.1.0.9000 after the local 0.1.0 build.
The next work audits user-facing conditions and introduces namespace-qualified
cli diagnostics while retaining checkmate validation, public signatures,
condition metadata, and calculation/classification semantics. Implementation
and verification are pending; the preparation commit changes no runtime code.

---

# Local build and installation — 2026-12-10

Built source and Linux x86-64 binary archives for version 0.1.0 from revision
9b593ed, rebuilding vignettes, and installed the binary into the configured user
R library at `/home/russ/R/x86_64-pc-linux-gnu-library/4.5/agecraft`. This replaces
the previously installed 0.1.0.9025. Build and verification use R 4.6.2.

Fresh-process checks pass for the installed version/path, native library, public
exports, date classification, leap-day policies, retained category definitions,
overlap checks, nine vignettes, and citation. Artifacts, hashes, and validation
are recorded in `docs/local_installation.md`; archives/logs remain in `build/`.
No package behavior changed and the full suite was not rerun for installation.

Phase 6 is deferred at the maintainer's request. No website or public release was
published. Existing downstream coordination and final release checks remain.

---

# Phase 5 documentation and vignettes — 2026-12-10

Completed the 30-export help audit and nine-guide review. Added missing help
contracts/navigation, corrected inherited legacy calc_age() claims and the
partition/completeness distinction, fixed stale unmatched-warning defaults and
an inconsistent introductory names/bounds example. Registered the latest
cultural/measurement background as one canonical package vignette and restored
its 24-entry bibliography. Targeted source/claim review is recorded separately
from exhaustive scholarly verification.

All nine guides rendered in fresh R processes with caching disabled and
unexpected errors treated as failures; internal links and all citations resolve.
Two intentional v07 error displays remain. Final runnable help examples and
15 runnable README blocks pass. Updated package help, README, DESCRIPTION
prose/URLs, NEWS, contribution guidance and the MIT copyright holder. Retained
the logo and default metadata-based citation. Runtime expressions, public API,
namespace, dependencies, version 0.1.0 and class representations are unchanged.

Original Quarto drafts, generated assets and the supplied reference collection
are preserved but excluded from package builds, removing their portability
errors. Existing purrr foreign-call and local compiler-flag notes remain.
Package check: 0 errors, 0 warnings and 2 notes, including 4,616 passing assertions
(one optional mudnester skip), examples and vignette rebuilding. The subsequent
metadata-only preparation date was validated by reinstalling and checking the
default citation with warnings treated as errors.
The full report is `docs/phase5_documentation_report.md`; evidence is under
`docs/audits/phase5-2026-12-10/`. Phase 6 pkgdown website work is next.
Downstream coordination, cross-platform release checks, and final release
readiness remain separate; no website or package release was published.

---

# Phase 4 local testing and QA — 2026-12-10

Completed the local correctness and coverage review for release 0.1.0. The full
suite passes 4,616 assertions with no failures/warnings and one optional
installed-mudnester skip. Added 142 assertions for an independent base-R
Gregorian reference, native fallback, 100,000-row shared/paired date
classification, public validation, legacy dispatch and randomized set algebra.
No runtime code, public API, dependencies, or class representations changed.

Covr measured coverage increased from 95.94% to 97.30%; every measured native
calendar line executes. All 30 exported functions and 100/104 registered methods
execute; remaining wrappers and defensive/optional paths are reviewed in
`docs/phase4_qa_report.md`. Before/after inventories, source hashes, 30 passing
interoperability probes and validation records are retained under
`docs/audits/phase4-2026-12-10/`.

The final package check rebuilds vignettes and passes installed tests/examples;
its raw status remains 2 errors, 1 warning and 2 notes. Existing portability
findings and purrr/compiler diagnostics remain release
work. No remote/cross-platform run or full downstream integration was performed.
The installed tarr.pop dependency requirement still exceeds 0.1.0; coordinate
that metadata and its unit-handling policy separately. Phase 5 documentation and
vignette completion is next; local QA completion is not CRAN readiness.

---

# Phase 3 architecture/API audit and freeze — 2026-12-10

Reviewed all four class roles, 30 function exports, 104 S3 registrations, and
three preset names. Retain S3/vctrs ages and ivs intervals, ordered-factor
assignments with vctrs methods, and composed S3 scheme metadata. No S7 experiment
or migration was justified. The release API fixture and test now guard exports,
function/method formals, registrations, class hierarchies, and preset names/values
for 0.1.0. Intentional surface changes require compatibility review and an
explicit snapshot update. Parsed R runtime expressions match the Phase 2 commit;
this task changes documentation, audit tooling, and tests, not behavior.

Documented validated vctrs/dplyr binding, direct data.table metadata loss and
unit-validation limits, unsupported native interval-record columns, and ordinary
boundary-table alternatives. Clarified retained numeric-input and converter
differences, NA-name normalization, and the interval-coercion help title.
The audit report and inventories are in `docs/phase3_api_audit.md` and
`docs/audits/phase3-2026-12-10/`.

Downstream coordination remains: installed/checked-out tarr.pop declares
agecraft >= 0.1.0.9021, above the approved 0.1.0 release; its inspected grouping
pattern can also mix unitless source labels and explicit target units. Source
and small matching probes are not a full downstream integration run. No downstream
source edits or cube operations were performed. Coordinate these items before
claiming release compatibility; Agecraft's unit contract and version remain.

Full suite: 4,474 passing assertions, no failures/warnings, one optional mudnester
skip. Installed API snapshot tests and examples pass. Generated help passed Rd
checks and rendered-text/example review; the scheme vignette rendered with the
new binding example. Existing package-check portability errors/warning and
purrr/compiler notes remain. Logs: `/tmp/agecraft-phase3-final-tests.log`,
`/tmp/agecraft-phase3-docs.log`, `/tmp/agecraft-phase3-release-check.log`.
Phase 3's Agecraft audit/API freeze is complete; Phase 4 testing/QA is next.

---

# Phase 2 performance evaluation and optimization — 2026-12-10

Completed the release benchmark/evaluation and selected a guarded R fast path
for numeric ages against disjoint, nonmissing interval definitions. Sort local
boundaries, search with base R, check exact exclusive ends/gaps, and map results
back to original category indices. Overlap, missing-definition, and interval
observation matching retain ivs. Validation, diagnostics, units, metadata, and
public outputs are unchanged; no production C++ or dependency was added.

Reproducible scripts compare the original path, base R and native numeric
prototypes, and C++ composition of the existing calendar kernel with matching.
Before/after runs cover 1,000 through 2,000,000 observations with 199 timing rows
and 489 passing correctness checks each. The report, raw CSVs, environment records,
and source hashes are retained under `docs/performance_phase2.md` and
`docs/benchmarks/phase2-2026-12-10/`. A supplemental benchmark measures the real
default unmatched policy. Main timings select `"allow"` explicitly.

One-million-observation yearly classification improved from 242.43 to 103.49 ms;
the date workflow improved from 378.92 to 189.43 ms on this host. R-tracked
allocations fell from 175.85 to 118.33 MiB and 259.79 to 202.26 MiB respectively.
Small-input timing gains are not material. Retain the current calendar kernel
and R metadata calculations; defer further native work absent demonstrated need.

Full suite: 4,444 passing assertions, no failures or warnings, one optional
mudnester skip. New tests compare 100 randomized disjoint definitions against
ivs and retain edge/fallback behavior. Package check passed installed tests and
examples but retains the existing 2 portability errors, 1 warning, and 2
purrr/compiler notes. No vignette rebuilding or roxygen generation was needed
for this performance change. Logs: `/tmp/agecraft-phase2-optimized-tests.log`,
`/tmp/agecraft-phase2-check.log`. Phase 2 findings are ready for review; Phase 3
architecture/API audit is next.

---

# Phase 1 accepted — 2026-12-10

The maintainer accepted completion of release-roadmap sections 1.1–1.6.
The roadmap now records checked acceptance criteria, the approved behavior and
API decisions, and explicit deferral of date-boundary/C++ optimization to Phase 2.
The latest implementation evidence remains 4,135 passing assertions (one optional
mudnester skip), checked help/examples and scheme vignette, and passing installed
tests/examples within package check. This closure changes documentation only;
no new executable validation was run. Existing portability findings and
purrr/compiler notes remain for release-readiness work. Phase 2 performance
evaluation is next; completion of Phase 1 does not authorize release submission.

---

# Classification diagnostic breakdowns — 2026-12-10

Completed release-roadmap section 1.6. With maintainer approval, unmatched
classification now warns by default; `agecraft.classify.unmatched = "allow"`
opts out and `"error"` retains strict mode. The shared path counts unmatched
present observations outside versus within the effective domain, respecting
explicit scheme domains and unit-conversion coordinates. Date-based
classification retains the scheme when delegating so its explicit domain is
available. Numeric within-domain failures are gaps; interval-valued failures
are described as lacking a single containing category. Missing inputs remain
quiet, and definitions lacking any effective domain are reported separately.

Multiple-match errors count affected observations; overlap resolution and
all-membership policies, return types/columns, and assignments are unchanged.
Unmatched conditions expose structured counts. Updated generated help, README,
scheme vignette, NEWS, API policy, roadmap, and intentional unmatched fixtures.
New regressions cover default/strict/allow policies, explicit versus inferred
domains, both conversion directions, date classification, interval containment,
missing/empty inputs, and multiple-match counts.

Full tests: 4,135 passing assertions, no failures or warnings, one optional
mudnester skip. Roxygen regeneration and Rd checks succeeded; rendered help and
the executable scheme vignette's diagnostic example were reviewed. Logs:
`/tmp/agecraft-diagnostics-final-tests.log`, `/tmp/agecraft-diagnostics-docs.log`,
`/tmp/agecraft-diagnostics-check.log`.

Package check without vignette rebuilding passed installed tests and examples,
but still reported 2 errors, 1 warning, and 2 notes from existing filename/path
portability issues, purrr foreign calls, and a local compiler flag. The scheme
vignette was rendered separately. Those release blockers remain unresolved.

---

# Direct birth-date classification — 2026-12-10

Implemented `categorize_age_from_dates(birth_date, reference_date, by,
unit = NULL, leap_day, multiple, output)` as an additive public interface.
Explicit shared or corresponding reference dates use existing size rules.
Schemes or intervals supply the calculation unit; unitless definitions require
an explicit supported unit, and conflicting units error. Date/POSIXct handling,
fractional precision, calendar anniversaries, leap-day policies, time zones,
missing/reversed dates, unmatched observations, overlap resolution, and factor
or interval output delegate to existing calculation and classification code.
No boundary-shifting algorithm, approximation, or new dependency was added.

Updated generated function help, README, scheme vignette, API policy, NEWS,
roadmap, and the additive-export migration assertion. New tests compare the
two-step workflow across all seven units, shared/paired dates, both leap-day
policies, and both output formats; additional cases cover fractional boundaries,
time zones, empty/missing inputs, invalid inputs/units/sizes, and diagnostics.
The full suite passed 4,109 assertions with no failures or warnings and one
optional mudnester skip. The help passed Rd validation and rendered text review;
its extracted examples ran. The scheme vignette rendered with executable
examples and its new section and parity example were inspected. Logs:
`/tmp/agecraft-date-interface-verified-tests.log`,
`/tmp/agecraft-date-docs.log`, `/tmp/agecraft-date-verified-check.log`.

Package check without vignette rebuilding passed installed tests and examples.
It still reported 2 errors, 1 warning, and 2 notes from the recorded filename/path
portability problems, purrr foreign calls, and a local compiler flag. The scheme
vignette was rendered separately. These release blockers remain outside this
feature's scope; reference files and generated vignette assets were unchanged.

---

# Birth-date classification review — 2026-12-10

Section 1.5 review confirms that direct date classification is outstanding.
The existing calculate-then-classify workflow already supplies the calendar,
unit, fractional precision, matching, and diagnostic building blocks. Recommend
an additive wrapper with explicit reference dates and existing size rules before
evaluating boundary-shifting optimizations. Proposed interface decisions and
acceptance concerns are recorded in `docs/release_plan.md`; no new date API or
production change was made during this review.

Local examples verified common/paired reference dates, missing births, leap-day
policies, and rejection of direct Date input. Focused calendar/classification
tests passed 263 assertions with no failures, warnings, or skips. Logs:
`/tmp/agecraft-birth-date-review.log`,
`/tmp/agecraft-birth-date-review-tests.log`.

---

# Scheme construction and edit warnings — 2026-12-10

Implemented the maintainer's section 1.4 decisions: retain inferred and explicit
domains; add `warn_overlap = TRUE` and `warn_incomplete = TRUE` at the end of
`age_scheme()`. Overlapping classifications warn, as do gaps in explicit intended
domains. Inferred domains do not produce incomplete-coverage warnings. Independent
FALSE opt-outs persist through edits and serialization as presentation preferences,
without extending the scheme's list schema or derivative definition. Legacy
objects retain default warnings. Invalid flags are rejected.

Changed overlapping bounds and changed explicit-domain gaps warn during edits;
descriptive edits, classification, inspection, and validation remain quiet.
Partition overlap and out-of-domain errors remain. Updated roxygen help, API
policy, release notes, roadmap, scheme vignette, and intentional test fixtures.
The private mudnester conversion's existing warn control also controls coverage
diagnostics. The full suite passed 3,972 assertions with no failures or warnings
and one optional mudnester skip. The scheme vignette rendered with executable
examples; its warning output and explanatory text were inspected. Generated help
passed Rd validation and rendered text review. Logs:
`/tmp/agecraft-coverage-warnings-final-tests.log`,
`/tmp/agecraft-warning-vignette.log`, `/tmp/agecraft-warning-check.log`.

Package check without vignette rebuilding passed installed tests and examples;
existing filename/path portability errors and warning remain, along with purrr
foreign-call and local compiler-flag notes. These are the previously recorded
release blockers, not a clean release check. The scheme vignette was rendered
separately as described above.

---

# Derived scheme characteristics audit — 2026-12-10

Release roadmap section 1.4 was checked against existing coverage, summary,
and validated replacement behavior. Inferred or explicit intended domains,
calculated completeness, and calculated overlaps already support checking
mathematical partition status without storing another flag. Completeness is
protected from assignment and recalculated after edits. Roadmap differences
concerning explicit domains and construction warnings await the maintainer's
decision; no production behavior or public API changed.

Added a four-state regression matrix with assignment-protection checks.
Focused coverage, inferred-domain, methods, provenance, and overlap tests passed
844 assertions with no failures, warnings, or skips. No full suite or package
check rerun for this test/documentation-only audit. Log:
`/tmp/agecraft-derived-audit-tests.log` (temporary local artifact).

---

# Public overlap detection — 2026-12-09

Release target: **0.1.0**, selected by the maintainer and recorded in DESCRIPTION.
Added `has_overlaps()` with validated S3 methods for `age_interval` and
`age_scheme`. Schemes delegate to their interval vectors. The existing sorted
start/running maximum overlap algorithm is now shared with scheme coverage
validation. Adjacent right-open intervals do not overlap; duplicates and nesting
do. Missing intervals are ignored, so empty/all-missing inputs return FALSE.
Existing classification, coverage, units, and provenance policies are unchanged.

Roxygen documentation and registrations were regenerated. The full test suite
passed 3,885 assertions with no failures or warnings; one optional mudnester test
was skipped because that package is not installed. The new help topic passed
Rd validation; its extracted examples ran successfully and rendered text was
reviewed. Release preparation also adds concatenation regression coverage and
records the decisions and assessment for sections 1.1–1.3 in
`docs/release_plan.md`. Logs: `/tmp/agecraft-overlaps-tests.log` and
`/tmp/agecraft-overlaps-final-check.log` (temporary local artifacts).

Final package check with vignette rebuilding disabled: installed tests and
examples passed, but R CMD check reported 2 errors, 1 warning and 2 notes.
Existing reference filenames and generated vignette paths fail portability
checks; notes concern purrr foreign-function calls and a local compiler flag.
The full-vignette check built and rebuilt the vignettes successfully but captured
the export-baseline test before its correction; the final check verifies that
correction. Reference files and generated vignette assets were not modified.
These package-level findings remain release blockers to assess separately.

---

# Vignette navigation and age workflow — 2026-11-22

All eight HTML vignettes include a shared right-margin table of contents on
screens at least 1100px wide. Narrow screens and print use an in-flow TOC.
The shared stylesheet retains the standard rmarkdown vignette appearance and
keeps figures and wide tables within the reading column.

Vignette 02 is `v02-age-workflow` (formerly `v02-age-reporting-workflow`). Its two
main sections cover a quick completed-year calculation and grouping workflow,
then a deeper analysis using fractional ages, date review, classification, a documented
scheme, coverage checks, and a frequency table of age groups. A saved analysis
bundle retains record assignments, review counts, the scheme and calculation
choices. The vignette links to `v06-age_scheme_selection` for choosing boundaries.
README navigation follows the new filename; direct vignette calls must use it.
No package APIs or calculation behavior changed.

Validation: all eight vignettes rendered with executable examples, and the source
package built with vignettes. Browser checks covered 1440, 1100, 1099, 768 and
390px widths, TOC anchors/navigation, and print positioning. Wide and narrow
screenshots were inspected. Logs: `/tmp/agecraft-vignette-render.log` and
`/tmp/agecraft-vignette-build.log`. No package test suite was run for this
vignette-only change.

---

# Reporting workflow and terminology — 2026-11-22

Development version: **0.1.0.9025**. Reference help distinguishes interval
representation from analytical assignment, defines completeness relative to the
effective domain, and explains mathematical partitions separately from the
existing non-overlap validation policy. APIs and executable behavior are unchanged.

The eight vignettes use `v01`–`v08` filename prefixes. The second is now
`v02-age-reporting-workflow`, with a connected synthetic surveillance example,
dplyr pipelines, record accounting, interval and scheme examples, and sourced
CSTE event-date context. dplyr is a suggested vignette dependency. README and
help links follow the renamed files. Age-display tests accept parenthesized
units and optional spacing before vector length.

`devtools::document()` succeeded. `devtools::test()` passed 3,742 assertions with
no failures or warnings; one optional mudnester test was skipped because that
package is not installed. Log: `/tmp/agecraft-9025-validation.log`.
Source/binary builds and user-library installation follow this commit.

---

# Installed HTML vignette order correction — 2026-11-21

Title prefixes alone did not reorder the installed HTML vignette index: that
index preserves file-based metadata order, whereas `getVignetteInfo()` sorts
titles. Added matching 01–08 filename prefixes and updated README links,
cross-vignette HTML links and the direct vignette call in age help. Direct
vignette names now include the numeric prefix; the titles retain their numbering.

Regenerated roxygen help, built all vignettes and installed the source archive
into `/tmp/agecraft-vignette-order-lib`. Verified the actual installed
`doc/index.html` lists the eight vignettes in the requested order, every linked
vignette exists, and relative links between installed vignette HTML files resolve.
Also verified installed `Meta/vignette.rds` order and matching titles. No full
test suite was run for this documentation/link change. Build/install log:
`/tmp/agecraft-vignette-order-build.log`. The normal installed user library was
not changed.

---

# Class help and age-group constructor documentation — 2026-11-21

Clarified that `age_group()` constructs an `age_group` object with classes
`c("age_group", "ordered", "factor")`, representing supplied labels through
factor codes/levels and retaining one interval definition per category. Added
`age_group-class` help for representation, creation, accessors, missing/unused
categories, supported operations and information not retained. Added
`agecraft-classes` help introducing age values, interval definitions, category
assignments and schemes with a connected classification example. Constructor,
package and README links make both new topics discoverable.

Documentation only: existing executable expressions were compared with HEAD
and are unchanged; the new roxygen source contains only NULL topic sentinels.
`devtools::document()` completed without warnings on the final run. Parsed and
checked all four affected Rd topics with `tools::checkRd()`, rendered HTML/text
help and reviewed headings, content and class-reference links. Extracted and
ran the examples from all four topics successfully and verified the two new
help aliases. The full test suite and package check were skipped as requested.
Temporary logs: `/tmp/agecraft-class-help-document.log` and
`/tmp/agecraft-class-help-validation.log`.

---

# Inferred scheme domains and calculated completeness — 2026-11-21

Removed `complete` from `age_scheme()` arguments. NULL domains now infer the
enclosing interval span with `ivs::iv_span()`; explicit domains still declare
intended coverage and must contain every interval. The stored NULL preserves
automatic inference after edits. Completeness is calculated using domain set
difference and is read-only through ordinary replacement. Summaries report
effective bounds and `domain_inferred`, with matching calculated `complete` and
`covered` fields. Overlap remains independent of coverage.

Legacy list schemas remain readable, including unknown completeness. Summaries
calculate coverage without changing saved objects; subsequent substantive or
descriptive edits normalize completeness without manufacturing ancestry.
Existing nonmissing completeness values must agree with actual coverage.
Derivative tracking still records changes to intervals, type and domain.

This is an intentional constructor compatibility change: remove named `complete`
arguments, name metadata arguments after `domain`, and check
`isTRUE(summary(scheme)$complete)` where complete coverage is required. Updated
registry/import callers, examples, four vignettes, README, API/design documents,
and roxygen help. Organization identifies the issuer; source identifies the
document, dataset or specification.

Validation used a clean snapshot of the proposed commit to exclude separate
uncommitted user edits to the age header, DESCRIPTION and documentation guidance.
`devtools::document()` completed; scheme/conversion/import tests passed 1,899
assertions with one optional mudnester skip. Full snapshot `devtools::test()`
passed 3,742 assertions, zero failures/warnings and one optional skip.
`devtools::check(document = FALSE)` completed with zero errors/warnings and the
same two environment/dependency notes: `purrr_eval` registration and the compiler
flag `-mno-omit-leaf-frame-pointer`. Installed tests, examples and all vignette
rebuilds passed. Rendered constructor/summary help and scheme/class guides were
reviewed; the final class-guide prose was rendered separately after review.
The staged diff passed `git diff --cached --check`.

Temporary logs: `/tmp/agecraft-scheme-simplify-focused.log`,
`/tmp/agecraft-scheme-snapshot-tests.log`,
`/tmp/agecraft-scheme-simplify-check.log`, and
`/tmp/agecraft-scheme-simplify-help.log`.

---

# Session options and reversed-date warnings — 2026-11-21

Implemented four validated, call-time session defaults through private
`get_option()`, wrapping base `getOption()` without modifying session state:

- `agecraft.end_before_start = "warn"`: reversed date pairs become missing and
  issue one counted warning; `"error"` retains strict rejection. No argument was
  added to `calculate_age()`. All output formats and the `calc_age()` wrapper
  share the policy. `age_auto_unit()` masks once before its three calculations.
- `agecraft.display.fractional = FALSE`: supplies omitted `fractional` arguments
  for age formatting/character conversion, including print and tibble display.
  Explicit arguments override it; storage and classification remain unchanged.
- `agecraft.compare.ambiguous = "allow"`: supplies omitted `ambiguous` arguments
  for comparisons; supports `"warn"` and `"error"` with explicit overrides.
- `agecraft.classify.unmatched = "allow"`: supports counted warnings or errors
  for present unmatched observations in `categorize_age()`, `age_cat_iv()` and
  `classify_age_scheme()`. Missing inputs are excluded. Interval containment,
  conversion safeguards and multiple-match policies are unchanged.

Updated function Details, README, API policy, NEWS and five vignettes. The
getting-started guide executes a reversed-date example, showing one warning
and valid/missing results. Regenerated help and reviewed rendered Details and
the updated text/output in the five built vignette HTML files.

Validation: `devtools::document()` completed. The full `devtools::test()` run
passed 3,701 assertions with zero failures/warnings and one optional mudnester
skip, including 211 new option assertions. `devtools::check(document = FALSE,
check_dir = "/tmp/agecraft-options-check")` completed with zero errors, zero
warnings and the same two notes as the earlier character-method check:
`purrr_eval` foreign-call registration and the compiler flag
`-mno-omit-leaf-frame-pointer`. Examples, installed tests and all vignette
rebuilds passed. `git diff --check` passed. Temporary logs:
`/tmp/agecraft-options-tests.log`, `/tmp/agecraft-options-check.log`, and
`/tmp/agecraft-options-help-review.log`.

---

# Age character coercion — 2026-11-21

Added registered `as.character.age(x, ..., fractional = FALSE)`, delegating to
the existing age formatter. Labels show completed units by default, optionally
fractions, without unit suffixes. Names and missingness are preserved; age/unit
metadata is dropped. Numeric storage and calculations are unchanged.

Added regression tests, method help, class/README guidance and an API policy
entry. `devtools::document()` completed and the rendered method help was reviewed.
`devtools::test()` passed 3,490 assertions with no failures or warnings and one
optional mudnester skip. `devtools::check(document = FALSE)` completed with zero
errors, zero warnings and two notes: `purrr_eval` foreign-call registration and
the compiler flag `-mno-omit-leaf-frame-pointer`. Examples, installed tests and
vignette rebuilds passed. Logs: `/tmp/agecraft-character-tests.log` and
`/tmp/agecraft-character-check.log`. `git diff --check` passed.

---

# RcppDate calendar-age experiment

On `experiment_RCPP`, `calculate_age()` computes calendar years and months
in one C++ pass over validated civil-date pairs. The fractional result uses
the days elapsed between anniversaries anchored to the original birth date.
The completed-only formats skip the fractional calculation. The R calculation
handles fractional day counts or dates outside the C++ calendar range.

Yearly anniversaries for February 29 births in non-leap years fall on March 1
by default. Set `leap_day = "feb28"` for February 28 in all three output
formats. Elapsed-time units continue to use the original inputs, including
the full time of day for `POSIXct` values.

Run `scripts/validation/benchmark-calendar-age.R` from the repository root
with the optimized package installed and `bench` available. It checks
agreement against the original R implementation at `7e732d4` before timing.
This run used R 4.5.0 and RcppDate 0.0.7 on Linux with 100,000 pairwise dates:

| Calculation | Original median | Experiment median | Original allocation | Experiment allocation |
| --- | ---: | ---: | ---: | ---: |
| Fractional years | 913.2 ms | 8.0 ms | 199.2 MB | 4.8 MB |
| Completed years | 187.7 ms | 4.7 ms | 57.2 MB | 2.0 MB |
| Fractional months | 1081.4 ms | 6.8 ms | 235.5 MB | 4.8 MB |
| Completed months | 420.8 ms | 5.1 ms | 97.3 MB | 2.0 MB |
| Automatic unit selection | 576.6 ms | 19.2 ms | 176.5 MB | 25.3 MB |

`timeplyr` 1.1.2 matched completed years on the timed inputs. For 100,000
pairwise dates it took 20.6 ms. With one shared reference date it took 5.34 ms,
compared with 5.28 ms for the experiment.

The Linux source-package build and `R CMD check --no-manual` passed, including
examples, vignette rebuilds, and 3,647 test assertions.

---

# Cut-point interval construction — 2026-11-18

Implemented `age_interval(breaks = cuts)` as an additive final argument.
Consecutive cut points define adjacent right-open intervals with no appended
boundary. Non-NULL breaks require at least two strictly increasing, nonnegative,
nonmissing unclassed numeric values, with `Inf` allowed only last, and cannot be
combined with explicit start/end arguments. Existing positional calls and
`as_age_interval()` numeric conversion retain their behavior.

Updated roxygen help, README, eight vignettes, interval architecture and API
policy. Added regression tests for fractional and finite boundaries, open-ended
bands, classification equivalence, names, units, invalid input, conflicting
arguments and existing constructor forms.

Validation:

- `Rscript -e 'devtools::document()'`: generated help successfully.
- `Rscript -e 'devtools::test()'`: 3,424 passing assertions, no failures or
  warnings; one optional mudnester skip.
- `Rscript -e 'devtools::check(document = FALSE,
  check_dir = "/tmp/agecraft-breaks-final-check")'`: zero errors, warnings or
  notes, including installed tests, examples and vignette rebuilds.
- `git diff --check`: passed.
- Rendered constructor help to HTML and inspected its usage, arguments and
  boundary guidance. Inspected the new calls and output in all eight affected
  rendered vignette HTML files produced by the package build.

Validation logs are `/tmp/agecraft-breaks-tests.log` and
`/tmp/agecraft-breaks-check.log`; rendered help is
`/tmp/agecraft-breaks-help.html`.

---

# Development version 0.1.0.9021 — 2026-11-12

Both naming phases are committed on refactor/age-class-names: e25155c (intervals)
and 040ba11 (assignments). DESCRIPTION identifies the completed interface as
0.1.0.9021; NEWS consolidates the breaking API changes, preset aliases and
saved-object requirements under that version. The downstream tarr.pop migration
plan now specifies agecraft >= 0.1.0.9021, with installed-API verification.

Validation at this version:

- `TZ=UTC Rscript -e 'devtools::test()'`: 3,389 assertions passed, zero failures
  and warnings, one skip because the optional mudnester package is unavailable.
- `TZ=UTC Rscript -e 'devtools::check(document = FALSE,
  check_dir = "/tmp/agecraft-9021-check")'`: zero errors, zero warnings and one
  environment note about remote clock verification. Installed tests, examples
  and all seven vignette rebuilds passed.
- `git diff --check` passed. No production algorithms, public signatures or
  generated help sources changed during this version checkpoint.

The check transcript is saved in
`scripts/validation/age-class-naming/version-9021-check.log`. Temporary full logs
are `/tmp/agecraft-9021-tests.log` and `/tmp/agecraft-9021-check.log`.
No merge, push or publication was performed.

---

# Phase-two class naming refactor — 2026-11-12

Branch: `refactor/age-class-names`. Started from the clean phase-one commit
`e25155c`. Phase one is committed; older blocked-commit statements below are
historical. Version remains 0.1.0.9020 pending release/version selection.
Git staging was initially blocked during implementation; phase two was
subsequently committed as 040ba11. The validation record below describes that
phase-two checkpoint.

## Implemented

- The assignment class, constructor, predicate, validators and complete method
  family use `age_group` instead of `age_category`. `group_intervals()` replaces
  `category_intervals()`. No old assignment function/class aliases are retained.
- `categorize_age(output = "factor")` returns
  `c("age_group", "ordered", "factor")`. Values, labels, unused levels, names,
  units and matching rules are preserved. Interval output and scheme definitions
  remain `age_interval`; no interval engine or scientific provenance code changed.
- The group predicate distinguishes integer ordered-factor assignments from
  legacy ivs interval records carrying the reused `age_group` tag. Dispatched
  group methods reject those old records with reconstruction guidance. Checks
  cover slicing, replacement, coercion, formatting, comparison, concatenation,
  proxies, prototypes and casts. Valid coercion/format paths delegate to factor
  methods. No new methods are registered on bare ivs intervals.
- Source, test, contract and guide files use age-group names. Roxygen help and
  NAMESPACE were regenerated; README, pkgdown, design/API contracts and migration
  guidance reflect the final terminology. Historical plans, export manifests,
  fixtures and validation logs retain their original names as evidence.
- Captured phase-one assignments, primitive results, memberships, intervals and
  exports in a new fixture before production edits. Regression tests compare
  both old interval-era and phase-one results with phase-two behavior.

## Executed validation

| Check | Outcome |
| --- | --- |
| Phase-one baseline `devtools::test()` | 3,324 pass; 0 failures/warnings; 1 optional mudnester skip |
| Focused group/migration/naming tests | 185 pass; 0 failures/warnings/skips |
| Full phase-two `devtools::test()` | 3,389 pass; 0 failures/warnings; 1 optional mudnester skip |
| `devtools::document()` | Completed; generated registrations/help updated |
| `devtools::check(document = FALSE)` | 0 errors, 0 warnings, 1 remote-clock-verification note; examples, installed tests and seven rebuilt vignettes passed |
| Independent installed-package check | New names, dispatch, both baseline fixtures, legacy rejection, eight registry schemes and three dataset names passed |
| pkgdown topic-reference check | All configured topics resolve to generated help |
| `git diff --check` and new text whitespace checks | Passed |

The optional mudnester catalogue is not installed. Offline fixture imports,
mocked public interfaces and missing-dependency tests passed; real installed
catalogue parity remains the one skipped test. The complete pkgdown website
was not built. No automatic saved-object upgrader, merge, push or publication
was performed. Arbitrary base/inherited operations cannot all be intercepted;
users must reconstruct old saved objects before use.

Validation scripts, export manifest and check transcript are under
`scripts/validation/age-class-naming/`. Temporary logs are
`/tmp/agecraft-phase2-baseline-tests.log`, `/tmp/agecraft-phase2-focused.log`,
`/tmp/agecraft-phase2-tests.log`, `/tmp/agecraft-phase2-check.log`, and
`/tmp/agecraft-phase2-installed.log`. The phase-one fixture capture script targets
commit e25155c and must not be rerun against phase-two source.

---

# Phase-one class naming refactor — 2026-11-12

Branch: `refactor/age-class-names`. Git staging/commit is blocked by read-only
`.git/index.lock` access in this session; changes remain in the working tree.
Version remains 0.1.0.9020; this is a
branch checkpoint, not a release. Phase two has not begun.

## Implemented naming contract

- The ivs-based interval vector is `age_interval`, constructed by
  `age_interval()`, coerced with `as_age_interval()` and identified by
  `is_age_interval()`. Comparison uses `compare_age_intervals()`; formatting
  helpers and all S3/vctrs registrations use interval names.
- `age_category` remains the ordered-factor assignment class. Its constructor
  takes `intervals`; its definitions are stored in the `intervals` attribute and
  accessed with `category_intervals()`. Schemes take/store `intervals`, accessed
  with `scheme_intervals()`. `age_cat_iv()` takes `intervals` as its second
  argument. No old interval constructor/class alias is retained.
- Interval source/test files and the interval contract/vignette were renamed.
  Roxygen help and NAMESPACE were regenerated. Live documentation, pkgdown,
  design contracts and contributor guidance use phase-one names. The user's
  documentation-style guidance and AGENTS addition were preserved.
- A baseline RDS fixture retains old interval/category/scheme objects, primitive
  classification results and exports. Regression tests compare the new
  representation against those captured values. Historical validation records
  remain unchanged. Migration guidance is in `age_class_naming_migration.md`.

## Executed validation

| Check | Outcome |
| --- | --- |
| Baseline `devtools::test()` | 3,289 passing assertions; 0 failures, 0 test warnings, 1 optional mudnester skip |
| Baseline `devtools::check(document = FALSE)` | 0 errors, 0 warnings, 2 environment notes |
| Phase-one `devtools::document()` | Completed; generated registrations and help updated |
| Final full `devtools::test()` | 3,324 passing assertions; 0 failures, 0 warnings, 1 optional mudnester skip |
| Final `devtools::check(document = FALSE)` | 0 errors, 0 warnings, 1 environment note; examples, installed tests and all seven rebuilt vignettes passed |
| Independent installed-package check | Dispatch, captured-result parity, eight registry schemes, export manifest and three dataset names passed |
| pkgdown reference-topic validation | All configured topics have generated help files |
| `git diff --check` and new-text whitespace review | Passed |

The baseline emitted a timedatectl/system-bus warning outside the test runner.
Its check notes concerned remote clock verification and the inaccessible system
bus. Phase-one checks used `TZ=UTC`, leaving only the remote clock-verification
note. No application test failure was attributed to these environment issues.
An initial refactor test run found three outdated error-text expectations; they
were updated to the renamed interval terminology before final validation.

`mudnester` is unavailable and network name resolution prevented fetching it.
Offline fixture imports, public-interface mocks and missing-dependency behavior
passed; real installed-catalogue parity remains unverified and is the one skip.
The complete pkgdown website was not built; references and runnable vignettes
were checked. Old RDS objects require explicit reconstruction; no automatic
upgrader or phase-two assignment class was introduced.

Reproducible installed-check and baseline-capture scripts, export manifests,
session information, and check transcripts are under
`scripts/validation/age-class-naming/`. Temporary execution logs are
`/tmp/agecraft-naming-baseline-tests.log`,
`/tmp/agecraft-naming-baseline-check.log`,
`/tmp/agecraft-naming-phase1-tests.log`,
`/tmp/agecraft-naming-phase1-final-check.log`, and
`/tmp/agecraft-naming-installed.log`.

---

# Age-group display — 2026-11-12

- Standalone headers show `<age_group (year) [length]>`; unitless vectors show
  `unknown`. `format()` returns interval labels without repeated unit suffixes.
  Each vector still has one optional scalar unit; storage and matching are unchanged.
- Added print regression tests for common units, empty/missing/fractional intervals
  and invisible returns. Full tests: 3,288 passing assertions, one optional
  mudnester skip, and the existing age_group full-type expectation failure
  (`age_group<day>` versus `age_group [day]`). `git diff --check` passed.
- Updated the stale full-type expectation to `age_group [day]`; the subsequent
  focused age-group run passed all 164 assertions with no failures, warnings or
  skips. The full suite was not rerun after this expectation-only correction.

# Age-category display methods — 2026-11-12

- Standalone printing includes class, length and category-definition unit.
  Registered vctrs full and abbreviated descriptions use `age_category [week]`
  and `aCat-week`. Unitless definitions use `unspecified` in full descriptions,
  `unk` in abbreviations and `unknown` in print headers.
- Regenerated roxygen documentation and registrations. Full tests: 3,264 passing
  assertions, one optional mudnester skip and one unrelated age_group type-name
  expectation failure (`age_group<day>` versus current `age_group [day]`).

# Scheme provenance inspection and BibTeX — 2026-11-11

- `summary(age_scheme)` retains all existing metadata/coverage fields and now
  returns a `summary_age_scheme` list with a readable print method. Exact class
  comparisons and printed output intentionally change; field access is preserved.
- Registered `utils::toBibtex()` S3 dispatch exports one Misc entry for the current
  scheme, including source/reference/version, verification claim and derivative
  ancestry. Unknown bibliographic dates/authors are not invented. No new generic,
  dependency, scheme field or interval/classification behavior is introduced.
- Added 72 focused regression assertions; full `devtools::test()` passed 3,250
  assertions with no failures or warnings and one optional mudnester skip.
  Roxygen help, API policy, scheme guide, vignette and NEWS were updated.
  Full suite log: `/tmp/agecraft-scheme-inspection-tests.log`.
- `devtools::check(document = FALSE)` completed with 0 errors, 0 warnings
  and 2 notes, both from pre-existing untracked workspace files: top-level
  `examples.md` and `vignettes/age_math_examples.Rmd` without a recognized engine.
  Installed tests, examples and vignette rebuilds passed. Check log:
  `/tmp/agecraft-scheme-inspection-check.log`. `git diff --check` passed.

---

# Age-category implementation — 2026-11-11

Development version: **0.1.0.9019**.

- Added the ordered-factor subclass `age_category`, constructor, identifier and
  `category_groups()` accessor. Definitions remain aligned with levels through
  subset, explicit dropping of unused levels, safe relabeling and replacement.
- Added strict compatible combination, cosmetic normalization and registered
  vctrs proxy/restoration/common-type/cast methods. Definition units are separate
  from original-observation units. Reordering and implicit merging are rejected.
- `categorize_age()` now returns the subclass for factor output, preserving
  readable labels and existing matching behavior. Interval output is unchanged.
  See `age_category.md`, API policy and the new age-categories vignette for
  compatibility implications and base-R coercion/binding limitations.
- Generated roxygen help. All **3,178 assertions passed**, with no failures or
  warnings and one optional `mudnester` skip. This includes 73 focused category
  assertions. `devtools::check(document = FALSE)` (R CMD check, --as-cran,
  --no-manual) completed with **0 errors, 0 warnings, 0 notes**, including installed
  tests, examples and vignette rebuilds.
- Validated a clean index export in `/tmp/age-category-final-source`, excluding
  unrelated existing local edits and untracked artifacts. Final release prose
  records the validation afterward; executable sources are unchanged.
  Log: `/tmp/age-category-final-validation.log`.

---

## Standalone age unit delimiter — 2026-11-11

- Full age type labels now use `age [year]` (and corresponding units), producing
  standalone headers such as `<age [year][6]>`. Abbreviated tibble labels remain
  `<age-year>`; values, classes and unit metadata are unchanged.
- Updated roxygen help, NEWS and regression expectations across all seven units,
  including empty vectors. `devtools::document()` completed; focused age-class
  tests passed 162 assertions with no failures, warnings or skips. Manually
  verified standalone and tibble output; `git diff --check` passed. Full suite
  and package check were not rerun for this display-only change.

## Abbreviated age labels — 2026-11-11

- Tibble headers now use `<age-year>`, `<age-month>`, etc. via
  `vec_ptype_abbr.age()`. Full type labels, standalone printing, stored classes
  and unit metadata are unchanged. Updated roxygen help, NEWS and regression
  tests across all seven units.
- `devtools::document()` completed; focused age-class tests passed 162 assertions
  with no failures, warnings or skips. Confirmed rendered tibble output manually;
  `git diff --check` passed. Full suite and package check were not rerun for this
  display-only change.

## Age arithmetic — 2026-11-11

- Added numeric addition/subtraction offsets and age addition through vctrs
  double dispatch. Numeric offsets use the age unit; right-hand ages convert
  to left-hand units through existing conversion safeguards. Calendar conversion
  still requires explicit approximation consent before arithmetic. Fractional
  precision, names, unit metadata and nonnegative finite validation are retained.
- Age minus age and numeric minus age remain unsupported by explicit decision.
  Common-type, comparison, classification, date-ordering and interval/scheme
  semantics remain unchanged. No dependencies or public signatures changed.
- Added unit-preserving median dispatch. Existing rounding, absolute values,
  means and extrema retain their behavior; invalid infinite extrema error.
  Sums, products, logs, exponentials and division remain unsupported.
- Completed all steps in `age_arithmetic_implementation_plan.md` with separate
  commits for inspection/validation, arithmetic, summaries, a stats median
  registration correction, and final integration/documentation.
- `devtools::document()` completed. Full `devtools::test()` passed 3,091 assertions
  with zero failures/warnings and one skip for optional mudnester. Final
  `devtools::check(document = FALSE,
  check_dir = "/tmp/agecraft-arithmetic-final-check")` completed with 0 errors,
  0 warnings and 0 notes, including installed tests, examples and all vignette
  rebuilds. `git diff --check` passed. Temporary logs:
  `/tmp/agecraft-arithmetic-tests.log` and
  `/tmp/agecraft-arithmetic-final-check.log`.

## Age display — 2026-11-11

- `age` printing shows the unit once in the class or tibble column header.
  `format.age()` returns numeric strings without unit suffixes, including with
  `fractional = TRUE`. Whole-unit flooring, missing values, names, stored
  precision and unit metadata are preserved. This intentionally changes formatted
  strings; no public signatures or numerical behavior change.
- Updated regression tests, roxygen help, README, vignettes, NEWS and API policy.
  `devtools::document()` completed. Full `devtools::test()` passed 2,998 assertions
  with zero failures or warnings and one skip because optional mudnester is not
  installed. `git diff --check` passed. Full R CMD check was not run.
  Test log: `/tmp/agecraft-age-display-tests.log` (temporary local artifact).

# agecraft current state — 2026-11-11

Version: **0.1.0.9017** (development). Branch: `main`. Requires R >= 4.1.0.

## Development version update — 2026-11-11

- Fast-forwarded `age_scheme` into `main`, then incremented the development
  version to 0.1.0.9017. Expanded the latest NEWS entry for optional mudnester
  interoperability and kept prior changes under their existing version headings.
- This metadata/documentation update does not change production code. Per user
  instruction, no tests, assertions or package checks were rerun; validation was
  limited to reviewing the diff and `git diff --check`. The feature-validation
  results below describe the preceding implementation, not this version bump.

## Optional mudnester catalogue interoperability — 2026-11-11

- Imported schemes remain unverified. Package snapshot versions are separate
  from unknown guidance editions; no organization is inferred from an ID.
  Companion metadata preserves upstream fields, missing information and issue
  diagnostics without extending the validated scheme representation. Save it
  alongside imported definitions for reproducibility across package upgrades.
- Confirmed the reported COVID-19, UNICEF and approximate neonatal issues in
  the CRAN 0.7.8 catalogue; imports preserve them and warn. Numerical coverage
  does not establish clinical applicability or eligibility. Fixtures contain
  only five attributed rows with the upstream MIT copyright/license notice.
- Documentation includes generated help, vignette import/classification and
  provenance inspection, README, NEWS, architecture, scheme and API policy.
- Validation: `devtools::document()` completed; final focused tests passed
  338 assertions with mudnester 0.7.8 in a temporary library. Without mudnester,
  137 assertions passed and only installed-catalogue integration was skipped.
  The full `devtools::test()` passed 3,122 assertions without failures, warnings
  or skips. The affected vignette rendered successfully. After qualifying
  utils calls to resolve an initial namespace note, final
  `devtools::check(document = FALSE,
  check_dir = "/tmp/agecraft-mudnester-final-check")` completed with 0 errors,
  0 warnings and 0 notes, including installed tests and all vignette rebuilds.
  `git diff --check` passed. Logs: `/tmp/agecraft-mudnester-final-tests.log`,
  `/tmp/agecraft-mudnester-final-focused.log`,
  `/tmp/agecraft-mudnester-final-offline.log`, and
  `/tmp/agecraft-mudnester-final-check.log` (temporary local artifacts).

## Classification policy documentation — 2026-11-11

- Document duplicate intervals versus duplicate labels, partition rejection,
  multiple-membership classification, interval ordering and half-open coverage.
- Document classification factor units as original-observation metadata, distinct
  from category-definition and comparison units. Explain categorical codes,
  metadata durability limits and scheme-unit interval output with a day/hour
  example. Regenerated function help; production behavior and APIs unchanged.
- Added 124 focused assertions. Before this metadata-only version increment,
  targeted age-scheme, calendar-conversion and floating-point tests passed 1,830
  assertions with no failures, warnings or skips. The age-schemes vignette rendered
  successfully. Logs: `/tmp/agecraft-finding8-tests.log` and
  `/tmp/agecraft-finding8-vignette.log`. No full suite or R CMD check run.
- Incremented the development version to 0.1.0.9016 and added the NEWS summary.

## Minimal validation optimization — 2026-11-11

- Boolean overlap detection uses sorted temporary starts and cumulative maximum
  preceding ends with strict `<` comparisons. It no longer enumerates overlapping
  pairs. Stored groups/labels remain in their original order; `ivs` set difference
  still computes gaps and coverage. No tolerance, cache or persistent state added.
- A private validation worker returns the assessment for summary reuse. Summary
  validates and assesses once; public `validate_age_scheme()` retains its invisible
  input return and the existing validation order and errors.
- Added 180 targeted assertions covering adjacency, overlaps, nesting, duplicates,
  unsorted/fractional/infinite bounds, tiny gaps, partition policies, completeness,
  category order, classifications, invisible validation return and a single summary
  assessment. Includes 100 randomized cases with an independent pairwise oracle.
  Targeted scheme, calendar-conversion and floating-point-boundary tests passed
  1,706 assertions with no failures, warnings or skips. Log:
  `/tmp/agecraft-finding6-tests.log`. No full suite or R CMD check run for this task.
- Benchmarked full validation on R 4.6.1 / ivs 0.2.0 against isolated committed
  definitions in the same process, outside the regression suite. Elapsed values
  are medians of three batches of ten warmed calls; allocation is total Rprofmem
  allocation per call (not peak memory). Construction is excluded.

  | Scheme | Before ms | After ms | Before MiB | After MiB |
  | --- | ---: | ---: | ---: | ---: |
  | 10-category partition | 1.8 | 1.6 | 0.044 | 0.003 |
  | 10,000-category partition | 10.2 | 7.8 | 3.682 | 3.260 |
  | 1,000-category dense overlap | 28.0 | 2.3 | 29.414 | 0.339 |
  | 1,000-category nested | 128.7 | 2.2 | 61.311 | 0.327 |

  The investigation baseline was 2.0 / 10.9 / 28.9 / 124.7 ms respectively,
  with the same allocation totals to the displayed precision. Temporary
  reproducibility script and results: `/tmp/agecraft-finding6-benchmark.R`,
  `/tmp/agecraft-finding6-benchmark.csv`. No timing thresholds were added to CI.
  Sorting, structural validation and ivs gap calculation remain; this does not
  optimize the size of all-membership classification output.
- No public API, representation, provenance behavior, dependency or version change.

## Lightweight derivative provenance — 2026-11-11

- Added `$<-`, `[[<-` and `[<-` methods sharing one update transaction. Exact
  substantive comparisons include bounds, units, ordered category labels,
  category order, type, domain and completeness. No definition snapshot is stored.
- First substantive or identity/asserted-source changes capture protected
  `derived_from = list(id, version, source, organization, reference)`, give a local
  `_derived` ID, clear inherited version and set verified FALSE. Explicit ID or
  version replacements are honored; current and ancestor IDs must differ.
  Subsequent changes retain first ancestry. Title, purpose, notes and valid
  cosmetic formatting preserve status; identical definition assignments do not
  create derivatives or reset verification. A later explicit verification claim
  remains subject to existing source/reference/version requirements.
- Atomic batch replacement validates final state. Recursive `[[<-` is rejected;
  invalid edits leave the original/catalog unchanged. Optional NULL metadata
  retains its schema field. Legacy serialized objects without ancestry remain
  readable; their first tracked edit captures then-current metadata without
  inventing earlier history. Deliberate S3 reconstruction bypasses tracking.
- Added 439 provenance regression assertions and adapted existing structural
  corruption tests to bypass ordinary setters deliberately. Targeted scheme,
  calendar-conversion and floating-point-boundary tests passed 1,526 assertions
  with zero failures, warnings or skips. The age-schemes vignette rendered into
  `/tmp/agecraft-provenance-vignette`. Roxygen help/registrations were regenerated;
  `git diff --check` passed. Log: `/tmp/agecraft-provenance-targeted.log`.
- No full suite or R CMD check was run for this targeted task. No dependencies,
  histories, fingerprints, timestamps, development-version increment or changes
  to age/interval storage and numerical algorithms were introduced.

## Floating-point precision policy documentation — 2026-11-11

- Retain existing double-precision conversion and classification algorithms,
  exact half-open predicates and conversion-direction options; no numerical
  tolerance, new dependencies, public API change or version increment.
- Document possible rounding and direction-dependent membership near boundaries,
  consistent-unit guidance, and why `convert_units = "none"` cannot recover
  earlier precision loss. Add the 11-second example to the age-scheme vignette
  and cross-reference the shared precision section in age help.
- `devtools::document()` completed. Targeted
  `devtools::test(filter = "^floating-point-boundaries$")` passed 21 assertions
  with zero failures, warnings or skips. The updated vignette rendered with
  `rmarkdown::render()` into `/tmp/agecraft-floating-point-vignette`.
  Parsed executable R expressions are unchanged; `git diff --check` passed.
  Full tests and R CMD check were not rerun for this documentation/test-only
  change. Log: `/tmp/agecraft-floating-point-targeted.log`.

## Complete underlying interval validation — 2026-11-11

- Added private `validate_age_group()` for stored ivs/vctrs record layout,
  endpoint field types and lengths, actual display/unit attributes and optional
  category-name structure. It reuses `new_age_group()` with the actual metadata
  for value checks, without repair, recycling or default substitution.
- Scheme validation now applies this structural check before scheme-specific
  nonempty, supported-unit, missing-category, label and coverage policies. All
  existing classification/accessor/inspection entry points use this validation
  path. Actual category metadata is read by exact attribute name.
- Missing/malformed display symbols and corrupted underlying records now fail
  early. Valid custom/empty scalar display strings, fractional bounds, units,
  overlaps, legacy schemes and representations retain their behavior. General
  age_group vectors may still be empty, unitless or missing. Structural validation
  does not independently verify external provenance.
- Added 693 regression/invariant assertions exercising every scheme entry point,
  individual display symbols, unit/name/boundary/record corruption, mutation
  without repair, valid custom symbols and ordinary operations, and all eight
  legacy schemes. Updated roxygen-generated help, scheme vignette, internal
  age_group documentation, API policy, README and NEWS.
- `devtools::document()` completed. Final targeted structural tests passed 693
  assertions; the full `devtools::test()` suite passed 2,020 assertions with zero
  failures, warnings or skips. `devtools::check(document = FALSE,
  check_dir = "/tmp/agecraft-structure-final-check")` completed with 0 errors,
  0 warnings and 0 notes, including examples, installed tests and rebuilding all
  five vignettes. `git diff --check` passed. Temporary local logs:
  `/tmp/agecraft-structure-final-tests.log` and
  `/tmp/agecraft-structure-final-check.log`.

## Dimensional validation — 2026-11-11

- A shared private validator checks the complete unit expression against the
  supported simple time units and existing aliases. `new_age()` and
  `as_age.units()` use this contract; classification checks dimensions before
  numerical extraction and same-unit shortcuts. Integer classification retains
  explicit unit attributes until validation.
- `as_age()`, `categorize_age()`, `age_cat_iv()`, and `classify_age_scheme()` reject
  compound, squared, inverse, dimensionless, non-time and unsupported expressions,
  including missing and empty inputs. Errors identify the stored expression.
  Valid units, aliases, fractional precision, missingness and the calendar
  approximation safeguards retain their behavior. No representation or public
  signature changes were introduced.
- Added 538 regression assertions in `test-dimensional-validation.R`, covering
  the audit reproduction, apparent matching numerators, conversion modes,
  invalid and valid expressions, aliases, constructor metadata, empty/missing
  inputs and early validation. Updated roxygen help, README, NEWS, the scheme
  vignette and API policy.
- `devtools::document()` completed. The focused dimensional/calendar regression
  run passed 711 assertions before the final integer-attribute coverage was
  added; the final full `devtools::test()` passed 1,327 assertions with zero
  failures, warnings, or skips, including all new regression assertions.
- `devtools::check(document = FALSE,
  check_dir = "/tmp/agecraft-dimensional-check")` completed with 0 errors,
  0 warnings and 0 notes, including examples, installed tests and rebuilding
  all five vignettes. `git diff --check` passed. Logs are temporary local files:
  `/tmp/agecraft-dimensional-regression.log`, `/tmp/agecraft-dimensional-tests.log`
  and `/tmp/agecraft-dimensional-check.log`.

## Calendar conversion safeguard — 2026-11-11

- Month/year conversion in either direction now requires `allow_approx = TRUE`
  in `as_age()`, `categorize_age()`, `age_cat_iv()`, and
  `classify_age_scheme()`, including conversion of ages or group boundaries.
  The error explains why calendar coordinates need original dates for exact
  conversion. Explicit opt-in preserves numerical unit conversion behavior.
- This is an intentional public-default compatibility change. Matching units
  and supported elapsed-time conversions retain existing behavior; the `age`
  representation remains unchanged.
- Regression tests cover February 1–March 1, 2021, both calendar conversion
  directions, age/units/interval inputs, both classification directions, and
  opt-in results. Roxygen help, the age-schemes vignette, NEWS, and policy
  summaries describe the safeguard and direct target-unit age calculation.
- `devtools::document()` completed. `devtools::test()` passed 789 assertions
  with zero failures, warnings, or skips.
- `devtools::check(document = FALSE,
  check_dir = "/tmp/agecraft-calendar-check")` completed with 0 errors,
  0 warnings, and 0 notes, including examples, installed tests, and rebuilding
  all five vignettes. Logs: `/tmp/agecraft-calendar-tests.log` and
  `/tmp/agecraft-calendar-check.log` (temporary local validation artifacts).

## Newly implemented age schemes

- `age_scheme()` constructs a metadata object containing the existing interval
  vector. Validation requires nonempty named groups with explicit time units,
  checks nonoverlapping partitions independently of domain coverage, and checks
  declared complete/incomplete coverage. Source verification is recorded as a
  caller's claim and requires source, reference and version.
- `is_age_scheme()`, `validate_age_scheme()`, and `scheme_groups()` provide
  identification, validation, and group access. Print, summary and data-frame
  methods expose intervals, units, metadata, gaps, overlaps, and coverage.
- `categorize_age(..., by = scheme)` uses the existing classification path.
  Factor/interval defaults, overlap resolution and unit conversion are preserved.
- `classify_age_scheme()` returns every matching category in a long data frame,
  retaining original observation/category indices and explicit missing/unmatched
  statuses. Interval inputs require full containment.
- Roxygen-generated help, a new age-schemes vignette, README examples, and focused
  regression tests cover the new API. No new dependency was introduced.

## Feature validation — 2026-11-10

- Baseline `devtools::test()`: 416 passing assertions, zero failures/warnings/skips.
- Final feature `devtools::test()`: 609 passing assertions, zero failures/warnings/skips.
- `devtools::document()` completed and `devtools::check(document = FALSE)`
  finished with **0 errors, 0 warnings, 0 notes**. Examples, installed tests and
  all five vignettes passed, including vignette rebuilding.
- Version `0.1.0.9015` was checked again after the version increment:
  **0 errors, 0 warnings, 0 notes**, including installed tests, examples and
  rebuilding all five vignettes. Log: `/tmp/agecraft-scheme-version-check.log`.
- Local logs: `/tmp/agecraft-scheme-baseline.log`,
  `/tmp/agecraft-scheme-full-tests.log`, and `/tmp/agecraft-scheme-check.log`.
  These are temporary validation logs, not portable release artifacts.

## Remaining work

Independently verify authoritative published scheme editions before adding them.
Scheme transformation APIs and downstream `tarr.pop` integration remain deferred.
Scheme definitions must not force lazy arrays into memory or authorize splitting
aggregate counts. Release stabilization, final release version, external name
availability and release checks remain separate from this development increment.

The earlier implementation and validation baseline is retained below as history.

---

# agecraft current state — 2026-11-09

Version: **0.1.0.9014** (development). Requires R >= 4.1.0.
The package remains experimental; the core workflow is implemented and the next
stage is public API stabilization and release preparation.

## Implemented

- `calculate_age()` returns a fractional `age` vector by default. Years and
  months use calendar anniversaries; finer units measure elapsed time.
  Leap birthdays advance on March 1 in non-leap years, and month anniversaries
  roll back to the last day of shorter months. Calendar calculations use civil
  dates in the start time zone and ignore time of day.
- `age()`, `as_age()`, and `is_age()` construct, convert, and identify numeric
  age vectors with one explicit unit. Display shows completed whole units while
  retaining fractional precision. `as.numeric()` extracts fractions;
  `as.integer()` extracts completed units. Explicit unit conversion guards
  approximate conversions between months/years and finer units.
- `calculate_age(output = "units")` preserves the previous completed-age units
  output; `output = "numeric"` returns plain completed ages. `calc_age()` and
  `age_auto_unit()` retain their completed-age outputs.
- `age_group()` supports nonnegative fractional bounds without rounding, gaps,
  overlaps, explicit or unspecified units, and missing intervals. Intervals are
  lower inclusive and upper exclusive. `[1,5)` is labelled `1-4`; fractional
  bounds use explicit interval notation such as `[0, 0.077)`.
- Optional group names supply ordered-factor labels, with interval-label fallback
  for blank or missing names. Distinct intervals must have unique resulting
  labels. Names and units survive slicing, sorting, concatenation and binding;
  coverage set operations discard names because they can change intervals.
- `categorize_age()` supports factor or per-observation interval output,
  fractional matching, containment of interval inputs, overlap resolution and
  unit conversion controls. Unspecified group units inherit the ages' unit;
  unitless ages with specified group units are rejected.
- `age_auto_unit()` supports opt-in weeks with configurable eligible units,
  retaining the legacy day/month/year default and named numeric output.
- `compare_age_groups()` supports labelled crosswalks, definite/possible
  membership, ordering, exclusive age-gap bounds, set operations and widths.
  Comparisons require matching units and do not allocate aggregate counts.
- `age_cat()` warns once per session. `calc_age()` and `age.cat()` emit
  once-per-session messages. Deprecated wrappers remain
  through the next non-development release; removal requires a later announced
  breaking release. S3 compatibility infrastructure remains registered.
- README, migration guidance and four runnable vignettes cover getting started,
  the two vector classes, public-health reporting, and range comparisons in
  genealogy, sociology and economics.

## Validation

Local validation on 2026-11-09 at version 0.1.0.9014:

- `devtools::test()`: **416 passing assertions**, no failures, warnings or skips.
- `devtools::check()`: **0 errors, 0 warnings, 0 notes**, including examples,
  installed-package tests and rebuilding all four vignettes.
- Review-session logs: `/tmp/agecraft-review-tests.log` and
  `/tmp/agecraft-review-check.log` (temporary local files, not release artifacts).

The latest GitHub Actions run verified on 2026-11-09 was completed successfully
on 2026-11-03 for commit `a196c09`: Linux release/devel/oldrel-1, macOS release,
and Windows release. See
[the run](https://github.com/RussJones007/agecraft/actions/runs/41645900473).
These results describe the code before the subsequent documentation refresh;
new release checks should be recorded against the final release commit.
After the documentation refresh, `devtools::build(vignettes = TRUE, path =
"/tmp")` also succeeded, executing and rebuilding all four vignettes. Its log
is `/tmp/agecraft-doc-refresh-build.log`; `git diff --check` passed.

## Repository and remaining work

Repository: https://github.com/RussJones007/agecraft . At the review baseline,
local and remote `main` matched commit `a196c09` and the working tree was clean.
The latest code commits are dated 2026-10-20; no release tags were present locally.

Before a non-development release, stabilize the public API, document the changed
`calculate_age()` default return type, choose a release version, rerun the full
checks and CI, and complete `scripts/release.md`. CRAN incoming checks and current
package-name availability still need verification before submission.

Calendar shifting, automatic hours, and a general rage-script converter remain
deferred. Fractional age-group bounds are implemented. Preset provenance still
has unknown external source editions; these are inherited reporting conventions,
not verified current clinical guidance.


---

# Development version 0.1.0.9013 — 2026-12-23

## Class-centered reference documentation

Display, coercion and summary help is consolidated in `age-methods` and
`age_interval-methods`. The group class reference documents specialized
subsetting and unused-category arguments. Scheme inspection, formatting and
citation share `age_scheme_methods`; validation, replacement and ancestry
remain in the scheme contract. Shared generic accessors retain their own help.
Routine and internal interoperability methods use `@noRd` with registration
unchanged. The conceptual overview remains `agecraft-classes`.

The reference index follows workflows, and the classes, groups and schemes
guides link to the consolidated contracts. Existing help aliases remain
available. There are 27 generated topics instead of 35. The baseline inventory
and validation details are in [the refactor audit](class-documentation-refactor.md).

Validation: all 31 exports and 113 S3 registrations are unchanged; NAMESPACE is
byte-identical to the baseline. All R source expression trees, including
signatures, are identical before and after. All 83 baseline help aliases remain,
there are no duplicate aliases, and all exports have documentation.
The full development suite passed 7,398 assertions with zero failures or
warnings and one optional mudnester skip. R CMD check completed with zero errors,
warnings or notes, including installed tests, examples and vignette rebuilding.
The final help-layout check also completed with zero errors, warnings or notes;
it skipped repeating tests after comment-only section placement edits. PDF
manual generation was disabled; the absent optional suggestion was permitted
with `_R_CHECK_FORCE_SUGGESTS_=false`.

The complete pkgdown site built, and the final reference was regenerated after
editorial review. Generated HTML inspection confirmed workflow sections and
class navigation; local links and anchors across reference pages and affected
articles resolve. Browser file URLs were blocked, so no visual browser review
is claimed. Generated Quarto artifacts were cleaned from the source tree.
`git diff --check` passed. Logs and the site preview are under
`/tmp/agecraft-doc-refactor/`.
