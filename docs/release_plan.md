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

# Agecraft — Roadmap to Initial CRAN Release

## Maintainer-authorized simplification — 2026-12-11

The prior freeze is lifted for reviewed simplifications. This iteration removes
the redundant lower-level classification API, retains categorize_age as the
ordinary interface, and makes numeric converters use explicit consecutive
boundaries. The reviewed fixture accounts for one removed export and ten method
registrations; no further removals are implied. The maintainer authorized
packaging, committing and pushing this iteration as 0.1.0.9003. Historical audit
reports and evidence describe earlier surfaces and are not rewritten as current
inventories. Current guidance and generated help follow the simplified API.


## Authorized API refinement — 2026-12-11

Following the baseline audit/correctness commit, the maintainer authorized common
interval access, read-only unit methods, measured-age and interval summaries, and
scheme formatting. The release freeze permits these explicit additions only.
Classification/coercion redesign, new unit setters, website infrastructure and
new deprecations remain deferred. The implementation report and verified fixture
diff live in docs/api_review/. The refinement is packaged as development version
0.1.0.9002; the maintainer authorized its commit and push on 2026-12-11. No package release, CRAN submission
or website publication is authorized.


## 1. Purpose

Prepare the `agecraft` R package for its initial public release on CRAN, accompanied by a comprehensive documentation website built using `pkgdown` and hosted on GitHub Pages.

The release should emphasize:

- Mathematical and computational correctness.
- A consistent, intuitive public API.
- Efficient vectorized operations.
- Comprehensive documentation.
- Reproducibility and cross-platform compatibility.
- Long-term maintainability.

Avoid unnecessary expansion of the package's scope before the initial release.

### Release target and initial assessment — 2026-12-09

The maintainer has selected **0.1.0** for the initial CRAN release.
`DESCRIPTION` now records this version. This version assignment does not imply
release readiness or authorize publication or CRAN submission.

Keep the roadmap and assessment in `docs/release_plan.md`; references below to
`RELEASE_PLAN.md` mean this file, not a separate root-level document.

**Current status — 2026-12-10:** Phase 1 is complete and accepted by the
maintainer. Sections 1.1–1.6 have been reviewed, implemented where needed, and
validated as recorded below. Phase 2 evaluation and the selected optimization
are complete, with findings recorded for review. Phase 3's Agecraft audit and
API freeze are complete. Phase 4's local testing and QA review is complete;
Phase 5 documentation and vignette completion is complete. Phase 6 is deferred
at the maintainer's request. Version 0.1.0 has been built and installed locally;
see [the installation record](local_installation.md). Later
phases have not yet been fully assessed against current source and builds.

| Section | Initial finding | Next action |
| --- | --- | --- |
| 1.1 Interval names and category labels | Decision resolved: retain optional interval names and automatically generated fallback labels. | Preserve existing behavior; verify documentation and tests during the release audit. |
| 1.2 Interval concatenation | Reviewed: existing concatenation preserves interval observations, order, custom labels, class, and compatible metadata; missing names normalize to blank names. | Retain implementation; preserve focused regression coverage and review the name-normalization caveat. |
| 1.3 Overlap detection | Implemented: exported generic and validated interval/scheme methods reuse the existing algorithm. | Included in full test and package-check validation. |
| 1.4 Derived characteristics | Audited: inferred/explicit domains, calculated completeness, overlap, and derived partition checks already exist. | Implemented agreed warnings; retain inferred and explicit domains. |
| 1.5 Birth-date classification | Implemented: `categorize_age_from_dates()` delegates to existing calculation and matching. | Evaluate optimizations in Phase 2 after reference parity checks. |
| 1.6 Classification diagnostics | Implemented: unmatched warnings default on, with domain breakdowns and existing strict/allow policies. | Retain output and multiple-membership contracts; validate during release checks. |

Source inspection covered `age_interval()`, its constructor, name accessors,
and `age_interval_labels()`. A local runtime check confirmed formatted labels
for cut points `c(0, 1, 5, Inf)` and custom-name preservation through slicing and
concatenation. These checks do not establish all vector-operation guarantees.

Maintainer decision: retain the existing optional-name contract in
`docs/API_POLICY.md`. Do not introduce automatically stored interval names.
Formatted labels remain available without assigning names, and classification
continues to use custom names with formatted-label fallback. No naming behavior
has been changed during this assessment.

Initial validation on 2026-12-09: the package loads with version 0.1.0, and the focused runtime
checks above pass. The full test suite, package check, and release checks have
not been run for that initial metadata and assessment update. Subsequent full
test, documentation, and package-check results are recorded under each section
and in the Phase 1 acceptance review below.

## 2. General instructions for Codex

Before beginning implementation:

