# Classification interface implementation — 2026-12-27

Development version: 0.1.0.9020. Baseline: main at `7922fd4`, with the
maintainer's existing formatting edits in `R/Age_calculation.r` preserved.
The maintainer authorized a development commit, package rebuild, and push to
GitHub. No CRAN submission or website publication is included.

## Approved public interfaces

```r
categorize_age(ages, by = age_interval(by = 10, above = " +"))
age_group(x = character(), by = age_interval(by = 10, above = " +"), ...)
```

The former categorizer exposed `lower`, `upper`, `sep`, `above.char`,
`multiple`, `convert_units`, `allow_approx`, and `output`. All eight are removed
from that public function. Its second positional argument is now `by`.
The `intervals` alias on `age_group()` is removed without deprecation, by
explicit maintainer approval before the first CRAN release.

`age_group()` retains `multiple`, `convert_units`, and `allow_approx` through
its measured-age methods' dots, and always returns categorical assignments.
Boundary/formatting arguments must be supplied to `age_interval()` instead.
Date methods retain `reference_date`, `unit`, `leap_day`, and `multiple`.

Numeric widths and cut vectors delegate to `age_interval()` using the
observation unit and the preserved " +" suffix. Numeric boundary validation
stays in the constructor. Supplied interval objects use the validated
`interval_definitions()` accessor and chronological sorting. Schemes use the
same accessor while retaining their original object for domain and mixed-scheme
conversion rules. Unsupported definition types receive a classification error.

## Shared engine and preserved behavior

The existing categorizer body is moved to private `age_classify_internal()`.
There is no new matching algorithm or public export. The two ordinary
interfaces, date-classification fallback, and deprecated wrappers share it.
The date fused path is unchanged. The legacy wrappers construct their customized
numeric definitions explicitly and retain their original formals and behavior.

The engine retains conversion-direction safeguards, approximation consent,
mixed-scheme frozen rules, `[start, end)` semantics, interval containment,
missing/unmatched diagnostics, ordered levels, category names, original
observation units, duplicate-label policy, and C++ eligibility/fallback logic.
The interval, group, age, and scheme class representations are unchanged.

S3 dispatch requires explicitly forwarding a generic's default definition
before selecting a method. Regression tests cover this forwarding for numeric,
age, units, interval, label, factor, empty, and date inputs.
Default date classification still requires an explicit unit and reference date;
label inputs must match the default labels or supply another definition.

## Documentation and compatibility

A shared `age_group` help topic documents both signatures, defaults, and when
to choose the convenience wrapper or the advanced constructor. Both function
names resolve to the same topic. Roxygen-generated help,
README, pkgdown navigation, executable vignette sources and generated guides,
active benchmark calls, NEWS, architecture, policy and state records are updated.
The [migration guide](api-migration-0.1.0.9020.md) explains removed arguments,
positional changes and extraction of matched intervals from assignments.
Historical audit inventories and old release notes remain dated records.

The API snapshot changes only the two approved exported function signatures;
exports, registered S3 method signatures and class hierarchies remain guarded
by the existing tests. Tests formerly using advanced categorizer arguments now
use `age_group()` or test the retained private interval-output path explicitly.

## Source reduction

Across the six affected R source files, executable token-bearing source lines
fall from 986 to 981: **five fewer lines**. The metric counts unique lines
containing non-comment terminal tokens from R's parser; documentation and tests
are excluded. The baseline includes the pre-existing working-tree edit.
The classifier body is retained rather than deleted, since date output and
advanced group policies still need it. The gain is a smaller public interface
and centralized ownership, not a large matching-code reduction.

[Per-file measurements](categorization-refactor/source-lines.csv) record the
counts. New regression tests and migration documentation add intentional text
outside this executable-source metric.

## Performance

Nine paired elapsed-time measurements alternate old/new execution order for each
case after garbage collection; observations are seeded uniform ages from 0 to
100, and intentional unmatched values are allowed. Exact result identity is
checked before timing each case. The saved old function predates all changes.
Underlying matching helpers and native code are shared, so these measurements
isolate interface and normalization overhead rather than compare algorithms.

| Observations | Definition | Before (ms) | After (ms) |
|---:|---|---:|---:|
| 1,000 | Numeric width | 4 | 3 |
| 1,000 | Interval object | 3 | 4 |
| 1,000 | Scheme | 6 | 6 |
| 1,000,000 | Numeric width | 140 | 141 |
| 1,000,000 | Interval object | 140 | 141 |
| 1,000,000 | Scheme | 145 | 144 |

Million-observation medians are within approximately 1%. Millisecond-resolution
small-input timings cannot establish a meaningful speed change. These are local
measurements, not statistical performance guarantees or peak-memory measurements.
[Raw medians](categorization-refactor/performance.csv) and
[session information](categorization-refactor/sessionInfo.txt) are retained.
`Rscript benchmarks/categorization-refactor.R 7922fd4` provides the same comparison
protocol using the baseline classifier source from Git.

## Validation

* `devtools::test(reporter = "summary")`: full development suite passed, with
  one optional installed-mudnester skip. Targeted checks after final input
  normalization changes also passed.
* Full `devtools::check(document = FALSE, error_on = "never")`: installation,
  examples, installed tests, vignette checks and rebuilds passed. Installed tests
  passed **8,838 assertions**, with one optional skip and one environment warning
  from `timedatectl` during dependency loading. The check initially reported
  missing help aliases for the retained deprecated wrappers.
* After linking those wrappers to their compatibility help and consolidating
  classification help, `devtools::check(document = FALSE, args = "--no-tests",
  error_on = "never")`: **0 errors, 0 warnings, 7 notes**. Tests were not repeated
  in this documentation-only check; examples and vignette rebuilds passed.
* Final shared-help metadata/example edits passed `tools::checkRd()`, HTML/text
  generation, and execution of all examples extracted with `tools::Rd2ex()`.
  Both function names resolve through aliases on the same `age_group` topic;
  the rendered text includes the choice guide and both default signatures.
* All precomputed guides were regenerated from their executable `.orig` files.
  New output was reviewed for unintended errors. API fixtures deliberately change
  only the two approved public signatures. `git diff --check` passes.

The seven check notes concern `.lintr`, unverifiable remote time, the existing
`experiments` directory, environment `timedatectl` output, the legacy `age.cat`
name resembling an unregistered S3 method, purrr foreign-call analysis, and a
local compiler flag. The optional mudnester catalogue was unavailable; its
installed-catalogue parity check remains skipped. No remote CI or downstream
package suite was run. These checks do not establish CRAN readiness.

Evidence: [development tests](categorization-refactor/development-tests.log),
[installed tests](categorization-refactor/installed-tests.Rout),
[full check](categorization-refactor/full-check.log),
[documentation check](categorization-refactor/documentation-check.log), and
[shared help examples](categorization-refactor/help-examples.log).
