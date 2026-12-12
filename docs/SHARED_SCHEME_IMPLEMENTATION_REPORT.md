# Shared scheme implementation report

Sections 1–14 record the completed shared-scheme refactor before the approved
pre-CRAN policy simplification recorded in the follow-up at the end. The follow-up at the
end records the subsequently approved bare-ivs method removal and its validation.

## 1. Executive summary

Alternative B is implemented on `architecture/shared-scheme`. The meaningful
parent `agecraft_interval_scheme` owns citation, validated replacement and overlap
inspection. Shared assessment, typed coverage and atomic provenance transactions
support those methods. The only intentional object representation change is the
additional parent tag on newly constructed age schemes. No cohort implementation,
interval/group parent, public function, dependency or native algorithm was added.
The implementation is for review; it has not been merged into main.

## 2. Baseline and repository reconciliation

Production baseline: `389fe0a37263a05ccd81f33b17ae801825c011bf`.
Starting investigation HEAD: `fc791885688e27e59e5aac4997d71078f9cf3400`.
Fetched origin/main and local main matched the production baseline. The original
working tree was clean. The implementation branch starts at main and retains the
investigation's sole added document, `BIRTH_COHORT_ARCHITECTURE_REVIEW.md`.

Recent authoritative changes include `95c3066` (prefixed classes), `1c1ff79`
(API refinement), `a34f8f1` (classification consolidation), `21ab4e4` (fused
classification), `3e07bfe` (conversion optimization), and `43f49fd` (performance
regression evaluation). Current source, API policy and runtime were inspected
before production edits. The review already uses current scheme worker names;
older design/history sections contain these superseded names:

| Historical name | Current name/meaning |
| --- | --- |
| age_scheme S3 tag | agecraft_scheme |
| age_group interval constructor | age_interval; age_group now constructs assignments |
| scheme_groups | scheme_intervals; age_intervals is the common accessor |
| validate_age_group | validate_age_interval (private interval validation) |
| compare_age_groups | compare_age_intervals |
| age_cat_iv | categorize_age, following classification consolidation |

No historical aliases were introduced. Current public scheme APIs are age_scheme,
is_age_scheme, validate_age_scheme, scheme_intervals, classify_age_scheme,
get_age_scheme, list_age_schemes, import_mudnester_scheme and mudnester_catalogue.
Current shared accessors/generics include age_intervals, units, has_overlaps and
utils::toBibtex. categorize_age and categorize_age_from_dates remain ordinary
classification functions. group_intervals remains the assignment accessor.

NAMESPACE initially registered 109 methods and now registers 114: only five parent
methods were added. Export names and every existing function/method signature
remain identical to baseline. The release fixture was updated with assertions
that removing the five new rows exactly recovers its original registration table
and that existing method formals are identical. Separate class expectations were
updated solely for the approved parent tag.

## 3. Implemented hierarchy and storage

* Age intervals: `c("agecraft_interval", "ivs_iv", "vctrs_rcrd", "vctrs_vctr")`.
* New age schemes: `c("agecraft_scheme", "agecraft_interval_scheme")`.
* Assignments: `c("agecraft_group", "ordered", "factor")`.

Schemes remain scalar S3 lists containing intervals. The unchanged ordered fields
are intervals, id, name, type, domain, complete, purpose, organization, source,
reference, version, verified, notes, derived_from. Legacy ancestry omission is
accepted. Warning controls remain optional attributes, with missing flags meaning
TRUE. No coordinate identifier or other speculative field was added. `$`, `[[`
and `[` retain ordinary list field extraction; there is no scheme vectorization,
casting, common-type or interval arithmetic method.

## 4. Shared contract and specialized responsibilities

The parent represents a documented finite, nonempty collection of valid interval
definitions in one compatible coordinate domain, with unique category labels,
identity, source metadata, first-ancestor attribution, a validation policy and
assessed effective coverage. Incompleteness and overlaps can be valid. Coverage
means union of definitions; completeness means no gaps in the effective domain.
A mathematical partition is both complete and nonoverlapping. The existing
`type = "partition"` policy continues to enforce nonoverlap alone.