1. Review the current repository, including source code, tests, vignettes, documentation standards, Git branches, and existing development notes.
2. Compare the current implementation against this roadmap.
3. Identify which tasks have already been completed, partially completed, or remain outstanding.
4. Identify architectural inconsistencies, unresolved design decisions, and potential release blockers.
5. Create or update a `RELEASE_PLAN.md` file containing the resulting task list and status.
6. Present the findings for review before beginning substantial implementation.

Work through the phases incrementally. Each phase should conclude with appropriate tests, documentation updates, a summary of changes, and a Git commit.

Do not undertake major architectural changes, merge experimental branches, publish a release, or submit to CRAN without explicit approval.

---

## Phase 1 — Complete outstanding functionality

### 1.1 Interval names and automatic category labels

**Decision: retain existing behavior for release 0.1.0.**

Keep `age_interval` names optional. Generate readable interval labels using the
existing formatting infrastructure when needed, without storing them as default
names. Preserve automatic category labels in `categorize_age()` output through
the factor levels of the `age_group` class.

Requirements:

- Newly constructed unnamed intervals return NULL from `names(x)`; do not
  populate stored default names.
- Use the existing formatter for labels based on interval boundaries and display
  symbols, including fractional and open-ended intervals.
- Allow users to assign or replace custom interval names with `names(x) <- labels`
  and remove them with `names(x) <- NULL`.
- Classification uses nonblank custom names when supplied, with formatted
  interval labels as the fallback for absent, blank, or missing names. Preserve
  existing checks against distinct intervals sharing a category label.
- Keep `age_group` category levels separate from names of individual observations.
- Preserve custom names during supported vector operations, and preserve the
  distinction between names, displayed labels, and mathematical boundaries.
- Review examples and vignettes for consistency with this behavior; custom
  semantic names remain appropriate and need not be removed.

### 1.2 Age interval concatenation

**Assessment: existing behavior meets the core requirements; no implementation
change is needed.** Both base `c()` and `vctrs::vec_c()` concatenate interval
observations without performing a union.

Concatenation should:

- Preserve interval boundaries.
- Preserve names and ordering.
- Permit duplicate intervals.
- Permit overlapping intervals without warnings.
- Handle incompatible units according to established package conversion policies.
- Preserve the appropriate class and attributes.

Concatenation must not implicitly perform mathematical union or merge intervals.

Metadata policies: normalized units must match, including whether units are
specified. Incompatible units are rejected and require explicit conversion.
Matching display symbols are preserved; conflicting symbols use canonical
defaults. Nonblank custom names are preserved. The existing concatenation name
repair converts NA names to empty strings; both retain formatted-label fallback,
but exact name metadata is therefore not preserved for NA entries. Retain this
behavior for now and flag it for the public API review rather than introducing
an unreviewed change to name repair.

Validation on 2026-12-09: the focused interval-contract, named-group, and
vector-metadata tests passed 139 assertions with no failures, warnings, or skips.
Added regression coverage exercises both concatenation interfaces with unsorted,
overlapping, duplicate, fractional, open-ended, and missing intervals, empty
inputs, names, metadata, and incompatible units. Existing tests also cover
display-symbol negotiation. Production code is unchanged; the full test suite
and package check were not rerun for this focused audit.

### 1.3 Overlap detection

**Implemented:** an exported S3 generic:

```r
has_overlaps(x, ...)
```

Provide methods for:

- `age_interval`
- `age_scheme`

The `age_scheme` method should delegate to the underlying interval collection.

Review the existing overlap-detection implementation for correctness and efficiency before introducing new algorithms.

Consider future integration with `tarr.pop`, but do not introduce a dependency on that package.

The public methods validate input and reuse the existing sorted-start/running
maximum algorithm shared with scheme coverage checks. Adjacent right-open
intervals do not overlap; duplicate and nested intervals do. Missing intervals
are ignored, and empty or all-missing interval vectors return FALSE. Names,
ordering, classification policies, and scheme metadata remain unchanged.
This is an additive API; existing functions retain their behavior.

Validation: regenerated roxygen help and S3 registrations; checked and rendered
the help topic and ran its extracted examples. The full suite passed 3,885
assertions with no failures or warnings and one optional mudnester skip.
The final package check (without vignette rebuilding) passed installed tests and
examples but reported 2 errors, 1 warning and 2 notes: existing nonportable
reference filenames/generated vignette paths, purrr foreign-function-call
diagnostics, and a local compiler flag. Record these for the release-readiness
audit; this change does not resolve them or establish release readiness.

### 1.4 Derived age scheme characteristics

Treat the underlying intervals as the authoritative source for the following characteristics:

- Domain.
- Completeness.
- Overlap status.
- Partition status.

With `domain = NULL`, infer the smallest continuous interval enclosing the
component intervals. An explicit domain declares intended coverage and can be
wider than the enclosing span. Intervals outside that domain remain invalid.

Completeness indicates whether the entire effective domain is covered without gaps.

