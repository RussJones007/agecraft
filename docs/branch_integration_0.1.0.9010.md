# Branch integration: development version 0.1.0.9010

Date: 2026-12-22 (America/Chicago).

## Starting state and safeguards

| Reference | Starting commit | Version |
| --- | --- | --- |
| origin/main | 03d7f7ab686fbe65070890d330ddc5eb31754057 | 0.1.0.9007 |
| Local main | 27d9a5e882409d59750b8fb2815421f4d0cf8373 | 0.1.0.9007 |
| revision/validated-age-schemes | 539d44dfe500ab448368263df1424fa80ebacb9d | 0.1.0.9009 |

Fetched origin before starting. Divergence was 28 main-only and 9 revision-only
commits; local main was six commits behind origin/main. All three existing
worktrees were clean. The revision checkout and mixed-unit worktree remain intact.
Recovery branches `recovery/main-before-9010` and `recovery/revision-before-9010`
retain the two starting remote tips.

Integration uses `codex/integrate-validated-schemes`, based on origin/main,
in an isolated Git worktree attached to the chat. The initial attempt to create
that worktree was denied; the maintainer then requested a retry and approved
creation. No work was discarded. No force-push, branch deletion or worktree
removal is part of this integration.

## Conflicts and their resolution

The real merge encountered the same nine conflicts as the earlier trial:

| File | Resolution |
| --- | --- |
| DESCRIPTION | Retain common metadata; version 0.1.0.9010, date 2026-12-22. |
| NAMESPACE | Regenerate with roxygen2; retain mixed-scheme exports/methods and add mapping: 33 exports, 115 S3 registrations. |
| NEWS.md | Keep both development histories in descending version order, including 0.1.0.9006–0.1.0.9009; prepend integration entry. |
| docs/CURRENT_STATE.md | Retain historical branch validation records and prepend the integrated status. |
| tests/testthat/fixtures/release-api-0.1.0.rds | Audit both branch fixtures against their common ancestor and combine only the approved differences. |
| tests/testthat/test-age-group-migration.R | Expect the historical interface plus mixed-scheme and mapping exports. |
| tests/testthat/test-s3-class-prefix.R | Preserve class-prefix checks and expect 33 exports. |
| tests/testthat/test-shared-scheme.R | Apply the reviewed by/lower/upper changes and mapping signature to the historical fixture, retaining mixed-scheme compatibility checks. |
| vignettes/v01-getting-started.Rmd | Edit authoritative .Rmd.orig, then regenerate the precomputed .Rmd; preserve main's editorial changes and revised grouping examples. |

## Architecture and API compatibility

The existing S3/vctrs classes, ivs-backed intervals, half-open boundaries,
normalization, provenance and saved mixed-unit conversion policies remain.
No dependency, generic, representation or approximate mapping was introduced.

The maintainer explicitly approved mapping mixed schemes through their already
stored day intervals. Existing validated scheme accessors supply those intervals;
mapping neither converts source bands nor compares saved policies. Exact stored
coordinate agreement cannot establish analytical compatibility of different
duration assumptions or values. The caller must retain schemes and assess that
separately. This scope is documented in mapping help, README and the architecture,
interval, scheme, mapping, mixed-unit and API policy documents.

Approved pre-release compatibility changes from revision remain explicit:

- Replace named `age_interval(breaks = cuts)` with `by = cuts`. Earlier
  paired-bound and positional parameters retain their positions. Constructor
  `lower = 0, upper = 80` support scalar widths.
- Regular categorization, including legacy wrappers, defaults to upper 80.
  Supply `upper = 70` (`.upper = 70` for `age.cat()`) for the former definitions.
- Explicit cuts retain finite exclusive ends; only scalar widths append Inf.
- `map_age_intervals()` is additive. It never splits source bands, selects an
  ambiguous alternative, double-counts contributors or aggregates values.

### API fixture audit