Concrete age behavior retains validation of the full agecraft_interval record,
time units, nonnegative numeric age constraints, infinite upper bounds, explicit
numeric domains, age definition keys, presentation, coercion and classification.
The concrete class establishes coordinate identity; effective domain is its
coverage range, not a coordinate type. ivs owns typed intervals and set operations;
vctrs owns vector behavior. Existing checkmate/cli diagnostics remain in use.

## 5. Private extension mechanisms

See [the detailed private contract](shared-scheme/private-extension-contract.md).
There are two private dispatch points: interval_scheme_assess and
interval_scheme_definition_key. Neither has a default coordinate implementation.
A parent tag alone cannot establish a valid domain. The concrete assessor supplies
interval/domain validators, exact label extraction and an overlap worker to
interval_scheme_assess_impl. Definition keys dispatch on the original concrete
object while comparing raw candidate fields. Their shared envelope includes the
leading concrete class, and never converts coordinates to numeric. Existing age
key normalization stays age-specific. Date fixtures verify retained endpoint and
domain types and rejection by age constructors; they are not cohort classes.

## 6. Function-by-function changes

| Function | Final responsibility |
| --- | --- |
| age_scheme | Same schema/defaults; adds parent after concrete class |
| age_scheme_assess | Concrete entry supplies age hooks to common assessment |
| age_scheme_validate_intervals | Extracted existing age record/unit checks |
| age_scheme_validate_domain | Extracted existing numeric range/containment checks |
| interval_scheme_assess / .agecraft_scheme | Private concrete dispatch |
| interval_scheme_assess_impl | Schema, ancestry, metadata, labels, policy, consistency |
| age_scheme_coverage | Existing age adapter to shared typed coverage |
| interval_scheme_coverage | Typed span/gaps/completeness, supplied overlap worker |
| age_scheme_definition | Unchanged age-specific key construction |
| interval_scheme_definition | Coordinate-class envelope and key dispatch |
| interval_scheme_definition_key / .agecraft_scheme | Concrete key extension |
| age_scheme_update | Private adapter to shared transaction |
| interval_scheme_update | Original validation, atomic candidate, provenance, final assessment |
| age_scheme_warn | Same timing/classes/preferences; reuses original coverage on edits |
| validate_age_scheme | Same invisible input return via concrete assessor |

No optimized matching, cumulative-maximum overlap algorithm, unit conversion,
calendar-age or C++ worker changed. Transactions validate at definition scale;
no per-observation infrastructure was introduced. Exact stored labels are supplied
by the concrete age hook because names() has fallback behavior; using that fallback
would weaken corrupt-metadata rejection, and regression tests caught that during
implementation before commit.

## 7. Method ownership

