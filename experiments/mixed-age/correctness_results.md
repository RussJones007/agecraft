# Correctness evidence and limits

`Rscript experiments/mixed-age/run-tests.R` passes with no warnings or failures.
See results/prototype-tests.log. The automated testthat file covers validated and
empty constructors; zero, missing and fractional ages; invalid/missing units;
negative/infinite observation rejection; size/recycling errors; synchronized A
subset/concatenation/replacement; B raw/integer slice, assign, concatenate and
recycle; record reporting identity; adaptive scalar/RLE/raw modes; explicit fixed
comparison; round trips; calendar ambiguity/approximation guards; serialization;
contextual ivs coverage/set operations; and left-closed/right-open date membership.

Exact date-boundary tests include the previous day, boundary day and following
day at every finite illustrative boundary, Feb 29 birthdays under both policies,
month ends, missing inputs, empty dates and both shared/individual references.
Random tests compare native D, R D and native-unit staging for 1,000 date pairs.
Materialized heterogeneous staging agrees on leap/month-end/missing examples.
All 146,097 births in a Gregorian 400-year cycle validate the illustrative ordering
under both leap-day rules. Ambiguous/reversed February [30 days,1 month) fails.
Fixed-only mixed boundaries normalize to seconds and reuse agecraft intervals.

`Rscript -e 'devtools::test()'` passes the existing production suite:
6,065 passes, zero failures, zero warnings, one skip (optional mudnester absent).
See results/package-tests.log. Production R/C++ sources and DESCRIPTION are
unchanged. No release build or R CMD check is claimed; this is isolated experimental
code outside the package namespace, not a release-ready implementation.

The tidyverse probes deliberately record unsupported/unsafe outcomes instead of
counting successful evaluation as correctness. See tidyverse.csv for metadata
length/value corruption and numeric fallback merging. The dispatch mock-ups are
intentionally invalid objects used to show inherited assumptions, not constructors
that users should call. Separate-column grouping/joining assertions pass.

## Remaining boundaries of this evidence

- D supports Date inputs and whole nonnegative boundary counts, with Inf only last.
  It rejects fractional calendar boundaries. POSIXct/DST and extreme dates are
  production homogeneous capabilities, not demonstrated mixed-date support.
- Native D rejects unsupported native dates/boundary magnitudes; it has no production
  R fallback, diagnostic policy machinery, provenance or age-group output wrapper.
  Its internal C++ entry point takes numeric Date payloads. Use validated Date
  workflows for the experiment; this is not a public API contract.
- Reversed pairs return missing in the prototype; the full production warning/error
  policy is unchanged and verified by the existing suite, not duplicated in D.
- Global mixed-scheme validation is not inferred from a few sample births. Only the
  illustrative scheme gets exhaustive-cycle ordering evidence. General arbitrary
  overlap/gap/partition validation still requires a declared context or proof.
- Rational integer comparisons are analyzed, with exact representable integer
  fixed-factor tests; no arbitrary-precision rational vector is implemented.
- Randomized tests are finite evidence. No tolerance-based boundary repair,
  distributional representativeness, clinical validity or external source authority
  is claimed for these synthetic age schemes and inputs.

The current benchmark runner also passed a complete isolated N=10 smoke run, including its final exports. The original full-grid run saved all measurements and both environment files before a trailing parser error from an in-flight source edit; results/provenance.txt records that issue. Full-grid verification passes with 3,021 timing rows, 378 audited objects and 72 expected unsupported grouping cases. Final native and validated-constructor timings were refreshed successfully.

These limits are adoption constraints, not silently supported operations.