Partition status indicates that the scheme is both complete and non-overlapping.

Preserve the distinction between:

| Overlap status | Completeness | Partition |
|---|---|---|
| Non-overlapping | Complete | Yes |
| Non-overlapping | Incomplete | No |
| Overlapping | Complete | No |
| Overlapping | Incomplete | No |

Derived characteristics must not be independently editable by users.

Review existing metadata and accessors before changing their implementation. Avoid redundant or potentially stale metadata.

Overlapping classifications remain valid and warn by default. Construction also
warns about uncovered ranges in an explicit domain. Append `warn_overlap = TRUE`
and `warn_incomplete = TRUE`, with independent FALSE opt-outs retained for edits.
Inferred domains do not produce incomplete-coverage warnings. Meaningful edits
warn; descriptive edits, printing, summaries, and validation remain quiet.

#### Implementation assessment — 2026-12-10

The existing implementation already infers the enclosing span when `domain` is
NULL and calculates coverage using `ivs`. An explicit domain instead declares
intended coverage and may be wider than that span. Completeness is calculated
at construction and after validated edits; direct assignment is rejected.
Summaries recalculate coverage and overlap. A mathematical partition can be
checked with `info <- summary(scheme); info$complete && !info$overlaps`.
There is no separately stored overlap or partition flag to become stale.
The approved pre-CRAN `allow_overlap = FALSE` policy enforces non-overlap
only; it can accept gaps and is not itself a mathematical partition-status
accessor. This replaces the earlier character `type` policy.

Maintainer decision: preserve inferred and explicit intended domains, and add
overlap and explicit-domain coverage warnings with independent opt-outs.
Function help and the scheme vignette explain the assumptions and warnings.

Added regression coverage for all four completeness/overlap combinations and
rejection of independent assignments to derived flags. The focused coverage,
inferred-domain, methods, provenance, and overlap tests passed 844 assertions
with no failures, warnings, or skips. Existing tests also verify recalculation
after edits, explicit versus inferred domain intent, tiny gaps, infinite bounds,
and rejection of stale legacy completeness claims. No full package check or
full test-suite rerun was needed for this test/documentation-only audit.
Log: `/tmp/agecraft-derived-audit-tests.log` (temporary local artifact).

Warning implementation validation: full suite passed 3,972 assertions, no
failures or warnings, and one optional mudnester skip. Function help was
regenerated, checked, and rendered; the scheme vignette rendered with executable
examples and its warning output was inspected. Tests cover independent opt-outs,
both diagnostics together, input validation, edits, serialization, quiet
inspection, and retained partition/out-of-domain errors.

### 1.5 Classification directly from birth dates

Develop or finalize functionality that assigns age groups directly from birth dates and reference dates.

Support:

- A vector of birth dates and a common reference date.
- A vector of birth dates and corresponding reference dates.
- Supported age units and calendar conventions.
- Existing leap-day policies.
- Missing values.
- Open-ended intervals.
- Fractional ages where supported.

Investigate an optimized approach for a common reference date in which age interval boundaries are translated into birth-date boundaries.

Ensure direct classification produces results consistent with calculating ages first and subsequently classifying them.

#### Implementation — 2026-12-10

Added the approved interface:

```r
categorize_age_from_dates(
  birth_date, reference_date, by, unit = NULL,
  leap_day = c("mar1", "feb28"), multiple = c("error", "first", "last"),
  output = c("factor", "interval")
)
```

Birth/reference dates use existing Date/POSIXct and size rules: one shared
reference or corresponding reference dates, without cross-product expansion.
The reference date is required. `by` accepts a scheme or interval vector.
Definition units determine the age calculation; unitless definitions require
an explicit supported unit. Conflicting units and numeric cut points are rejected.

The implementation calculates fractional ages with `calculate_age()` and calls
`categorize_age()` without unit conversion. Existing leap-day, month-end,
time-zone, missingness, reversed-date, unmatched, multiple-match, and output
policies remain authoritative. Existing `categorize_age()` still classifies
already calculated ages and rejects raw dates. Function help and the scheme
vignette explain both workflows and show common and corresponding dates.

No birth-date boundary shifting or new compiled engine was introduced.
Optimization remains a Phase 2 investigation; fractional calendar cut points,
leap-day anniversaries, month-end rollback, time zones, and exact interval
boundaries must agree with this calculate-then-classify reference.

Validation: full suite passed 4,109 assertions with no failures or warnings and
one optional mudnester skip. New regression tests cover parity across seven
units, shared/paired references, leap-day policies, output modes, fractional
boundaries, time zones, missing/empty inputs, validation, and diagnostics.
Roxygen help and export were regenerated; help validation, rendered text review,
and extracted examples succeeded. The updated scheme vignette rendered with
executable common-date and paired-date examples, including a parity assertion.
Package check without vignette rebuilding passed installed tests and examples,
but existing portability problems and purrr/compiler notes remain: R CMD check
reported 2 errors, 1 warning, and 2 notes. See
`/tmp/agecraft-date-verified-check.log`; the scheme vignette was rendered separately.