The common ancestor fixture has 30 exports and 112 S3 registrations. Main adds
exactly `mixed_age_scheme`, `is_mixed_age_scheme` and the three mixed-scheme
print/format/data-frame registrations; shared exported and method signatures
and the four recorded class hierarchies are unchanged. Revision adds exactly
`map_age_intervals`, renames constructor `breaks` to `by`, appends constructor
limits and changes upper defaults in categorization and both legacy wrappers.
Its S3 inventory, method signatures and recorded hierarchies are unchanged.

The combined fixture starts from main, applies only those explicit revision
signature edits, and adds mapping with the approved signature. It is not a
snapshot of the merged implementation. Reproduce the audit with
`Rscript scripts/validation/reconcile-api-0.1.0.9010.R`; this script uses pinned
starting commits and asserts every permitted historical difference before writing.
The independent public API test and inventory script verify the implementation
against that baseline.

## Preserved functionality and semantic review

Main's fixed-duration calculation, direct integer assignments, shared compiled
interval search, mixed-unit duration construction/classification, saved rules,
date conventions, benchmarking vignette and historical benchmark evidence remain.
Revision's catalog history, unified grouping interface, widths/cuts, upper 80,
exact mapping, ambiguity diagnostics, tests and documents are retained.
The validated catalog was already present on main; no second catalog is introduced.

Byte comparisons against starting main verified unchanged native calendar/search
source and Rcpp exports, shared classification helpers, all-membership classifier,
mixed-scheme implementation, scheme validation and shared scheme implementation.
`calculate_age()` retains main's optimized body. The date classifier's only
revision change is its documented construction example. `categorize_age()` retains
the optimized integer/search path and mixed-rule routing; numeric definitions
delegate to the revised common constructor. The interval constructor and mapping
function bodies match revision. No independently developed algorithm was replaced.

## Documentation and development workflows

Read the required policies and design documents. Reviewed README, NEWS, roxygen,
Rd, NAMESPACE, pkgdown navigation, affected vignettes and current design contracts.
Searches found and corrected one obsolete constructor call in main's optimization
test, stale background-guide links and the precomputed source's old argument names.
Historical benchmark scripts/reports were not indiscriminately modernized.

Getting Started retains fractional storage/display explanations and main's revised
examples, introduces widths/cuts before supplied schemes, and explains upper 80.
Corrected its age-example birth year, inline vector length and mistaken function
name. `scripts/precompute-vignettes.R` knits the authoritative .Rmd.orig and removes
printed trailing padding; package builds render that precomputed .Rmd. The example
and build scripts use this workflow. The build script retains package checking,
uses qualified build calls and avoids the contradictory automatic installation
step brought in by revision. The entire convenience script was not run end to end;
its source-build, documentation, check and precomputation components were run.

Roxygen generation retained its previously documented advisories about private
scheme hooks; no new S3 registrations were invented to silence them. Inspected
rendered mapping help and the rendered text/results in Getting Started and interval
comparisons. The final source archive contains ten rendered vignettes, including
main's age-conventions and benchmarking material. It excludes Git metadata,
benchmarks and docs through the existing build rules, including this report.

## Validation

- Complete development suite: **7,383 passes, 0 failures, 0 warnings, 1 skip**.
- Four new integration tests supply **36 assertions** covering shared regular
  boundaries through optimized classification, boundary values, missing/empty
  observations, serialized mixed policies, exact mapping in both directions,
  incompatible units, corrupted metadata, policy limitations and catalog/group
  definition extraction. Existing suites cover overlaps, ambiguity, partial
  coverage, conversion directions, saved rules and interval observations.
- One initial new assertion expected a more specialized error class than the
  existing incompatible-unit helper supplies. Corrected the test to assert its
  actual established contract; no production diagnostic was changed.
- Public API inventory: **33 documented exports, 115 resolved S3 methods**.
- Interoperability script: **30 successful probes** (26 supported operations,
  4 documented data.table boundaries).
- Precompute script and source build completed; examples, installed tests and
  all ten vignette rebuilds passed in the first full source-package check.
- First `R CMD check --no-manual`: **0 errors, 0 warnings, 0 notes**; installed
  suite also passed all 7,383 assertions. A sandbox dependency-index lookup was
  unavailable; the absent optional mudnester package was informational.