| Family | Ownership |
| --- | --- |
| toBibtex | Parent implementation; concrete explicit compatibility forwarding |
| has_overlaps | Parent reuses assessed overlap; concrete compatibility forwarding |
| $<-, [[<-, [<- | Parent transaction methods; concrete compatibility forwarding |
| summary | Concrete presentation uses shared assessment through age entry |
| format, print, as.data.frame | Concrete age presentation retained |
| age_intervals, scheme_intervals, units | Concrete age semantics retained |
| classification | Existing functions/optimized paths retained |

Concrete classes remain first and concrete overrides retain priority. Compatibility
wrappers call implementations explicitly, not NextMethod. Mocked extension-boundary
tests invoke actual inherited parent dispatch without age validation. Formatting
and classification extension hooks are deferred until justified by another
implemented coordinate domain. A common assignment superclass remains deferred.

## 8. Compatibility and provenance

Forward reading of baseline serialized objects is tested with committed fixtures,
including unchanged summary, inspection table, citation and classification outputs.
Inspection does not mutate objects or add the parent. Edits preserve the incoming
class vector, including legacy concrete-only objects; reconstruction with the
public constructor deliberately adds the parent. Legacy unknown completeness is
calculated for summaries and normalized on edits. Missing ancestry and warning
attributes remain supported; ancestry is never invented during inspection.
Nested interval definitions and warning preferences survive serialization.
Backward reading by older package versions is not guaranteed.

The shared transaction preserves original validation, exact definition/source
comparison, first ancestry, protected ancestry fields, derivative ID/version rules,
verification clearing, final assessment, warnings and atomic failure. Descriptive
edits remain non-substantive; failed edits leave original serialized bytes intact.
Single ordered-factor assignments remain distinct from long all-membership tables;
missing, unmatched and multiple observations retain their existing treatment.

## 9. Contract tests and validation

`tests/testthat/test-shared-scheme.R` provides a fixture-adapted behavioral contract
for construction, empty/missing definitions, labels, duplicates and nesting,
touching bounds, half-open membership, metadata, verification, four independent
overlap/completeness combinations, ancestry, atomic edits and serialization.
Additional tests cover inherited/legacy dispatch, scalar extraction, current and
baseline serialization, unchanged exports/signatures, typed coverage/fingerprints
and coordinate rejection. Existing age/unit/approximation/performance tests remain.
The single-assessment regression now hooks interval_scheme_coverage rather than
its former age adapter; the one-assessment assertion is unchanged.

Baseline suite: 5,803 passes, zero failures/warnings, one optional mudnester skip.
Milestone 2 full suite: 5,841 passes, zero failures/warnings, same skip.
Milestone 3 focused suite: 1,954 passes, zero failures/warnings/skips.
Milestone 4 full suite: 5,914 passes, zero failures/warnings, same skip.
Final contract, suite, documentation, vignette and package-check results are
recorded below after execution. Intermediate failures were resolved before their
milestone commits: worker-hook naming, strict stored-label extraction, intentional
class/registration fixtures, and test-only locale/mocked coverage details.

## 10. Performance

The reproducible runner `benchmarks/benchmark_shared_scheme.R` uses the established
bench helper and 15 warmed iterations. It measures construction, validation,
coverage, modification, summary, 100,000-observation classification and fused date
classification with 20 categories. CSVs retain quartiles, ranges and allocation.
The initial exploratory baseline overlapped the baseline test run; final paired
runs use an isolated main worktree and run sequentially without test/profile jobs.
Results and limitations are recorded below after execution.

## 11. Partition terminology recommendation — not implemented

Retain the policy for this refactor and continue the existing explicit explanation
that it only enforces nonoverlap. Before CRAN, consider replacing its name with
`disjoint` in a separately approved API change: that describes the actual promise
more accurately than partition. An alias/deprecation period would increase policy
surface, so a deliberate pre-release migration is preferable if approved. No new
partition predicate or stored status is needed now: summary completeness and
overlaps suffice to derive mathematical partition status. Renaming without a
separate decision would break established arguments and provenance fingerprints.

## 12. Bare-ivs recommendation — original refactor decision

The following records the original refactor boundary. Subsequent maintainer
approval and removal are documented in the follow-up section at the end.

Both summary.ivs_iv and as.character.ivs_iv remain registered, untouched in
R/utils.r. Git history traces their introduction to the initialization commit
`5d5654f`. The source comment identifies summary's original purpose as data-frame
summaries containing ivs columns; as.character renders right-open endpoints.
Both are internal/noRd help, while API_POLICY explicitly retains compatibility.
Current age intervals have their own summary/as.character methods. Shared coverage
uses endpoint extraction and ivs operations, not bare summary. No new code relies
on either bare registration. Global S3 dispatch can affect dependency objects and
is broader than agecraft's proper domain.

Runtime again reproduced Unique_n = "1970-01-02" for one Date interval: typed
extrema concatenated with integer count dispatch through Date concatenation and
formatting. Character conversion correctly prints Date endpoints. The installed
ivs namespace has no own registered summary/as.character methods for ivs_iv
(verify independently before a dependency-version upgrade); these registrations
can nevertheless conflict with future dependency methods and alter downstream
data-frame summaries. The graph caller query was unavailable after transport
closure; source inspection and runtime probes establish current use.

Recommend a separately approved pre-CRAN removal of both bare methods, allowing
ivs/vctrs behavior and specializing only agecraft classes. This changes bare-object
formatting, summary return shape and downstream data-frame display. If retaining
summary compatibility is required, correct the heterogeneous result using a typed
list or explicit character representation; either changes the return contract and
requires its own review. Do not repair the Date count through untyped coercion.
No such change is part of this branch.

## 13. Risks and future cohort work

Only one production coordinate class exists. Private hooks are deliberately small
and may evolve with concrete cohort requirements; this is not a promised public
extension API. Parent classes cannot be used alone as a constructor shortcut.
Date fixtures establish type preservation, not a calendar scheme implementation.
Cross-platform CI must assess this branch separately; local checks do not establish
Windows/macOS results. Benchmark noise and optional dependency availability are
reported with evidence. main is unchanged and merge approval remains outstanding.

Future cohort work should independently extend ivs with Date endpoints, implement
concrete assessment/domain/key hooks, run the same behavioral contract with typed
fixture adapters, and supply coordinate-specific formatting and input preparation.
Do not route Date endpoints through age's numeric overlap worker, units or
classification engine without a separately validated domain-specific design.
Preserve factor versus long-membership distinctions and shared provenance rules.

## 14. Commit history and final evidence

See the chronological milestone commits and final verification results below.

### Paired benchmark results

R 4.6.2, Linux x86_64, ivs 0.2.0, vctrs 0.7.4; 15 warmed iterations
per operation. Times below are medians; CSVs retain quartiles/ranges.

| Operation | Before ms | After ms | Before bytes | After bytes |
| --- | ---: | ---: | ---: | ---: |
| construct | 1.727 | 1.748 | 7488 | 7488 |
| validate | 1.648 | 1.598 | 7488 | 7488 |
| coverage | 1.033 | 1.084 | 5520 | 5520 |
| modify | 4.647 | 3.831 | 22992 | 17472 |
| summary | 1.612 | 1.670 | 8272 | 8272 |
| classify | 49.517 | 50.010 | 22737592 | 22737592 |
| fused | 109.175 | 108.991 | 4020776 | 4020776 |

Modification improves about 18% in median time and 24% in R allocation by
reusing the original coverage assessment. Other median differences are about
-3% to +5%, with overlapping sample ranges/quartiles; classification and fused
allocations are identical. No meaningful regression was identified in these
workloads. These are local small-scheme measurements, not proof of equal
performance on every machine or scheme shape. Existing optimized regression
tests additionally exercise dense/nested and native-fallback paths. No new timing
threshold was imposed on CI and no performance test was weakened.

### Completed local verification

Final development suite: **5,930 passes, zero failures, zero warnings, one skip**
(the absent optional mudnester package). Focused milestone 5 suite: 2,113 passes,
zero failures/warnings/skips, including 127 new shared-scheme assertions.
Roxygen generation completed. Rendered age_scheme help was inspected, including
parent-class aliases, replacement usage and the Scheme classes section.

The supported legacy compatibility here starts with current prefixed concrete
classes. Earlier class-name migrations retain their established reconstruction
requirements; this change does not revive obsolete class tags.

### Milestone commits

1. b5f94ef — baseline, plan and retained architectural review.
2. 3934f75 — shared assessment and coordinate-specific validation.
3. 8c07fd3 — atomic transactions, typed keys and citation.
4. b71295c — parent class, methods and legacy dispatch.
5. 9bc19d1 — reusable contracts, serialization/type safety and benchmark evidence.
6. ff35c32 — documentation/report and final local validation.
7. Final CI evidence — commit titled "Record successful cross-platform shared scheme validation".

Package check and cross-platform CI results are recorded below.

Local `devtools::check(document = FALSE)` completed with **0 errors, 0 warnings,
2 existing notes**: purrr_eval foreign-call registration and the local
`-mno-omit-leaf-frame-pointer` compiler flag. Both were already documented on
main in CURRENT_STATE.md and are outside this refactor. Installed tests passed
5,930 assertions with the same optional skip; examples and all nine vignette
rebuilds passed. Evidence: [check log](shared-scheme/evidence/R-CMD-check.log),
[installed tests](shared-scheme/evidence/installed-tests.txt),
[paired before](shared-scheme/evidence/paired-before.csv),
[paired after](shared-scheme/evidence/paired-after.csv).
Final prose additions to the class overview and scheme guide were also rendered
independently; executable examples were unchanged. `git diff --check` passed.

Cross-platform CI completed successfully against documentation milestone commit
`ff35c32f6bda66c44f89ee069c573a2ab7c726df`:

| Platform | Result |
| --- | --- |
| Linux release | Passed |
| Linux devel | Passed |
| Linux oldrel-1 | Passed |
| macOS release | Passed |
| Windows release | Passed |

[Workflow run](https://github.com/RussJones007/agecraft/actions/runs/49017443383);
[job evidence](shared-scheme/evidence/ci.json). The subsequent commit titled
"Record successful cross-platform shared scheme validation" changes only report,
status and evidence files. Production source, NAMESPACE, tests and vignettes are
identical to the CI-tested revision. No merge or policy/bare-ivs change occurred.
All six implementation milestones and final CI verification are complete;
maintainer review and merge approval remain outstanding.


## Follow-up: approved removal of bare-ivs methods

The maintainer subsequently approved removing both methods. R/utils.r and its
two S3 registrations were removed in a separate change, reducing registrations
from 114 to 112. No age-specific implementation
or computational worker was changed. Ordinary ivs objects revert to dependency
and base behavior; format() remains the boundary inspection interface. Code that
relied on the former bare as.character/summary output must adapt. This removal
also eliminates the Date-count bug by removing its faulty summary implementation.
The original cross-platform results above describe the shared scheme refactor
before this separately approved change. Follow-up validation is recorded below.

Runtime verification with ivs 0.2.0 and vctrs 0.7.4: format() displays bare
Date interval boundaries; as.character() reports an unsupported conversion and
summary() reports an unimplemented summary. Neither fallback supplies the
former Agecraft behavior. This is an intentional compatibility consequence.

Follow-up validation: full development and installed suites each passed 5,930
assertions with zero failures/warnings and one optional mudnester skip. Package
check completed with 0 errors, 0 warnings and the same two existing purrr/compiler
notes; examples and all nine vignette rebuilds passed. The API snapshot removes
exactly the two approved registrations and their method signatures. Two obsolete
tests of the former bare methods now check format(raw) and age-specific summaries
after explicit conversion; their classification and metadata assertions remain.
Roxygen regenerated NAMESPACE and interval help, whose rendered text was checked.
Its existing annotation advisories for the two private scheme S3 hooks remain;
no additional registrations were introduced to address unrelated advisories.
`git diff --check` passed. Cross-platform CI was not rerun for this follow-up.
See [check evidence](shared-scheme/evidence/bare-ivs-removal-check.log) and
[test summary](shared-scheme/evidence/bare-ivs-removal-tests.txt).


## Approved follow-up: logical overlap permission and one completeness result

The maintainer approved replacing the public character `type` policy with logical
`allow_overlap`, default FALSE, and removing `covered` from scheme summaries.
TRUE permits overlap, FALSE rejects it, and neither requires complete coverage.
`domain` remains the coverage range and `complete` the calculated no-gaps result.
This supersedes section 11's earlier two-string terminology recommendation.
Registry output and scheme print/format/data-frame metadata use the new field.
Saved development schemas remain readable without mutation; actual validated
edits write the new field. Definition keys compare normalized permission so the
schema conversion alone does not trigger derivative ancestry. Old constructor
arguments have no alias. Historical serialized fixtures are retained; assertions
account explicitly for the approved policy and summary-schema changes.

The code, reference help, current design/API documentation, README and runnable
scheme examples have been updated together. For this batch, package rebuilds, full package checks, benchmark reruns and
remote CI are deferred
until the maintainer's chosen batch boundary. Focused validation is recorded below.

Focused batch validation passed **2,728 assertions, zero failures, zero warnings,
one optional mudnester skip**. This covers scheme construction, provenance,
coverage, registry/presets, legacy serialization, public API expectations,
accessors, overlaps and warning behavior. All eight presets (ILI, IMM, Yr.5,
Yr.10, Spec, Annual, School, Covid) use `allow_overlap = FALSE`, expose only
`complete` in summaries, retain year units and unique labels, and match the
cut points and source/version metadata in the recorded provenance table.
The maintainer clarified that this review concerns the updated Agecraft scheme
structure, not verification against current external published specifications.
Preset numerical definitions and their unverified source status are unchanged.

Roxygen regenerated the affected help without recompiling native code. Existing
private-method annotation advisories remain unchanged. Vignette source/examples
and README use the new interface. Executable vignette chunks were parsed for
syntax; vignette rendering and package builds/checks remain deferred until after
the batch commit. The changes are recorded in the commit titled
"Replace scheme type with logical overlap permission". No push is included in
this batch-commit step.


## Batch completion summary and release validation

The maintainer authorized the complete checks and merge after review of the
accumulated changes. The implementation batch consists of:

* Shared agecraft_interval_scheme behavior for assessment, typed coverage,
  citation, overlap inspection and atomic provenance-aware replacement.
* Separately approved removal of bare-ivs character/summary registrations.
* Logical allow_overlap in place of type, with complete as the sole public
  scheme-summary completeness result and retained reading of saved schemas.
* Updated constructors, registry, all eight preset checks, documentation,
  vignettes, API fixtures and behavioral contracts.

All implementation work is already committed through f680f32. The working tree
was clean before this summary. Discussion of S7 1.0/1.0.1 has not authorized or
introduced a migration, dependency change, or prototype. S3 remains the scheme
implementation and R >= 4.1 remains the package requirement.

The next separate commit increments the development version to 0.1.0.9005.
The branch will then be pushed and full development tests, source-package checks,
installed tests, examples, vignette builds and the existing five-platform CI
matrix will run. Results will be recorded before the authorized merge into main.


### Development version 0.1.0.9005: complete local validation

Summary commit: 5095d22; version increment: 68e1f53. The first complete run found
one migration test outside the focused selection that reconstructed an old fixture
by passing type directly to the current constructor. Commit 372144b normalizes
that historical policy before reconstruction; the committed fixture and all
classification/metadata assertions are retained. Its focused regression passed
39 assertions. The superseded CI run was cancelled and a fresh run was launched.

On tested revision 372144b8dd1e29bcb0ac90d4dbb3b4336a0f440f, full development and
installed suites each passed 6,065 assertions, zero failures/warnings, and one
optional mudnester skip. R CMD check via devtools::check(document = FALSE) passed
with 0 errors, 0 warnings and the same two pre-existing purrr_eval/compiler-flag
notes. Examples and all nine vignette rebuilds passed. These existing notes were
not treated as merge barriers; this is a development merge, not CRAN submission.

See [check log](shared-scheme/evidence/version-9005-check.log) and
[installed test summary](shared-scheme/evidence/version-9005-installed-tests.txt).
Cross-platform CI passed all five jobs on that same tested revision: Linux
release, devel and oldrel-1, macOS release, and Windows release.
[Workflow run](https://github.com/RussJones007/agecraft/actions/runs/49033606278);
[job evidence](shared-scheme/evidence/version-9005-ci.json).

The final evidence commit changes only developer documentation and evidence;
production source, tests, help, vignettes and version metadata match the tested
revision. The maintainer has authorized merging into main after these checks.
No new merge barrier remains. The integration uses a merge commit preserving the
implementation branch history, followed by a push to origin/main. The final merge
commit is identifiable in git history by its development-version merge subject.
