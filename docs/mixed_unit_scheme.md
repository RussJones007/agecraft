# Mixed-unit duration schemes

Branch: `codex/mixed-unit-scheme`, based on `852c6f1` from the current validated
scheme checkout. The original checkout and its untracked comparative benchmarks
were left untouched. The new worktree is attached to the chat. No merge, version
increment, dependency change or native algorithm change is included.

## Architecture decision

Use `c("agecraft_mixed_scheme", "agecraft_scheme", "agecraft_interval_scheme")`.
A mixed scheme is an ordinary age scheme in its normalized day coordinate,
with extra source definitions and a declared conversion policy. Its numerical
intervals satisfy the existing concrete age-scheme contract. Inheritance reuses
accessors, coverage, overlap checks, summaries, citation, atomic replacement and
classification, while specialized validation checks the additional invariants.

A sibling under `agecraft_interval_scheme` would be appropriate for endpoints
without an ordinary age coordinate, such as context-dependent calendar boundaries.
Here it would duplicate age-specific inspection and require broader classification
routing without improving the fixed-duration model. No new superclass or interval
class is introduced. The contained intervals remain ivs-backed age intervals.

## Representation and conversion

`mixed_age_scheme(bands, id, name, conversion_rules = NULL, ...)` accepts paired
source endpoints and units. Original numbers, normalized source-unit names and
labels live in a separate `bands` data frame. Normalized definitions live in
`intervals`, always in days. Gaps and overlaps retain ordinary scheme policies.
An explicit domain is also in days.

`conversion_rules` is independent structured metadata:

* `policy`: `fixed_duration`.
* `unit`: `day`, the one common coordinate.
* `factors`: named days per second, minute, hour, day, week, month and year.
* `provider` and `provider_version`: origin of the table, not external clinical
  verification. Default origin is the installed units package/version.

All seven default factors are read once at construction through the existing
conversion worker. The entire table is serialized, so later classification does
not consult a changed conversion database. Supplied saved/alternative factors
are checked for positive finite values and day = 1. Factors define one scale;
conversion ratios cannot contain contradictory pairwise rules. Alternative
months/years, such as a 30-day month and 360-day year, require explicit metadata.
A 30-day month and 365-day year can also be represented, but then 12 months do
not equal one year: the table makes that assumption inspectable.

Construction explicitly chooses duration approximations for this class.
Classification uses stored factors without requiring `allow_approx = TRUE` again.
Ordinary age schemes and age conversions retain their current safeguards.
`convert_units = "none"` still requires days. Both conversion directions,
interval observations and explicit-domain diagnostics use the saved table.
Floating-point operations use exact half-open predicates without fuzzy tolerances;
conversion direction can still affect observations extremely near a boundary.

Date classification calculates elapsed days through the existing calculation
path. Dates are not retained in assignments or schemes. This cannot reconstruct
elapsed time from a previously rounded/completed or calendar-based reported age.
The source age representation's information limits remain.

## Validation, edits and durability

Validation checks source bands, rules, normalized endpoint agreement and the
entire ordinary scheme contract. It never repairs corrupted saved metadata.
Reversed/zero-width bands after conversion are rejected. All original public
function signatures and class hierarchies remain intact; only the new subclass
selects fixed-duration defaults.

Changing bands/rules rebuilds day intervals and uses the existing derivative
transaction, including first ancestry, verification reset, coverage checks and
atomic failure. Direct interval replacement is prohibited to prevent stale
source definitions. Descriptive metadata changes preserve source status. Source
unit/rule edits count as substantive even if resulting day endpoints agree.
Reconstruction deliberately starts a new object, as for ordinary schemes.

Printing and data-frame inspection expose source units; summaries include rules.
Assignments retain normalized interval definitions, not full scheme metadata.
Keep the scheme separately. Data-frame metadata attributes may be lost through
external table operations; serialization of the scheme retains all fields.

## Validation and performance

Reproduce benchmarks with
`Rscript benchmarks/mixed-unit-scheme/benchmark.R` from this checkout. Synthetic
paired workloads compare the same normalized bands, including output equality
checks, through one million observations. This comparison measures the additional
metadata/policy cost; it is not a comparison against calendar-anniversary
classification, which has a different meaning.

### Local measurements

