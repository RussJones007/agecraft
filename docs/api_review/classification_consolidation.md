# Classification consolidation and explicit numeric boundaries

Date: 2026-12-11. Baseline: main at
1c1ff79f7eb1a8ccc6da30bcd16be2423b9cf512, version 0.1.0.9002, clean working tree.
The maintainer explicitly lifted the release API freeze, authorized complete
removal of the older lower-level classifier without deprecation, and agreed that
numeric interval conversion must never invent a final boundary.

## Packaging follow-up — 2026-12-11

The maintainer authorized committing and pushing the completed changes as
0.1.0.9003. DESCRIPTION and NEWS now distinguish this iteration from 0.1.0.9002.
The implementation validation evidence below retains its original 0.1.0.9002
version. Targeted version/API/boundary verification at 0.1.0.9003 passed 69 assertions
with no failures, warnings or skips. The complete suite/check was not repeated
for metadata-only changes.
This supersedes the prior uncommitted/no-push instruction; no package release,
CRAN submission or website publication is authorized.

## Result

categorize_age() is the recommended ordinary classification interface. The old
classification generic, its ten methods, method-only helpers, generated help and
current guide references are removed. Necessary shared unit/matching helpers remain
private under neutral names: age_observation_unit, age_convert_values,
age_conversion_is_approximate and age_align_units. No parallel matching engine,
new classification generic, warning shim or dependency was introduced.

The specialized date-based and all-membership functions remain. The categorizer
keeps its existing signature, defaults, ordinary-function dispatch, age_group
output, optional interval output, overlap policies, unit guards, fractional
matching and missing/unmatched diagnostics. Existing shared-helper tests now use
the primary interface; bounds/unit tests were retained rather than discarded with
the retired dispatch methods.

## Explicit numeric boundaries

For nonempty numeric input, as_age_interval() requires at least two increasing
nonnegative boundaries and constructs only consecutive pairs. A finite last
boundary is exclusive. Inf must be explicitly supplied for an open-ended top band.
Integer and double conversion agree. Empty numeric input remains an empty vector.

```r
as_age_interval(c(0, 5, 18))
# [0, 5), [5, 18)
as_age_interval(c(0, 5, 18, Inf))
# [0, 5), [5, 18), [18, Inf)
as_age_interval(c(18, 19))
# [18, 19)
```

One numeric boundary errors rather than creating a one-unit band. Character
completed-age labels have a different, retained meaning: "18" denotes [18, 19)
and "18+" explicitly denotes [18, Inf). A scalar by in categorize_age() remains a
band width; it is not interpreted as a single numeric boundary. Explicit numeric
cut vectors, numeric conversion and age_interval(breaks = cuts) now share the same
boundary semantics. Numeric classification cuts are validated as plain numeric vectors by the
existing breaks constructor. Classification constructs validated breaks directly rather
than constructing a temporary converter result merely to validate it.

## Compatibility and records

This is an intentional pre-release breaking change, with no deprecation period.
Callers must use the primary classifier; an ordinary ordered factor can be
obtained deliberately with generics::as.ordered(result). Numeric converter callers
relying on the final one-unit interval must state its upper boundary explicitly.
Callers needing an unbounded top band must append Inf.

Only the redundant ordinary classification entry point and its methods were
removed. Other legacy wrappers/data aliases, bare-ivs compatibility methods,
class representations and preset definitions are unchanged. The current policy
and guides supersede prior retention/freeze advice. Dated audit reports, raw
inventories and historical NEWS entries remain truthful records of their reviewed
commits; active package source, generated help, reference navigation and current
user guides contain no retired-interface references. Links on the main audit and
function inventory point to this follow-up.

## Surface review

The reviewed fixture changes from 31 to 30 function exports and 119 to 109 S3
registrations. Exactly the removed generic and its ten methods account for the
difference. No additions or changes to surviving formals/default expressions
were accepted. Class hierarchies and all preset values were explicitly checked
against the old fixture before updating it. The historical migration export
allowlist accounts for the removal; saved numerical migration fixtures were not
rewritten. See [snapshot-review.txt](explicit-boundaries/snapshot-review.txt).

## Validation

The 236-assertion focused pass covers the converter, interval behavior, named
classification and public validation. The dedicated explicit-boundary/removal
suite passes 39 assertions, including finite and infinite terminal boundaries,
fractional/integer cuts, output agreement, single-boundary rejection, unchanged
character semantics, unchanged categorizer formals and absent export/registration.
The first complete run found only the four expected API-fixture differences;
all behavioral tests passed before fixture review.

Final validation:

- `devtools::test()`: 5,303 passing assertions, zero failures/warnings, one
  optional installed-mudnester skip (73 seconds).
- Public API audit: 30 exported functions documented; all 109 S3 registrations
  resolve. Surviving formals/defaults, class hierarchies and preset data are unchanged.
- Interoperability audit: all 30 properties observed, including the four documented
  unsupported/data.table metadata-loss boundaries.
- `devtools::check(document = FALSE, check_dir = "/tmp/agecraft-boundaries-check",
  error_on = "never")`: 0 errors, 0 warnings, 2 pre-existing notes concerning
  purrr foreign calls and the local compiler flag. Installed tests, examples,
  vignette checks and all nine vignette rebuilds passed.
- Roxygen documentation regenerated; all Rd topics checked, affected help examples
  executed and rendered numeric-conversion help inspected. Existing reference
  topic links resolve. `git diff --check` passes.

Retained [test output](explicit-boundaries/tests-final.txt),
[package-check log](explicit-boundaries/R-CMD-check.log),
[export inventory](explicit-boundaries/exports.csv),
[method inventory](explicit-boundaries/s3-methods.csv) and
[interoperability table](explicit-boundaries/interoperability.csv) record this
working-tree state. Other temporary logs are under /tmp/agecraft-boundaries-*.log.
No remote CI, downstream population-cube test or source-edition verification was
performed; local checking does not establish CRAN readiness.

The code graph service was unavailable (Transport closed), so source/runtime
inspection was used as the permitted fallback. No commit, push, version increment,
package release or publication was performed for this change.