### 1.6 Classification diagnostics

When applying an age scheme, distinguish between:

- Ages outside the scheme's domain.
- Ages within the domain but not covered by any interval.
- Ages matching multiple intervals.
- Missing input ages.

Provide summarized warnings when nonmissing observations cannot be classified.

Do not silently assign an arbitrary interval when multiple intervals match. Review the existing classification contract and obtain approval for any new multiple-membership behavior.

Investigate whether an optional strict classification mode is appropriate.

#### Implementation and compatibility — 2026-12-10

The maintainer selected warnings by default: `agecraft.classify.unmatched`
now defaults to `"warn"`. `"allow"` opts out and `"error"` is the existing
strict mode; no additional strict argument is needed. This is an intentional
change from the previous quiet default. Every classification interface,
including date-based classification, uses the shared diagnostic path.

One warning counts unmatched present observations and separates outside-domain
ages from unclassified ages within the domain. Explicit scheme domains are
preserved through date-based classification and translated into the chosen
comparison coordinates for unit conversion. Otherwise the interval span is
used. Missing inputs never contribute; empty/missing definitions with no
effective domain are reported separately. Numeric within-domain failures are
gaps. Interval observations may span adjacent categories without fitting any
single category, so their message describes containment failure rather than
claiming a gap exists.

Multiple-match errors now count affected observations. Default errors,
explicit first/last selection, and all-membership output remain unchanged.
The membership table retains matched/missing/unmatched statuses; repeated
matched rows identify multiple memberships. Return types, columns, category
assignments, and missing-value behavior are preserved. Unmatched conditions
carry structured counts for programmatic inspection.

Updated function help, README, NEWS, API policy, and the scheme vignette with
the default change, opt-out, strict mode, and an explicit-domain breakdown
example. Intentional unmatched fixtures explicitly select `"allow"`; new
regressions exercise the real default and detailed diagnostics. The full suite
passed 4,135 assertions with no failures or warnings and one optional mudnester
skip. Regenerated help passed Rd checks and rendered text review; the updated
vignette rendered with executable examples and its diagnostic output was
inspected. Logs: `/tmp/agecraft-diagnostics-final-tests.log`,
`/tmp/agecraft-diagnostics-docs.log`, `/tmp/agecraft-diagnostics-check.log`.
Package check passed installed tests and examples but retained the existing
2 portability errors, 1 warning, and 2 purrr/compiler notes. Vignette rebuilding
was disabled in that check; the scheme vignette was rendered separately.

### Phase 1 acceptance criteria

- [x] Outstanding functionality is implemented or explicitly deferred.
- [x] Existing tests pass.
- [x] New functionality has comprehensive tests and documentation.
- [x] Public API changes are reviewed and approved.

**Phase 1 closed with maintainer approval on 2026-12-10.**

Acceptance review:

- 1.1: retain optional interval names and generated fallback category labels,
  as explicitly selected by the maintainer.
- 1.2: retain existing concatenation, with additional regression coverage.
  NA names normalize to blank names; both retain fallback-label behavior.
- 1.3: exported overlap detection reuses the established algorithm.
- 1.4: retain inferred and explicit domains and calculated characteristics;
  add approved overlap and explicit-domain coverage warnings with opt-outs.
- 1.5: direct date classification delegates to the established fractional-age
  calculation and classification path. Boundary-shifting and additional C++
  optimization are explicitly deferred to Phase 2 pending benchmark evidence.
- 1.6: approved default unmatched warnings distinguish outside-domain and
  within-domain failures. Existing strict/allow and multiple-match policies
  remain available without another strict-mode API.

Latest implementation validation: 4,135 passing assertions, no test failures
or warnings, and one optional mudnester skip. Generated help, relevant examples,
and the scheme vignette were checked as recorded in section 1.6. Installed
tests and examples passed package check. This closure reviews those recorded
results; no new executable checks were run for the closure-only documentation.

Phase 1 completion does not establish release readiness. Phase 7 must resolve
the recorded package-check portability errors/warning for existing reference
filenames and generated vignette paths, and assess the purrr foreign-call and
local compiler-flag notes. General cross-platform checks, documentation audits,
and release approval remain in their later phases. Phase 3 should revisit the
documented NA-to-blank concatenation name normalization during its API audit.

---

## Phase 2 — Performance evaluation

### 2.1 Benchmark existing functionality

Establish reproducible performance benchmarks for:

- Calendar-based age calculations.
- Age interval construction.
- Age scheme construction.
- Classification of calculated ages.
- Direct classification from birth dates.
- Large-vector operations.

Use representative datasets containing approximately:

