# Package-prefixed S3 class refactor — 2026-12-12

## Architecture and scope

The public functions retain their names, arguments and defaults. Formal S3
identifiers and their method implementations carry the full package prefix.
No data structure, interval boundary, age calculation, unit conversion,
classification, provenance or partitioning policy changes are intended.
The existing ivs and vctrs dependencies remain; no dependency is introduced.

| Concept | Formal class hierarchy, in dispatch order |
| --- | --- |
| Age | `agecraft_age`, `vctrs_vctr`, `double` |
| Age interval | `agecraft_interval`, `ivs_iv`, `vctrs_rcrd`, `vctrs_vctr` |
| Age group | `agecraft_group`, `ordered`, `factor` |
| Age scheme | `agecraft_scheme` |

Schemes and groups contain interval definitions; neither inherits from the
interval class. External parents preserve the existing vector, record and factor
contracts. No common parent or old unprefixed secondary class is added.

The audit also found three Agecraft-owned summary classes. To satisfy the
permanent prefix policy, they become `agecraft_summary_age`,
`agecraft_summary_interval` and `agecraft_summary_scheme`. Their list fields,
values and concise printed output are retained. Existing condition classes
already have the package prefix and are unchanged.

## Preimplementation inventory

Baseline: main commit `a34f8f1`, version 0.1.0.9003, clean working tree.
The graph was consulted first; it lacked R function definitions, so source and
literal searches supplemented it. The required architecture, interval, group,
scheme, coding, API, current-state and documentation guidance was consulted.

The audit covered constructors, predicates, validators, direct class assignments,
hierarchies, coercions, accessors, all NAMESPACE registrations, direct method
calls, arithmetic's dynamically named second dispatch generic, roxygen, help,
README, vignettes, pkgdown, development policies, C/C++, data and serialized tests.

* `R/age-class.R`: numeric constructor, predicate, display, casts, vector math.
* `R/age-arithmetic.R`: arithmetic and both dispatch stages; median.
* `R/age-interval-{class,coerce,print}.R`: ivs construction/restoration,
  structural validation, names, casts, double dispatch and display.
* `R/age-group.R`: ordered-factor construction/validation, subsetting,
  replacement, levels, coercion, concatenation, proxies, binding and comparisons.
* `R/age-scheme-{class,methods,replace,format,bibtex}.R`: scheme construction,
  predicate, editing, inspection, summary class and citation dispatch.
* Accessor, unit, overlap and summary modules: generic registrations and calls.
* Native C/C++: no affected class tags or registrations found; unchanged.
* `data/*.rda`: three lists of numeric cut points; no affected S3 objects.
  Registry schemes are constructed by factories, so automatically use new tags.
* Two `fixtures/age-class-naming/*.rds` files: intentionally historical evidence,
  kept byte-for-byte. Tests reconstruct primitive inputs explicitly through
  current constructors before comparing outputs. Old-class dispatch promises
  are replaced with explicit boundary rejection and absence-of-registration checks.
* `fixtures/release-api-0.1.0.rds`: reviewed API contract, transformed only for
  approved class and method names, with exports, signatures and data unchanged.
* Archived audit evidence and historical capture/phase validation scripts retain
  their original names. They describe earlier source versions, not current APIs.

## Method inventory and API review

The package retains 109 registrations; 98 method implementations are renamed.
The complete old/new mapping is in
[renamed-methods.csv](api_review/s3-class-prefix/renamed-methods.csv), including
vctrs double-dispatch and arithmetic's class-derived secondary generic.
Unchanged registrations include coercions for ordinary input classes and the
existing bare-ivs compatibility methods. No supported method is added or removed.

The before/after audit verifies identical 30 public function exports, their
signatures, dataset names and values, method signatures, and registration count.
Only the approved class-derived identifiers differ. Public predicates keep their
names; they no longer identify unrelated objects with old class tags.

## Documentation

