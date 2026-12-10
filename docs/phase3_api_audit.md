---

editor_options: 
  markdown: 
    wrap: 80
---

# Phase 3 class architecture and public API audit — 2026-12-10

Retain S3 and the existing class boundaries for release 0.1.0. The reviewed surface contains 30 function exports, 104 S3 registrations, four class hierarchies, and three names for the same preset data. No production expressions, exports, arguments, class representations, or defaults changed during this audit. Documentation now states the table interoperability boundaries more precisely.

The Agecraft interface is frozen for release preparation and protected by a reviewed snapshot. This does not establish release readiness or certify the downstream tarr.pop integration: version metadata and unit handling need coordination outside this repository.

## Class architecture

| Class | Representation and role | Vector protocol | Validation and missingness |
|------------------|------------------|------------------|------------------|
| `age` | Double S3 `age/vctrs_vctr/double`; fractional observations with one unit | vctrs vector, validated restoration/casts/arithmetic | Constructors/restoration reject negative or infinite ages; missing values allowed; display precision does not change storage |
| `age_interval` | S3 `age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr`; two endpoint fields | ivs representation with vctrs proxies/restoration, bounds-based equality/order | Exact `[start,end)` bounds, paired missing endpoints, optional labels/unit; gaps and overlaps are valid interval data |
| `age_group` | Integer `age_group/ordered/factor`; assignments with one interval per level | Base factor inheritance plus explicit vctrs proxy/restore/type/cast methods; intentionally not a `vctrs_vctr` subclass | Validated level-to-interval mapping; unused definitions retained; missing/unmatched assignments are NA; structural changes require reclassification |
| `age_scheme` | S3 named list containing intervals, identity, purpose, provenance, domain and calculated completeness | One reusable metadata definition, not a per-observation vector | Constructor/accessors validate; setters recalculate coverage and track derivatives; no missing category definitions; inferred or explicit domains |

Constructors, validators, accessors, formatting, conversion, vector operations, missing values, and cross-class responsibilities were checked against source, the existing tests, and runtime probes. `is_*()` predicates identify classes; they are not substitutes for full validation of arbitrarily modified objects. Unsupported direct attribute/class mutation remains outside the public contract.

Scheme warning preferences are retained independently of definition/provenance. Ordinary construction and meaningful edits warn as approved in Phase 1; routine validation and inspection remain quiet. Derived completeness cannot be assigned independently. Summaries calculate overlap, gaps and the effective domain; mathematical partition status is completeness plus absence of overlap, not merely `type = "partition"`.

### S3 versus S7 decision

All four roles already have working constructors, validation, serialization, and tested interactions. Phase 2 obtained its improvement in the matching algorithm without a class-system migration. No demonstrated requirement calls for S7 before this release. S7's presence in an installed downstream package does not require Agecraft to use the same class system.

No S7 experiment or migration was undertaken, and no comparative S7 performance claim is made. A future experiment still requires a separate branch, equivalent behavior/interop tests and measured benefits, with a package-wide target design. Preserve the ivs-based S3 interval class and composition-based scheme design.

## Export review

All 30 function exports have source help aliases. All 104 declared S3 methods resolve to functions; the registration inventory includes their signatures. The three preset names retain identical eight-entry cut-point lists.

| Family | Reviewed exports | Decision |
|------------------------|------------------------|------------------------|
| Date calculation/reporting | `calculate_age`, `age_auto_unit` | Keep fractional-age calculation distinct from completed reporting values and automatic units |
| Age values | `age`, `as_age`, `is_age` | Keep explicit unit/approximation rules and validated vector behavior |
| Interval definitions/relations | `age_interval`, `as_age_interval`, `is_age_interval`, `compare_age_intervals`, `has_overlaps` | Keep ivs representation, exact half-open bounds, optional names and explicit unit rules |
| Assignment and classification | `age_group`, `is_age_group`, `group_intervals`, `categorize_age`, `categorize_age_from_dates`, `classify_age_scheme` | Keep typed assignments, explicit date references, single-assignment policies and separate all-membership table |
| Schemes and registry | `age_scheme`, `is_age_scheme`, `validate_age_scheme`, `scheme_intervals`, `get_age_scheme`, `list_age_schemes` | Keep lightweight composition, calculated characteristics, warning controls and provenance transactions |
| Optional catalogue | `import_mudnester_scheme`, `mudnester_catalogue` | Keep optional dependency and validation/provenance caveats; no external catalogue contents are frozen |
| Legacy wrappers | `age_cat`, `age.cat`, `calc_age` | Retain for 0.1.0 under existing deprecation policy |
| Retained lower-level helpers | `age_cat_iv`, `age_interval_to_char`, `valid_age_interval_symbol` | Retain compatibility exports; primary workflows use the documented higher-level interfaces |

Detailed names, defaults and help topics are in [exports.csv](audits/phase3-2026-12-10/exports.csv); registrations and method signatures are in [s3-methods.csv](audits/phase3-2026-12-10/s3-methods.csv). The existing bare-ivs `as.character`/`summary` registrations remain compatibility infrastructure; no new methods for bare ivs objects were introduced.

### Intentional compatibility differences