- 1,000 observations.
- 100,000 observations.
- 1,000,000 observations.
- Larger datasets where practical.

### 2.2 Evaluate C++ classification

Investigate extending the existing C++ computational infrastructure to age-group classification.

Compare:

1. Existing R classification.
2. C++ classification of previously calculated ages.
3. Direct C++ classification from birth dates and reference dates.

Evaluate execution time, memory allocation, correctness, and implementation complexity.

Optimize non-overlapping schemes where appropriate while preserving correct behavior for incomplete and overlapping schemes.

Retain an independent R reference implementation in the test infrastructure where practical.

Do not move small-scale metadata calculations, domain calculations, or overlap validation into C++ without evidence of a meaningful benefit.

### 2.3 Preserve architectural separation

Keep computational kernels independent of the public class system.

R should remain responsible for:

- Public interfaces.
- Object construction.
- Validation.
- Class restoration.
- User-facing warnings and errors.

C++ should primarily handle computationally intensive operations.

### Phase 2 acceptance criteria

- [x] Benchmarks are reproducible.
- [x] Performance improvements are documented.
- [x] Optimized implementations agree with reference calculations.
- [x] Additional production compiled code is introduced only when justified;
  the evaluation selected an R optimization without adding production C++.

### Phase 2 results — 2026-12-10

Evaluation and the selected implementation are complete; present these findings
at the phase review checkpoint before beginning Phase 3.
See [the full report](performance_phase2.md) and its retained before/after CSVs,
correctness results, environment information, and source hashes.

The new release benchmark covers 1,000, 100,000, 1,000,000 and 2,000,000
observations; shared/paired dates; year/month calendars; interval construction
and vector operations; disjoint, gapped, overlapping and many-category matching;
and scheme construction with up to 10,000 categories. Compare the current path
with independent R references, base R matching, C++ numeric matching, and C++
composition of the existing calendar kernel with matching. The date prototype
is not a fused birth-date boundary algorithm and retains an intermediate age
vector. Native experiments are excluded from package builds.

The selected production change is a guarded sorted search for numeric ages
against disjoint, nonmissing definitions. Original indices, exact half-open
bounds, gaps, diagnostics, validation, and class restoration are preserved.
Other relationships retain ivs matching. No public API, dependency, class
representation, or production C++ change was needed.

On the recorded host, complete category output for one million precomputed
yearly ages improved from 242.43 to 103.49 ms; the shared-reference date workflow
improved from 378.92 to 189.43 ms. R-tracked allocations fell from 175.85 to
118.33 MiB and 259.79 to 202.26 MiB respectively. These main comparison workloads
explicitly select unmatched policy `"allow"`; a separate benchmark reports the
cost of real default `"warn"` checking. Small inputs show no material timing gain.
These are exploratory host-specific medians, not guarantees or test thresholds.

Both before and after runs passed 489 correctness checks and contain 199
timing/allocation rows with five iterations each. The full optimized package
suite passed 4,444 assertions, no failures or warnings, with one optional
mudnester skip. Package check passed installed tests and examples; the existing
2 portability errors, 1 warning, and 2 purrr/compiler notes remain. Vignette
rebuilding was disabled; no roxygen or vignette sources changed in this task.

Keep the existing calendar kernel and R metadata responsibilities. Defer
additional native classification and date-boundary shifting unless future
workloads justify their maintenance and memory tradeoffs. No further optimization
is required by the evidence gathered for this release phase.

---

## Phase 3 — Class architecture and public API audit

### 3.1 Review all package classes

Audit:

- `age`
- `age_interval`
- `age_group`
- `age_scheme`

Review their:

- Internal representations.
- Constructors.
- Validators.
- Accessors.
- Attributes and metadata.
- Formatting methods.
- Vector behavior.
- Type conversion.
- Missing-value handling.
- Interoperability.

Determine which classes currently use `vctrs` infrastructure and whether their implementations follow appropriate vector-class conventions.

### 3.2 Evaluate S3 versus S7

Retain S3 as the production architecture unless a separate evaluation demonstrates compelling reasons to migrate.

If an S7 experiment is undertaken:

- Use a separate experimental Git branch.
- Investigate compatibility with `vctrs`.
- Compare equivalent validation and vector behavior.
- Benchmark construction, dispatch, slicing, concatenation, and classification.
- Evaluate maintainability and downstream compatibility.

An eventual S7 migration should have a package-wide target architecture, even if implementation proceeds class by class.

Do not make S7 migration a requirement for the initial CRAN release without explicit approval.

### 3.3 Audit the public API

Review all exported functions for:

- Consistent naming.
- Consistent argument conventions.
- Appropriate defaults.
- Predictable return types.
- Consistent error and warning behavior.
- Unnecessary or redundant exports.
- Compatibility with ordinary R workflows.

Review interoperability with:

