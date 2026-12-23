# Shared registries and interval endpoint tables integrated into main

Development version: **0.1.0.9013**, December 23, 2026.

## Inputs and retained behavior

The merge combines main at `c1f1aeb` with
`revision/validated-age-schemes` at `d953231`, retaining both histories.

Main supplies mixed-unit duration schemes, frozen conversion rules, optimized
elapsed-age calculation, compiled classification, exact mapping of mixed schemes
through stored day intervals, and the precomputed Getting Started workflow.
The working branch supplies fourteen documented schemes in a named RDS registry,
shared-file selection, compact provenance and publication dates, `age_schemes()`,
and numeric endpoint tables through `as.data.frame.agecraft_interval()`.

Mixed schemes use the compact ordinary scheme metadata and retain original bands
and conversion rules. Registry validation preserves those subclasses. Catalog
views report normalized day coordinates; scheme inspection retains original
endpoints and units. Metadata edits preserve conversion rules and track ancestry.
The bundled fourteen interval definitions, units, labels and domains are retained.

## Conflict resolution

Resolve ten conflicted files by combining the features rather than replacing
main's functionality. Keep both S3 method registrations, both guide sections,
and each development snapshot's NEWS/status record. Set the integrated version
to 0.1.0.9013. Regenerate Getting Started from its authoritative `.Rmd.orig`
source using current provenance fields, and regenerate NAMESPACE with roxygen.

Combine the API fixtures from the two pinned commits after checking common
signatures and class hierarchies. Retain the approved compact constructor
signature, add the mixed-scheme exports and methods, and retain the interval
endpoint method. The combined fixture has 34 exports and 116 S3 registrations.

An additional integration test exercises mixed schemes in shared RDS registries,
publication-date ancestry, normalized endpoint tables, original-unit inspection,
saved conversion rules, and classification in days and months.

## Validation

- Development and installed suites each passed **7,819 assertions**, with zero
  failures/warnings and one optional mudnester test skipped because it is absent.
- Full `devtools::check(document = FALSE, vignettes = TRUE, manual = FALSE,
  cran = FALSE)` completed **Status: OK**, with zero errors, warnings or notes.
  Examples and all ten vignette builds and rebuilds passed.
  `_R_CHECK_FORCE_SUGGESTS_=false` accounts for the unavailable optional package.
- Inspected rendered Getting Started, class guide and scheme guide for the
  current provenance catalog, mixed-unit examples, shared-file option and
  endpoint tables.
- `git diff --check` passed. Manual/PDF generation was not requested.

Logs: `/tmp/agecraft-main-full-tests.log`, `/tmp/agecraft-main-merge-check.log`,
`/tmp/agecraft-main-merge-focused.log`, `/tmp/agecraft-main-precompute.log`.