- Final archive validation after guide-link corrections: **0 errors, 0 warnings, 0 notes**; all 7,383 installed assertions and ten vignette rebuilds passed.

Checks use `_R_CHECK_FORCE_SUGGESTS_=false` because optional mudnester is not
installed. Its one installed-package test is skipped; the bundled fixture tests
run. PDF manual generation is omitted with `--no-manual`. No remote CI or other
platform result is claimed. The API inventory's sandboxed sessionInfo probe emitted
a timedatectl/bus advisory; inventory assertions passed. Subsequent benchmark and
check processes specify the local timezone explicitly.

## Performance validation

Representative workloads reuse `benchmark_helpers.R` and the saved mixed-unit
benchmark definitions, with prebuilt inputs, warmups, 15 timed iterations per
block, GC-inclusive medians and two fresh-process blocks per version. Main and
integration run in ABBA order; two revision mapping blocks are interleaved.
Both versions are normal optimized installed builds. Source was unchanged between
the benchmarked integration build and the final archive except guide-link text.

The table reports the median of the two block medians. All classification and
date outputs are identical across starting main and integration; mapping outputs
are identical across revision and integration. Classification uses one million
observations, fixed-duration calculation 100,000, and mapping 1,000 source bands
against 100 targets. Mapping's baseline is revision; all other baselines are main.

| Workload | Starting branch ms | Integrated ms | Time ratio | Allocation ratio |
| --- | ---: | ---: | ---: | ---: |
| exact_mapping | 132.98 | 132.86 | 0.999 | 1.000 |
| existing_age_classification | 46.24 | 47.70 | 1.032 | 1.000 |
| fixed_day_numeric | 1.99 | 2.05 | 1.032 | 1.000 |
| fixed_week_age | 3.41 | 3.53 | 1.034 | 1.000 |
| mixed_all_memberships | 449.52 | 450.40 | 1.002 | 1.000 |
| mixed_day_classification | 29.28 | 29.61 | 1.011 | 1.000 |
| mixed_elapsed_dates | 72.20 | 73.97 | 1.024 | 1.000 |
| mixed_month_classification | 37.70 | 38.27 | 1.015 | 1.000 |
| regular_width_classification | 41.77 | 42.46 | 1.016 | 1.000 |

R-visible allocation is identical in every workload. Median timing ratios range
from 0.999 to 1.034, consistent with modest host/GC variation; there is no material
regression in these representative runs. This is not a cross-platform guarantee
or a rerun of every historical benchmark. Original historical measurements remain
untouched. Raw blocks, sessions, comparison CSV and output-equality validation are
under `benchmarks/branch-integration-0.1.0.9010/`. Large serialized comparison
outputs remain in temporary staging rather than Git.

Final source archive SHA-256: `aa488213c2023afdc85ea2e415d4e0f3bee0af5913854c0f8a852851e923b130`. Validation logs and the
API inventory are retained with the benchmark evidence. Byte comparisons confirm
that the checked archive matches the checkout's production R/native source,
tests, help, catalog, NEWS, README and NAMESPACE.

## Limitations and publication

No unresolved functional or performance failure was found. Optional mudnester,
cross-platform CI and PDF-manual validation are the limits stated above. Existing
floating-point conversion-direction limits and the distinction between calendar
ages and fixed durations remain. Mapping does not certify policy compatibility.

The validated integration merge is
`e6d13e6c4d2004fed9458cebec9bc45ae1d4be81`, with parents
`03d7f7ab686fbe65070890d330ddc5eb31754057` (starting main) and
`539d44dfe500ab448368263df1424fa80ebacb9d` (revision). Final staged diff and
whitespace review passed; no unresolved conflicts or unrelated local files
remained. A fresh fetch confirmed origin/main still matched its starting tip.

This report-only follow-up records the merge SHA; it changes no distributed
package file. Publication fast-forwards the clean existing main worktree and
pushes main without force. The revision and recovery branches are retained.
Remote equality, version and final worktree state are verified after pushing
and reported in the maintainer summary.