Roxygen sources, generated NAMESPACE/help, pkgdown references, README and
runnable vignettes distinguish formal class identifiers from constructor names
and conceptual terminology. API_POLICY.md and coding guidelines establish the
permanent naming convention; current architecture/class contracts record the
hierarchies. NEWS.md identifies the breaking change. Historical evidence remains
historical, with a supersession notice in the earlier migration guide.

The [vctrs S3 vector vignette](https://vctrs.r-lib.org/articles/s3-vector.html)
recommends package prefixes to prevent conflicting definitions. This rationale
does not change the package's object system or dependencies.

## Compatibility and saved objects

Code using `inherits(x, "age")`, exact class comparisons, direct method calls,
or user-written methods for old tags must change. Prefer `is_age()`,
`is_age_interval()`, `is_age_group()` and `is_age_scheme()` for identification.
Custom S3 methods must use the actual new class suffix. Summary classes also
change, so exact checks on saved summaries require adjustment.

Previously serialized objects are not upgraded by readRDS/load. Old tags have
no Agecraft method registrations and may dispatch to external/base parents;
reconstruct before operating on them. In the producing package version, export
primitive values and metadata. Rebuild ages with `age()`, intervals with
`age_interval()` plus original names and display symbols, and assignments with
`age_group(labels, intervals)`, retaining unused definitions and observation
names/units. Rebuild schemes with their metadata using `age_scheme()`; preserve
and independently verify any existing derivative ancestry rather than using
replacement setters that create a new derivative. Keep original files until
values, definitions and provenance have been checked. Do not simply replace
class attributes: nested interval tags also need reconstruction.

No permanent compatibility aliases, automatic upgrader or migration dependency
are added. Downstream code and saved objects outside this repository require
owner review. No separate architecture decision is otherwise outstanding.

## Validation

Baseline `devtools::test()`: 5,303 passing assertions, zero failures/warnings,
one skip (optional mudnester not installed).
Baseline `devtools::check()`: zero errors, zero warnings, two notes: existing
purrr foreign-call symbol diagnostics and the environment's nonportable compiler
flag `-mno-omit-leaf-frame-pointer`. Examples and all nine vignettes executed.

Post-change `devtools::test(reporter = "summary", stop_on_failure = TRUE)`:
5,327 passing assertions, zero failures/warnings, one skip for optional mudnester.
The changed historical-fixture/prefix regression tests and final malformed-scheme
test also passed targeted reruns. Counts reflect replacing old-tag dispatch
expectations with explicit reconstruction and collision-isolation coverage.

Post-change `devtools::check()`: **0 errors, 0 warnings, 2 notes**, matching the
baseline purrr/compiler notes. Installed tests, examples, Rd checks and all nine
vignette rebuilds passed. The optional installed-mudnester integration remains
unverified in this environment; fixture-based mudnester tests passed.

`devtools::document()` regenerated NAMESPACE/help with roxygen2 8.1.2 (the
recorded generator version is the only DESCRIPTION change). Five class/summary
help topics were rendered to HTML and text and their formatted content inspected;
32 pkgdown reference topics resolve. Final punctuation-only help corrections
were regenerated after the package check; no executable examples changed.

The source audit normalizes only the seven approved identifier changes and
compares parsed R expressions: all 30 source modules match the baseline after
normalization. This verifies no executable changes beyond the renames. Native
sources, packaged numeric datasets and historical RDS fixtures remain unchanged.
The API audit and `git diff --check` pass.

Local transcripts: `/tmp/agecraft-s3-baseline-tests.log`,
`/tmp/agecraft-s3-baseline-check.log`, `/tmp/agecraft-s3-tests.log`,
`/tmp/agecraft-s3-check.log`, `/tmp/agecraft-s3-regression.log` and
`/tmp/agecraft-s3-final-targeted.log`. These are temporary evidence, not installed
package artifacts. Validation used R 4.6.2 on x86_64 Linux.

## Branch and review

Branch: `codex/package-prefixed-s3-classes`. The completed change is committed
on this branch only; main is not merged. The final delivery identifies the commit.