- Base R.
- `vctrs`.
- `dplyr`.
- `tibble`.
- `data.table`.
- Relevant downstream packages, including `tarr.pop`.

### Phase 3 acceptance criteria

- [x] The public API is internally consistent within its documented compatibility contracts.
- [x] Architectural decisions are documented.
- [x] No outstanding unapproved breaking changes to Agecraft remain; compatibility differences are retained and documented.
- [x] The public API is frozen for release preparation.

### Phase 3 results — 2026-12-10

The audit covers the four classes, all 30 function exports, 104 S3 registrations,
and three names for the same eight-entry preset list. The reviewed fixture
`tests/testthat/fixtures/release-api-0.1.0.rds` protects exports, function/method
arguments and default expressions, class hierarchies, registrations, and preset
names/values. Later surface changes require deliberate compatibility review and
an explicit fixture update. Existing behavioral tests remain necessary.

Retain S3/vctrs age and ivs interval vectors, ordered-factor assignments with
vctrs methods, and the composed S3 scheme. No S7 experiment was justified or
undertaken. No runtime expression, public signature, export, representation,
or default changed. Legacy wrappers/helpers, numeric-cut converter semantics,
plain-numeric compatibility behavior, and NA-name normalization remain as
documented. Corrected the interval-coercion help title and clarified boundaries.

Core table probes preserve metadata in base frames, tibble conversion, and
tested vctrs/dplyr operations; validated binding rejects incompatible metadata.
Direct data.table binding can lose category definitions or silently retain the
first age-unit attribute; raw interval records are not native data.table columns
in the tested workflow. Help, README, class contracts, and the scheme vignette
now document these limitations and the validated/flattened representation routes.

Two downstream follow-ups remain for integration/release checks: tarr.pop
declares a development minimum `agecraft >= 0.1.0.9021`, above the selected
0.1.0 release, and the inspected grouping source can mix unitless label-derived
intervals with unit-bearing targets. The unit-matching pattern reproduces an
existing error; a namespace-load probe is not a full integration certification.
Coordinate the downstream version and unit-resolution policy before claiming
release compatibility. No downstream source edits or cube operations were performed.

Full suite: 4,474 passing assertions, no failures or warnings, one optional
mudnester skip. The snapshot also passes installed-package tests. Generated help
passed Rd checks, rendered-text review and extracted examples; the scheme
vignette rendered with executable binding examples. Package check retains the
existing portability findings and purrr/compiler notes; those are not resolved
by API freeze. See [the full audit](phase3_api_audit.md) and retained inventories.

---

## Phase 4 — Comprehensive testing and quality assurance

### 4.1 Audit existing tests

Review test coverage across all exported functions, class methods, validators, and compiled routines.

Identify insufficiently tested behavior rather than relying exclusively on an overall coverage percentage.

### 4.2 Expand edge-case testing

Include tests for:

- Empty vectors and objects.
- Single-element vectors.
- Missing values.
- Invalid and incompatible inputs.
- Negative ages and invalid date relationships.
- Leap years and February 29 birthdays.
- End-of-month calendar calculations.
- Fractional ages.
- Unit conversions.
- Approximate conversion policies.
- Exact interval boundaries.
- Infinite upper boundaries.
- Adjacent intervals.
- Duplicate intervals and names.
- Nested and overlapping intervals.
- Incomplete schemes.
- Ages outside scheme domains.
- Large datasets.

### 4.3 Computational correctness

Compare C++ results with independent reference implementations.

Where appropriate, use randomized or property-based tests to evaluate mathematical invariants and consistency between different computational approaches.

Verify that optimized classification agrees with the calculate-then-classify approach.

### 4.4 Test package interoperability

Verify behavior in data frames, tibbles, and relevant data manipulation workflows.

Test downstream compatibility with `tarr.pop` separately where possible.

### Phase 4 acceptance criteria

- [x] All tests pass.
- [x] Critical mathematical and calendar behaviors have explicit regression tests.
- [x] No unresolved Agecraft correctness issues were identified in the local review.
- [x] Coverage reports are reviewed and meaningful gaps addressed.

#### Local QA results — 2026-12-10

The full [Phase 4 QA report](phase4_qa_report.md) records the behavioral review,
remaining coverage gaps, independent references, and validation limits.
[Evidence](audits/phase4-2026-12-10/) retains before/after coverage inventories,
source hashes, interoperability probes, and check results.

The full suite passes 4,616 assertions with zero failures/warnings and one
optional installed-mudnester skip. Added 142 assertions covering an independent
Gregorian calendar oracle, century/leap/month-end rules, compiled fallback,
100,000-row shared/paired date classification, public rejection paths, legacy
ivs dispatch, metadata conversion restrictions, and randomized set identities.
No production code, API, dependencies, or representation changes were needed.