- `calculate_age()` retains `start/end` and a current-time default; the approved date classifier uses explicit `birth_date/reference_date`. The automatic-unit reporting helper retains `birth/event`. Do not rename existing arguments merely to make these purpose-specific interfaces identical.
- Numeric `age_interval(breaks=...)` constructs consecutive pairs only. The legacy numeric `as_age_interval()` converter adds a one-unit final interval after a finite last cut. This documented difference is retained.
- Numeric `categorize_age()` retains historical handling of negative/infinite plain values as unmatched; `age()` and `classify_age_scheme()` reject invalid present ages. The source help now explains this difference and the validated input route. Missing/NaN inputs remain missing, not unmatched diagnostics.
- Scheme units are explicit; unitless definitions and observations are not interchangeable with known year-based values. Calendar conversions retain explicit approximation consent. The date classifier calculates directly in definition units instead of introducing approximate conversion.
- Interval names are optional, and category levels are generated with custom label precedence. NA interval names normalize to blank names on concatenation; both retain fallback-label semantics. Documentation now qualifies exact-name preservation accordingly, as already recorded in Phase 1.
- Factor codes are category identifiers; definition units and legacy observation units have different roles. Base factor coercers can preserve subclasses; use `generics::as.factor/as.ordered` for deliberate ordinary-factor conversion.
- The deprecated wrappers/data aliases and reused-development-class migration rules remain. No public export removal or unapproved breaking change is needed for this release. Known source/provenance uncertainty is not repaired by API renaming or a class-system change.

## Table interoperability

The probes use vctrs 0.7.3, dplyr 1.2.1, tibble 3.3.1 and data.table 1.18.6.1. They are scoped observations, not guarantees about every operation/version.

| Workflow | Observed result and release guidance |
|------------------------------------|------------------------------------|
| Base data-frame construction, serialization | Age, interval and category columns retain the reviewed representation |
| Tibble conversion; dplyr filtering/ordering/arithmetic/group summaries | Tested column metadata and category definitions retained |
| vctrs/dplyr binding | Matching columns retain metadata; incompatible age units and category definitions are rejected |
| data.table numeric-age/category subsetting without interval columns | Tested cases retain metadata |
| Direct data.table factor binding | Even matching levels can lose the `age_group` subclass/interval mapping; differing definitions are not validated |
| Direct data.table age binding | Mixed units can silently retain the first unit attribute; this is not a validated Agecraft bind |
| Raw interval record columns in data.table | The tested workflow produces an invalid table because physical record fields are treated as list-column storage; use ordinary bounds/unit columns and retain the definition separately |

Use `vctrs::vec_rbind()`/`dplyr::bind_rows()` when metadata compatibility must be checked. Do not redesign the required ivs representation to conceal unsupported third-party operations. Function help, README, class contracts and the scheme vignette now state the boundaries and show a plain boundary-table representation. The interval-coercion help title was corrected to avoid confusing interval definitions with `age_group` assignments.

All 30 properties in [interoperability.csv](audits/phase3-2026-12-10/interoperability.csv) were observed; entries labelled `documented boundary` are deliberately tested limitations, not successful metadata-preserving operations. New package tests also protect the validated table routes and rejection of incompatible binding.

## Downstream tarr.pop coordination

Two follow-ups remain outside Agecraft; neither was changed here:

1.  The installed tarr.pop 0.0.0.9231 and the inspected checkout declare `agecraft (>= 0.1.0.9021)`. The selected Agecraft 0.1.0 release is lower than that development-version requirement. Coordinate the downstream requirement with the release and repeat integration testing; do not silently change the approved Agecraft release number. An isolated namespace-load probe happened to succeed with 0.1.0, but it does not establish compliance with the declared requirement or prove all downstream workflows compatible.
2.  The inspected `group_ages()` source converts stored character labels to unitless intervals while permitting a supplied unit-bearing target definition. Reproducing that ivs matching pattern with a year-bearing target raises the existing incompatible-unit error. The downstream adapter needs an explicit unit-resolution policy grounded in its dimension metadata; weakening Agecraft's unit checks is not the solution. This is a source-pattern probe, not a completed downstream cube/integration test.

Referenced Agecraft exports remain present and the assignment-versus-definition predicate is used correctly in the inspected source. Full downstream tests were not run; no downstream source edits or cube operations were performed. Record the two coordination items for later integration/release checks.

## Release API freeze and validation

`tests/testthat/fixtures/release-api-0.1.0.rds` records function and registered method formals/default expressions, exports, registrations, class hierarchies, and preset values. `test-release-api.R` compares the running package with that reviewed snapshot using locale-independent ordering. This catches accidental surface changes; it does not replace behavioral or cross-platform tests. Intentional changes require a compatibility review and an explicit snapshot update. Routine correctness fixes and documentation work can continue.

The edited R files have identical parsed executable expressions to the Phase 2 commit: runtime behavior was not changed. The full suite passed 4,474 assertions with no failures or warnings and one optional mudnester skip. The API snapshot also passed under installed-package checking. Updated help passed Rd checks, rendered-text review, and extracted examples; the updated scheme vignette rendered with executable binding examples. Package check passed installed tests and examples but retains the previous 2 portability errors, 1 warning and 2 purrr/compiler notes. Vignette rebuilding was disabled in that check.

To regenerate audit evidence from a checkout:

``` sh
Rscript scripts/validation/audit-public-api.R /tmp/agecraft-phase3-audit
Rscript scripts/validation/audit-interoperability.R /tmp/agecraft-phase3-interoperability.csv
```

Evidence is retained in [the audit directory](audits/phase3-2026-12-10/). Temporary validation logs: `/tmp/agecraft-phase3-final-tests.log`, `/tmp/agecraft-phase3-docs.log`, and `/tmp/agecraft-phase3-release-check.log`. Phase 3's Agecraft audit and API freeze are complete; Phase 4 testing/QA is next. Existing packaging findings and the downstream coordination items remain release-readiness work, not evidence of a clean release candidate.