Linux x86_64, R 4.6.2, units 1.0.1; synthetic five-band definitions. Medians
from seven iterations at one million observations (20 at the smaller sizes).
Construction/validation use 30 iterations. Some cases ran garbage collection
in every iteration; measurements include substantial timing variation.

| Operation, one million observations | Mixed ms | Ordinary ms | Mixed allocated MB | Ordinary allocated MB |
| --- | ---: | ---: | ---: | ---: |
| day classification | 183.0 | 197.9 | 221.2 | 221.2 |
| month conversion and classification | 193.1 | 210.4 | 245.2 | 281.2 |
| elapsed-date classification | 235.5 | 278.6 | 365.2 | 365.2 |
| all memberships | 455.0 | 364.2 | 610.0 | 610.0 |

The normalized day engine is shared. The mixed scheme adds about 1.4 ms of
small-definition validation work, not a per-observation metadata payload. The
month-conversion path uses the frozen scale directly and allocated about 36 MB
less in this workload. No uniform speedup is claimed: the all-membership median
was about 25% slower in this run, while its minimum was 368 versus 359 ms and
allocation was identical. GC-sensitive results warrant repeated measurements
before asserting a throughput regression or improvement. A prior run alongside
other validation work also showed directionally different timing differences;
the retained CSV is the isolated final run.

Five-band construction: 7.29 ms mixed versus 1.50 ms ordinary. Validation:
2.91 versus 1.48 ms. Object size: 8,832 versus 4,720 bytes, a 4,112-byte increase
stored once per scheme. Sizes use base object.size; R-visible allocations are
not peak RSS or full native memory measurements. Timings are exploratory, not
CI thresholds or cross-platform guarantees. Workloads use equal normalized
coordinates and check output identity at every size.

Raw results, size measurements, conversion factors, session information and the
reproduction script are under `benchmarks/mixed-unit-scheme/`. No external
benchmark inputs or original birth dates are retained.

The linked checkout uses a `.git` pointer file. `.Rbuildignore` now explicitly
excludes it so worktree paths are not included in source distributions. This is
packaging hygiene only; it does not change installed behavior.

### Development validation

`devtools::test()` passed 6,773 assertions with zero failures/warnings and one
optional mudnester skip. This includes 151 new mixed-scheme assertions covering
source/normalized agreement, metadata corruption, all seven units in both
conversion directions, default and explicit rules, saved-factor lookup isolation,
serialization, exact boundaries, missing/empty observations, interval containment,
overlap/gap policies, original category indices, atomic edits, provenance, and
elapsed Date/POSIXct classification. Existing ordinary conversion guards remain
covered. Original API exports/signatures and registrations were asserted intact
before extending the release snapshot by two exports and three S3 methods.

Roxygen help was regenerated; its text/HTML rendering was inspected. Private
scheme-hook annotation advisories follow the existing internal-hook convention.
The first complete package check passed with zero errors/warnings, installed
tests, examples and all nine vignette rebuilds. A worktree-pointer packaging note
was then fixed with the explicit build exclusion; the final check is recorded
below. No remote CI or Windows/macOS validation was run.

Final `devtools::check(document = FALSE)` completed with **0 errors, 0 warnings
and 3 existing notes**: the experiments directory, purrr_eval foreign-call
registration and the local compiler flag. Installed tests, examples and all nine
vignette rebuilds passed. Hidden-file checking is now OK. Evidence is retained in
`benchmarks/mixed-unit-scheme/package-check.log` and `validation.txt`.
`git diff --check` passed. The branch is for review and has not been merged.

## Retention and integration decision — 2026-12-15

The maintainer approved retaining this implementation and merging it into main.
The addition supplies mixed-unit source bands with a separate fixed-duration
conversion policy, normalized ivs-backed day intervals, and the existing
age-scheme classification/provenance workflows. It deliberately preserves
ordinary-scheme approximation safeguards. Birth dates need not be retained when
elapsed-day ages are saved. Calendar-anniversary mixed schemes remain outside
this implementation.

The implementation is committed as 3f5bb78. Its initial measurements and checks
above describe the original branch baseline. Integration must preserve main's
subsequent classification optimizations and documentation, and refresh validation
and benchmarks against that combined implementation before publishing main.