Covr reports 95.94% before and 97.30% after. All measured native calendar lines
execute, as do all 30 function exports and 100 of 104 registered methods. The
remaining four methods are type-rejection wrappers; uncovered defensive,
presentation and optional catalogue paths are identified in the report.
Coverage is measured line execution, not a proof of mathematical correctness.
All 30 interoperability probes pass, including checks for documented boundaries.

Local QA completion does not close release-readiness work. Existing source
packaging/portability findings and purrr/compiler diagnostics remain; no remote
or cross-platform CI run was performed. The final sequential package check
passes installed tests/examples and vignette rebuilding, with the existing raw
status of 2 errors, 1 warning and 2 notes. Installed tarr.pop still declares
agecraft >= 0.1.0.9021, above release 0.1.0, and its unit integration requires
coordination. No full downstream integration or cube operations were run.
Phase 5 documentation/vignette completion is next.

---

## Phase 5 — Documentation and vignette completion

### 5.1 Function documentation

Audit all exported functions for:

- Clear descriptions.
- Complete argument documentation.
- Return-value descriptions.
- Appropriate examples.
- Relevant cross-references.
- Documented warnings, errors, and limitations.

Follow the package's established documentation standards.

### 5.2 Class documentation

Ensure class documentation explains:

- Purpose.
- Internal concepts.
- Construction.
- Mathematical semantics.
- Supported operations.
- Relationships to other Agecraft classes.

Use consistent terminology throughout the package.

### 5.3 Vignettes

Complete and review the existing vignettes, including material covering:

- Getting started with Agecraft.
- Understanding age.
- Cultural and historical age-counting conventions.
- Age calculation.
- Agecraft classes.
- Age intervals.
- Age schemes.
- Selecting appropriate age groupings.
- Applying age schemes to data.

Review scholarly references and verify that factual claims are supported by appropriate sources.

Avoid unnecessary duplication across vignettes.

Ensure examples reflect the finalized public API.

### 5.4 Package-level documentation

Finalize:

- `README.md`
- Package-level help.
- `DESCRIPTION`
- `NEWS.md`
- `CITATION`, if appropriate.
- License files.
- Package logo.
- Contribution and issue-reporting guidance.

### Phase 5 acceptance criteria

- [x] All documentation builds successfully.
- [x] All executable examples run successfully, with documented optional and file-writing exceptions.
- [x] All nine registered vignettes build in fresh R processes with caching disabled.
- [x] Documentation is consistent with the reviewed package behavior.

#### Documentation review — 2026-12-10

The [full report](phase5_documentation_report.md) and
[evidence](audits/phase5-2026-12-10/) record the 30-export help audit, rendered
guide review, targeted scholarly-source review, and validation. Added missing
help navigation and formatter/symbol-check contracts; gave `calc_age()` its own
accurate compatibility help and clarified partition type versus completeness.
The intro and comparison guides now describe unmatched warnings correctly, and
the intro's inconsistent names/bounds example is corrected.

Registered a canonical cultural/measurement background vignette from the latest
draft, restoring all 24 bibliography entries. Preserved the original drafts and
supplied references while excluding duplicate draft outputs and reference PDFs
from package builds. Nine guides have distinct roles, resolved internal links,
and executable examples; the two intentional v07 error displays remain.

Updated README, package help, DESCRIPTION prose/URLs, NEWS, contribution guidance,
and the MIT copyright-holder placeholder. Retained the existing logo and default
metadata-based package citation. No runtime expressions, API, namespace,
dependencies, version, or class representations changed. Final help examples
and 15 runnable README blocks pass. Phase 6 builds the pkgdown website; no
publication or CRAN submission is authorized by this documentation review.
Package check reports 0 errors, 0 warnings and 2 existing purrr/compiler notes;
installed tests pass 4,616 assertions (one optional mudnester skip), examples
pass, and all nine vignettes rebuild. The subsequent metadata-only preparation
date was reinstalled and the default citation checked with warnings as errors.

---

## Phase 6 — Build the pkgdown website

**Deferred at the maintainer's request on 2026-12-10.** The local build and
installation are complete; website work has not started.

### 6.1 Website infrastructure

Use `pkgdown` to generate the official Agecraft documentation website.

Configure GitHub Pages as the initial hosting platform.

Use GitHub Actions to automate website building and deployment.

Review the infrastructure generated by:

```r
usethis::use_pkgdown_github_pages()
```

Do not overwrite existing workflows or configuration without reviewing them.

### 6.2 Website organization

Configure `_pkgdown.yml` to provide a coherent website structure.

Include:

- Home page.
- Getting started.
- Articles and vignettes.
- Organized function reference.
- Changelog.
- GitHub repository and issue links.

Organize reference topics into logical categories:

- Age calculation.
- Age objects and unit conversion.
- Age intervals.
- Age schemes.
- Age-group classification.
- Validation and diagnostics.
- Supporting utilities.

### 6.3 Website presentation

