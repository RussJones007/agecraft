# Agecraft coding guidelines

## Package-prefixed S3 class naming — 2026-12-12

All Agecraft-owned formal S3 class identifiers must begin with `agecraft_`.
Keep the suffix concise and avoid redundant terminology. The four concrete domain classes
are `agecraft_age`, `agecraft_interval`, `agecraft_group` and `agecraft_scheme`.
Summary results use `agecraft_summary_age`, `agecraft_summary_interval` and
`agecraft_summary_scheme`. Existing condition classes already use the prefix.

Public constructors, predicates, coercions, accessors and generics retain their
concise names, such as `age_interval()` and `is_age_interval()`. S3 method
implementations use the actual formal class identifier. Inheritance from external
classes must be intentional and documented; the scheme parent `agecraft_interval_scheme` is intentional; no old class alias
is introduced. User-facing type labels may differ from formal class identifiers.
Encourage public predicates rather than hard-coded class strings.

The [vctrs S3 vector vignette](https://vctrs.r-lib.org/articles/s3-vector.html)
explains how package prefixes prevent conflicting class definitions. This naming
convention does not introduce a dependency or require adopting a new object system.
The existing vctrs dependency and ivs representations are retained.

This is an authorized breaking change before the initial CRAN release. Saved
objects and user-written methods using old class tags require explicit rebuilding
or method renaming. No automatic migration or legacy S3 registrations are supplied.
See [the implementation report](s3_class_prefix_refactor.md). Earlier dated naming
transitions below and in archived audit documents describe their original states.


**Status:** Development instructions for contributors and coding agents\
**Updated:** 2026-11-10\
**Scope:** The `agecraft` R package (`RussJones007/agecraft`)

## 1. Authority and required reading

These guidelines govern **how to implement changes**. They do not redefine the public API or claim that proposed features are implemented.

Before making a change, consult the documents relevant to the task:

1. `docs/API_POLICY.md`    — authoritative for existing public behavior, compatibility, and deprecation commitments.
2. `docs/CURRENT_STATE.md` — documented implementation baseline and outstanding work; verify against the current source and tests.
3. `docs/architecture.md`  — component boundaries and architectural direction.
4. `docs/age_scheme.md`    — proposed scheme design, when working on schemes.
5. This file — coding, testing, and documentation practices.

If documents disagree, **do not silently choose a new behavior**. Preserve the checked-in public contract in `API_POLICY.md`, inspect the implementation and tests, report the discrepancy, and ask for a decision when a public contract would change. A proposal in `docs/` is not evidence of an implemented function. The repository source and tests determine what actually exists.

## 2. R code style and dependencies

- Use descriptive `snake_case` names for new functions and arguments; preserve existing exported names and argument conventions.
- Use `<-` for assignment, consistent indentation, and short, single-purpose helpers. Use the native pipe `|>` when it makes a sequence clearer; R >= 4.1.0 is supported.
- Prefer straightforward base R and existing declared dependencies over adding packages. Avoid nonstandard evaluation unless the API materially benefits from it.
- Qualify external calls with `package::function()` unless a deliberate roxygen import already exists. Do not add broad imports unnecessarily.
- Validate inputs at public boundaries. Report actionable errors with `call. = FALSE` where consistent with existing code.
- Avoid unrelated refactoring, formatting churn, and changing generated files manually when a generator owns them.
- Prefer extending existing helpers to creating parallel interval, unit, or classification engines.

## 3. S3, vctrs, and class design

- Preserve the S3 `agecraft_age`, `agecraft_interval` and ordered-factor `agecraft_group` classes
  and their contracts. `agecraft_interval` is an `ivs`-based interval vector; do not replace it with a plain data frame or lower/upper cut-point list.
- Follow the established `vctrs` proxy, prototype, casting, restoration, slicing, and concatenation behavior. Test class and metadata retention after vector operations.
- Use established S3 generics and register methods correctly. Do not add methods to bare `ivs_iv` without an explicit design decision; the former bare inspection registrations have been removed.
- Use validated constructors rather than setting class or internal record fields ad hoc. Keep internal helpers private unless a public use case justifies export.
- Handle length-zero vectors, missing values, and incompatible types deliberately.
- `agecraft_scheme` is a metadata-bearing S3 object **containing** an `agecraft_interval` vector, not inheriting from `agecraft_interval` and not attached to every observation. Consult `docs/age_scheme.md` for implemented constructors, registry accessors, and validation contracts.

## 4. Age values and interval semantics

These are correctness requirements, not display preferences:

- All age intervals are **left-closed, right-open**: `[start, end)`. For completed whole-year ages, `[1, 5)` corresponds to ages 1–4.
- Preserve fractional boundaries and fractional stored ages. Never round a value merely because its default printed representation shows completed units.
- Require nonnegative finite lower bounds; allow `Inf` only as an upper bound. Missing intervals require both endpoints missing. Reject reversed and zero-width intervals.
- Gaps and overlaps are valid for `agecraft_interval` vectors. Never assume disjointness or complete coverage without scheme-level validation.
- Keep interval identity separate from names and labels. Names affect display and categories, not interval equality or ordering. Distinct intervals must not silently collapse into one factor label.
- Retain `agecraft_interval` names and units when existing vector contracts require it. Coverage operations that merge or split intervals must not carry misleading old labels.

## 5. Units and calendar semantics

- One `agecraft_age` or `agecraft_interval` vector has one explicit or documented unspecified unit; do not silently introduce mixed per-element units.
- Preserve `calculate_age()`'s current default: a fractional `agecraft_age` vector whose ordinary display shows completed units. `as.numeric()` returns the retained fractional values; `as.integer()` returns completed units. The `output = "numeric"` and `output = "units"` options return completed values as documented.
- Preserve established calendar-anniversary rules for years and months, including March 1 handling of leap-day birthdays in non-leap years and month-end rollback. Finer units use elapsed time as documented.
- Do not treat calendar months or years as universally fixed numbers of days. Require `allow_approx = TRUE` for month/year conversions and approximate fine/coarse unit conversions.
- Honor existing classification unit rules: unspecified group units may inherit age units; unitless ages with explicitly unit-bearing groups are rejected; conversion direction is controlled by `convert_units`.
- `compare_age_intervals()` requires matching units and must not introduce implicit conversion.

## 6. Classification and analytical integrity

- Keep `categorize_age()`'s existing default of **one assignment per observation**, ordered-factor output, and an error on multiple matches. Preserve `multiple = "first"` / `"last"` and `output = "interval"` behavior unless an approved API change says otherwise.
- Missing or unmatched ages must not be assigned an invented category. Test exact boundary values, fractional ages, and interval inputs.
- **Scheme distinction:** partitions require disjoint groups; overlapping classifications may intentionally assign multiple memberships. Use `classify_age_scheme()` for explicit multi-membership output while preserving the existing default.
- Never sum overlapping classification categories as if they were additive. Validate disjointness and required coverage before using a scheme for population denominators or rates.
- A crosswalk between grouped intervals does **not** determine how many people belong to finer target groups. Do not allocate aggregated counts without finer data or a documented assumption.

## 7. Age-scheme implementation rules

When extending the initial implementation in `docs/age_scheme.md`:

- Reuse `agecraft_interval` for boundaries, units, labels, and matching. Scheme metadata should describe identity, purpose, provenance, and validation policy without duplicating interval coordinates.
- Distinguish an individually valid interval from a valid **partition** and from a potentially overlapping **classification**. Treat coverage completeness as a separate, explicit property.
- Define how sorting, subsetting, relabeling, combining, and set operations affect scheme validity and provenance. Do not silently retain claims of completeness or official identity after altering boundaries.
- Provide stable identifiers, human-readable names, source/edition/date where known, and explicit uncertainty where not known. Do not present historical presets as current official clinical guidance.
- Maintain scheme objects in `data-raw/age-schemes.R` and generate the bundled `inst/extdata/age-schemes.rds`; independently verify primary sources before asserting external authority. Catalog tables are derived from the objects.
- Keep scheme definitions lightweight and reusable. Prefer a small curated registry with clear provenance and user-defined schemes over hard-coded assumptions about a single universal CDC or WHO standard.
- Confirm any proposed function name, signature, and S3 dispatch approach before treating it as a public contract.

## 8. Performance and interoperability

- Prefer vectorized operations and avoid unnecessary copies of age observations. Keep scheme-level metadata separate from large observation vectors.
- Be mindful that pairwise crosswalks can require `length(x) * length(y)` rows; document or guard against unexpectedly large allocations.

## 9. Tests and validation

Use `testthat` edition 3 and add focused tests under `tests/testthat/` alongside the affected component. Test both successful results and expected errors. At minimum, consider:

- Exact lower/upper boundaries, touching intervals, gaps, overlaps, `Inf`, fractional bounds, missing and zero-length inputs.
- Calendar boundaries, leap days, short months, and fractional age precision.
- Unit inheritance, incompatibility, explicit conversion, and approximate-conversion guards.
- Names, factor level order, interval equality, class restoration, and metadata retention after slicing/combining.
- Multiple matches, missing/unmatched classifications, and partition-versus-classification validation.
- Compatibility of existing wrappers, source-specific definitions, and documented defaults.

Run tests relevant to ordinary changes. Reserve the full development test suite and package checks for version-change commits unless the maintainer requests them earlier. At a version increment, run `devtools::test()` and `devtools::check()` before committing. For documentation changes, run `devtools::document()` and relevant example/vignette checks. Record the commands and outcomes; **never claim a test or check passed if it was not executed**. Do not copy historical assertion counts from `CURRENT_STATE.md` as if they were new results.

## 10. Documentation and releases

- Document exported functions with roxygen2: purpose, `@param`, `@return`, examples, and relevant `@seealso` links. Document error behavior, units, and interval boundaries when they affect interpretation.
- Keep examples runnable and small. Favor realistic surveillance, demographic, and general-purpose use cases without asserting that illustrative age cut points are authoritative.
- Regenerate `man/` and `NAMESPACE` with `devtools::document()` rather than hand-editing generated files.
- Update `README.md`, vignettes, `NEWS.md`, and `CURRENT_STATE.md` when a change affects public use or the documented implementation status. Update `API_POLICY.md` only through an intentional API decision.
- Do not remove deprecated APIs or compatibility aliases earlier than the policy permits. Identify breaking changes and version/release implications before implementation.

## 11. Working procedure for Codex and contributors

For each task:

1. **Read** relevant policies and design documents, then inspect the current source and nearby tests.
2. **State** whether the requested behavior is current, proposed, or a public API change; flag conflicts before coding.
3. **Implement** the smallest coherent change using existing class and helper infrastructure.
4. **Test** normal paths, boundaries, failures, and metadata behavior; add regression tests for bugs.
5. **Document** exported behavior and update affected design/status documents.
6. **Validate** with the relevant development commands and report what actually ran.
7. **Summarize** changed files, compatibility effects, remaining decisions, and any unrun checks.

Do not silently alter public defaults, rename exports, rewrite legacy data, invent source provenance, or implement unrelated features. If a design choice remains open, describe the alternatives and request a decision instead of embedding an arbitrary choice in code.

## 12. Diagnostics

Use private `age_abort()` / `age_warn()` for literal diagnostic text; these
call namespace-qualified `cli::cli_abort()` / `cli::cli_warn()`. Supply one main
problem, an optional `problem` bullet (`x`), and a `remedy` bullet (`i`). Keep
messages concise and actionable. Interpolate user values through variables,
never as cli templates; braces in labels or unit expressions are literal data.
For direct cli calls, use inline `.arg`, `.val`, `.cls`, `.fn` and `.code`
formatting where helpful. Bound offending indices and sample values with
`age_problem_values()` and construct diagnostic details only on failure.

Errors stop invalid operations. Warnings flag consequential nonfatal outcomes
under the established policy. Informational messages are reserved for existing
explicit notices; ordinary successful calculations and package loading stay
quiet. Preserve the existing overlap, incomplete-coverage and unmatched policies.

checkmate determines input validity using its compiled checks. Retain informative
assertions; when more context is needed, use one `check_*()` or `test_*()` result
and report failure through cli. Do not validate the same input twice or replace
checkmate with a second validation framework.

New general conditions inherit from `agecraft_error` / `agecraft_warning`.
Useful domain errors use `agecraft_error_invalid_age`,
`agecraft_error_invalid_interval`, or `agecraft_error_unit_conversion`.
Retain existing unmatched/multiple-match and scheme warning classes and their
`counts` / `count` fields. These existing classes keep their original names.
The private call helper identifies the outermost package entry point on failure.
Leave dependency-owned errors intact to preserve their classes and context.

Test classes, essential content, offending indices, call attribution, retained
metadata and quiet successful paths. Check colour-free ASCII output. Prefer
these tests to exact rendered strings; snapshots are optional for representative
formatting, not a replacement for behavioral tests. Condition text, printed
layout and the change from simpleError/simpleWarning to rlang conditions are
compatibility considerations; callers should use documented condition classes.
