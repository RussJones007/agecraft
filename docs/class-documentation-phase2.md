# Class-centric documentation, Phase 2

Baseline: main `10ae339`, development version 0.1.0.9015.
Result: development version 0.1.0.9016. This is a documentation-only change.

## Before and after

| Measure | Before | After |
| --- | ---: | ---: |
| Standalone generated Rd topics | 28 | 23 |
| Dedicated standard-method topics | 4 | 0 |
| Topics containing method-specific aliases | 9 | 0 |
| Method-specific help aliases | 47 | 0 |
| Total help aliases | 96 | 44 |
| Entries displayed by `help(package = "agecraft")` | 26 | 21 |
| Public namespace exports | 33 | 33 |
| Registered S3 methods | 116 | 116 |

A topic is one generated `man/*.Rd` file, including the package overview and
exported compatibility-helper help. The package listing excludes internal-keyword
and package-overview topics, explaining its smaller count. A method alias is an
alias matching a registered S3 implementation name, obtained from the namespace
method table rather than inferred from punctuation. Method-bearing topics include
constructor and generic pages that previously carried such aliases. The four
dedicated topics were `age-methods`, `age_interval-methods`, `age_scheme_methods`
and `units.agecraft`.

The 52 removed aliases comprise 47 S3 implementation names, four obsolete
method-topic names, and the internal `new_age_interval` helper alias. All public
function aliases and class aliases remain. `age_group-class` remains a class
alias on the group constructor page, without an additional topic. Individual
method help queries intentionally cease to resolve; use the associated class
help and ordinary generic calls instead. No exported function is removed.

## Documentation organization

- `age`: fractional storage, completed-unit display, numeric coercion, formatting
  arguments, summary fields and arguments, arithmetic, unit inspection and
  class-aware metadata preservation.
- `age_interval`: boundary labels, factor conversion, integer lower-bound
  extraction, endpoint-table arguments (including `validRN`), coverage summaries,
  nonstandard symbolic units, names, casts and ivs/vctrs interoperability.
- `age_group`: representation, subsetting and `drop`, `droplevels()` restrictions,
  replacement, labels, comparisons, repetition/combination, coercion, definition
  versus observation units, and validated binding.
- `age_scheme`: display, concise formatting, validation, summary and table fields,
  recorded BibTeX attribution, exact field replacement, atomic validation and
  ancestry.
- `mixed_age_scheme`: original-band display and table columns, normalized day
  coordinates, saved conversion rules, inherited summary/citation behavior and
  validated editing.

All 116 registered implementations use `@noRd` with their original registration
tags. Method-specific `@rdname`, `@name`, `@aliases`, and method usage entries are
absent. This includes methods for Agecraft-specific public generics: their public
generic topics remain documented, without implementation aliases. Summary-result
printing and formatting and vctrs interoperability have no public entries.

The three intentionally private dispatch implementations use `@noRd` and
`@exportS3Method NULL`. Roxygen recognizes this explicit non-export declaration,
so its former missing-export diagnostics are resolved without adding namespace
registrations. The generated NAMESPACE is byte-for-byte identical to baseline.

The conceptual `agecraft-classes` overview remains. Vignettes and pkgdown point
to class contracts. Documentation guidance requires checking installed aliases
and help listings, not only topic consolidation or website configuration.

## Verification

The source audit compares every parsed R expression before and after with source
references disabled. All are identical, including function bodies, signatures
and standalone expressions. Runtime exports, registered methods and method
formals are also compared with the baseline. Existing API fixtures and tests
are unchanged.

Generated Rd files are parsed and checked for syntax, duplicate aliases, export
coverage, method aliases and method usage entries. All public exports have help;
there are no duplicate aliases or S3 implementation aliases. All registered
source methods are checked for `@noRd` without index-generating tags.

A fresh installed package is inspected through both `Meta/Rd.rds` and
`help/aliases.rds`. The actual `help(package = "agecraft")` result's topic listing
is captured and inspected. Installed topics and aliases agree with the source
counts above, with no method implementations in the alias lookup. Class and
public function help remain discoverable.

The full pkgdown site is built, including all ten R Markdown articles and the
Quarto background pages. Generated HTML inspection covers the reference index,
all five class pages, their specialized-operation sections, and the affected
articles. Local reference/article links and anchors are checked; the reference
index contains no S3 implementation labels. This is structural HTML inspection,
not a claimed visual browser review.

Validation commands and logs are under `/tmp/agecraft-doc-phase2/`, including
`verify.R`, `metrics.log`, `installed-index.R`, `installed-index.log`,
`installed-index-before.csv`, `installed-index-after.csv`, `help-before.txt`,
`help-after.txt`, `tests.log`, `check.log`, `pkgdown-final.log`, `roxygen.log`,
and `site-inspection.log`. Website output is in `site-final/`. Generated Quarto
cache and background-asset churn are cleaned from the source checkout.

## Validation results

- Roxygen regeneration completed without warnings or unresolved links. No Rd or
  NAMESPACE file was edited manually.
- The complete development suite passed 7,678 assertions, zero failures and zero
  warnings, with one optional-mudnester skip. The installed suite in full package
  check passed the same 7,678 assertions.
- Full R CMD build/check completed Status: OK, with zero errors, warnings or
  notes, including examples and all ten vignette builds/rebuilds. PDF manual
  generation was disabled and `_R_CHECK_FORCE_SUGGESTS_=false` permits the absent
  optional suggestion.
- A final documentation check, after two prose accuracy corrections, also
  completed with zero errors, warnings or notes; it used `--no-tests` rather
  than repeating unchanged computational tests. Its archive supplies the final
  installation. See `check-final.log`.
- The complete final-version pkgdown build succeeded; the final reference was
  regenerated after editorial review. Reference and affected-article local links
  and anchors all resolve. No method implementation labels occur in its index.
- The final source-expression comparison, byte comparison of NAMESPACE, alias
  coverage audit, and `git diff --check` passed. Public API fixtures and test
  implementations are unchanged.

The final archive was installed into the regular Linux R library at
`/home/russ/R/x86_64-pc-linux-gnu-library/4.5/agecraft`. A fresh R process
confirmed version 0.1.0.9016, 23 installed Rd topics, 44 aliases, zero method
aliases, and 21 displayed package-help entries. Both the installed metadata and
actual alias lookup were checked; runtime exports, registrations and method
signatures match the baseline. See `install.log` and `installed-index.log`.