Incorporate the Agecraft logo and establish a clean, professional visual identity.

Ensure:

- Navigation is intuitive.
- Documentation is readable on mobile devices.
- Code examples display correctly.
- Internal and external links work.
- Scholarly references render appropriately.
- Development and release documentation are clearly distinguished.

### 6.4 Package integration

Add the verified website URL and repository URL to `DESCRIPTION`.

Ensure the website provides installation instructions appropriate to the package's current release status.

Do not advertise CRAN availability before acceptance.

### Phase 6 acceptance criteria

- The website builds without errors.
- GitHub Pages deployment succeeds.
- All exported functions are discoverable.
- All intended vignettes are accessible.
- Website links and installation instructions are verified.

---

## Phase 7 — CRAN readiness audit

### 7.1 Package metadata and dependencies

Review:

- `DESCRIPTION`
- `NAMESPACE`
- `Imports`
- `Suggests`
- `LinkingTo`
- Minimum supported R version.
- License compatibility.
- Compiled-code requirements.
- Package source size.
- Installed package size.

Remove unnecessary dependencies and development artifacts.

### 7.2 Cross-platform testing

Configure or review GitHub Actions workflows for:

- Linux.
- Windows.
- macOS.
- Current R release.
- Previous R release.
- R development version.

Ensure compiled C++ code works with supported platform toolchains.

Review Windows binary build workflows already established for the package.

### 7.3 CRAN checks

Build the source package and run:

```sh
R CMD check --as-cran agecraft_<version>.tar.gz
```

Use additional services where appropriate, including win-builder and R-hub.

Review current CRAN repository policies and Writing R Extensions before submission.

Resolve all errors, warnings, and unexplained notes.

### 7.4 Clean installation testing

Install the built package in clean R environments.

Verify that users can:

1. Calculate ages from birth dates.
2. Construct age intervals.
3. Construct an age scheme.
4. Classify ages.
5. Classify directly from birth dates.
6. Access help and vignettes.

Confirm that no development-only files, local paths, credentials, or environment assumptions are required.

### Phase 7 acceptance criteria

- No unresolved check errors.
- No unresolved check warnings.
- All remaining notes are understood and documented.
- Cross-platform builds succeed.
- Clean installations work correctly.

---

## Phase 8 — Release candidate and external review

Create a release candidate after feature development, documentation, and testing are complete.

The version number should be selected after reviewing the current package version and obtaining maintainer approval.

During this phase:

- Freeze feature development.
- Conduct a final source-code review.
- Review installation and onboarding instructions.
- Test on the maintainer's Linux and Windows environments.
- Obtain independent user feedback where practical.
- Correct release-blocking issues.
- Finalize the pkgdown website.

Avoid introducing new functionality during release-candidate testing.

### Phase 8 acceptance criteria

- Release candidate approved by the maintainer.
- Documentation and website match the candidate.
- All release-blocking issues are resolved.

---

## Phase 9 — Initial CRAN release

Prepare:

- Final package version.
- Final `NEWS.md` entry.
- Source package archive.
- `cran-comments.md`.
- Git release tag.
- GitHub release materials.
- CRAN submission information.

Review current CRAN submission procedures.

Obtain explicit maintainer approval before submitting the package.

After CRAN acceptance:

- Publish the corresponding GitHub release.
- Update website installation instructions.
- Verify CRAN and website links.
- Confirm that package documentation is publicly accessible.
- Resume development using an appropriate development version number.

---

## Phase 10 — Post-release development

Maintain a separate backlog for enhancements that are not required for the initial release.

Potential items include:

- Package-wide S7 migration.
- Additional C++ optimizations.
- Expanded predefined age scheme catalog.
- Advanced interval set operations.
- Additional classification capabilities.
- Further integration with `tarr.pop`.
- Expanded interoperability with other R packages.

Do not allow these items to delay the initial release unless they address a demonstrated correctness or usability problem.

---

## Definition of release readiness

Agecraft is ready for its initial CRAN submission when:

- [ ] Essential functionality is complete.
- [ ] Public API is stable.
- [ ] Calendar and interval calculations are correct.
- [ ] Performance is acceptable and documented.
- [ ] Tests pass across supported platforms.
- [ ] Documentation and vignettes are complete.
- [ ] Package dependencies are appropriate.
- [ ] pkgdown website is operational.
- [ ] CRAN checks have no unresolved issues.
- [ ] Release candidate has been approved.
- [ ] Maintainer has authorized submission.

## Immediate next action

Begin Phase 4 with an assessment of meaningful test gaps and correctness risks,
using the frozen API and the Phase 3 interoperability boundaries. Coordinate
downstream testing with its version/unit follow-ups; preserve production S3/ivs
architecture and compatibility commitments.

Keep later-phase release blockers and unresolved decisions in this roadmap.
Present audit findings before undertaking substantial architectural changes.
