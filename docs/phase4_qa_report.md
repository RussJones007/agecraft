# Phase 4 testing and quality assurance — 2026-12-10

The local Agecraft correctness review is complete. The full test suite passes
4,616 assertions with no failures or warnings and one optional mudnester skip.
No production code, public API, dependencies, or class representations changed.
This report does not establish CRAN readiness or full downstream compatibility.

## Scope and coverage review

The baseline was commit `a701f09`, version 0.1.0. Reviewed test coverage across
all 30 function exports, 104 registered S3 methods, validators, and the native
calendar routine. Coverage uses `covr::package_coverage(type = "tests")`, including
an instrumented native build; it measures executed lines, not branch coverage or
proof of correctness.

| Measurement | Before | After |
| --- | --- | --- |
| Overall coverage reported by covr | 95.94% | 97.30% |
| Native calendar routine, measured lines | 97.78% | 100% |
| Function exports with measured execution | 30/30 | 30/30 |
| Registered methods with measured execution | 94/104 | 100/104 |

The retained [coverage evidence](audits/phase4-2026-12-10/) includes before/after
line, file, public-function and method inventories, uncovered lines, session
information, and source hashes. The overall percentage is covr's summary;
individual CSV file summaries count instrumented source records.

The uncovered code was reviewed rather than treated as a percentage target.
New tests address public classification/comparison rejection paths, legacy ivs
dispatch, explicit interval metadata conversion restrictions, and native kernel
fallback. Remaining gaps include four one-line type-negotiation rejection
wrappers (ordered/category, character/category, and double/interval directions),
defensive malformed-object/replacement checks, internal same-unit shortcuts,
and presentation fallbacks. Related supported operations and incompatible-type
contracts have regression tests. Character parsing retains defensive checks
after its stricter grammar check; synthetic mocks were not added merely to
execute those lines.

Optional mudnester dataset-loading code remains unexecuted because the package
is absent. Offline fixture tests cover schema validation, coordinate/label
parity, provenance, warnings, and derivative edits. This is not an installed
catalogue compatibility certification. No coverage threshold was added to the
runtime package or used as a substitute for behavior review.

## Edge cases and independent correctness checks

| Behavior | Regression coverage reviewed or added |
| --- | --- |
| Empty, scalar, missing, invalid and incompatible inputs | Constructor, vector metadata, dimensional validation, options, date-classification and release-validation tests |
| Negative ages and reversed dates | Age validation, calendar-boundary, options and date-classification tests |
| Leap birthdays, month ends, century rules and fractions | Calendar-boundary tests plus the new independent Gregorian oracle |
| Time zones and daylight saving | Calendar-boundary and date-classification tests |
| Units and explicit approximation policies | Calendar-conversion, dimensional-validation, arithmetic and floating-point-boundary tests |
| Exact boundaries, infinite ends, adjacency, duplicates, nesting and overlaps | Interval-contract, overlap, scheme-duplicate and randomized fast-path tests |
| Incomplete schemes, explicit domains and unmatched diagnostics | Scheme-coverage, inferred-domain, warning and classification-diagnostic tests |
| Large datasets and direct date classification | New 100,000-row shared/paired reference checks; Phase 2 also retains tests and benchmarks through two million rows |
| Set algebra | New randomized union, intersection and difference membership identities |

`test-release-correctness.R` uses an independent base-R Gregorian reference:
explicit leap-year rules and month lengths construct anniversaries with `Date`.
It does not call the package calendar helpers, lubridate, or the native date
library. A fixed seed supplies 2,000 date pairs, supplemented by 60 leap/century
and month-end pairs. Fractional and completed native results are checked for
years/months and both leap-day policies, alongside the public calculation.
Fractional comparisons use tolerance `1e-12`; completed results are exact.

The same oracle supplies independent ages for 100,000 observations using shared
and corresponding reference dates, in years and months. Base `cut(right = FALSE)`
supplies expected category indices, checked against both direct date
classification and calculate-then-classify. These checks complement the existing
randomized fast-path-versus-ivs comparison, which includes gaps and exact bounds.

Native tests also check empty/missing vectors, unequal-length rejection, and
whole-vector fallback for fractional, infinite and out-of-range day counts.
The public fractional-Date fallback is compared with the existing R path.
Twenty-five randomized interval-pair collections independently verify set
membership at endpoints, nearby points, and an interior grid. All new tests
pass; no Agecraft mathematical correctness defect was found in this review.

## Interoperability and downstream limits

Reran the Phase 3 interoperability script: all 30 probes pass, comprising 26
supported properties and four documented boundaries. Tests cover base data
frames, tibbles, dplyr manipulation, validated vctrs/dplyr binding, grouped
summaries, serialization, and rejection of incompatible units/definitions.
Direct data.table binding and native interval-record columns retain the
limitations documented in Phase 3; the probes verify those boundaries rather
than declaring these workflows supported.

Rechecked the installed tarr.pop version 0.0.0.9231: its declared requirement
`agecraft (>= 0.1.0.9021)` exceeds release 0.1.0, and an explicit namespace version
check rejects it. Merely loading tarr.pop succeeds on this host and does not
resolve the dependency mismatch. Phase 3's unitless-source/explicit-target
integration concern also remains. No downstream source edits, cube setup,
or full integration run was performed. Coordinate downstream metadata and unit
policy before claiming release compatibility.

## Validation and release limits

The full suite passes **4,616 assertions**, zero failures/warnings, with one
optional installed-mudnester skip. The two new test files contribute 142 passing
assertions. The package check rebuilds vignettes and checks the installed package,
examples and tests. The final raw `R CMD check` status is **2 errors, 1 warning,
and 2 notes**; the retained [check log](audits/phase4-2026-12-10/R-CMD-check.log)
records both portability errors within the filename-check section. The
rcmdcheck summary counts that section as one error.

Known packaging findings remain separate release work: nonportable reference
filenames and long generated vignette-asset paths, purrr foreign-call diagnostics,
and a local compiler flag. The unrelated untracked `vignettes/References/`
directory was retained unchanged. No cross-platform or remote CI run was
performed for this phase; local results are not evidence of Windows/macOS parity.

## Reproduce

From the repository root, with development dependencies installed:

```r
devtools::test()
```

```sh
Rscript scripts/validation/audit-test-coverage.R /tmp/agecraft-coverage
Rscript scripts/validation/audit-interoperability.R /tmp/agecraft-interoperability.csv
```

```r
devtools::check(document = FALSE, check_dir = "/tmp/agecraft-check",
                error_on = "never")
```

The coverage script also accepts a previously saved coverage RDS as its second
argument. Source hashes identify the reviewed runtime and added tests. Temporary
execution logs are under `/tmp/agecraft-phase4/`; portable summaries and coverage
records are retained in [the evidence directory](audits/phase4-2026-12-10/).
Run coverage and package check sequentially. The first concurrent check included
a temporary `.gcno` source-file warning; generated instrumentation files were
removed and the final sequential check has no such warning.
Phase 5 documentation and vignette completion is next. Publication and CRAN
submission remain outside this authorization.
