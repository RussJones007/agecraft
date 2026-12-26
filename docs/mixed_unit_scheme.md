## Named mixed-unit cut points — 2026-12-26

`mixed_age_scheme(bands = NULL, id, name, conversion_rules = NULL, ...,
by = NULL, labels = NULL)` adds named-only cut points and optional labels.
Existing positional bands/rules/metadata calls remain supported. Cut names are
units and can repeat. The input adapter validates chronological order on the
saved fixed-duration day scale, then creates the existing bands data frame.
There is no new class, conversion engine or classification path.

Automatic labels reuse `age_interval_to_char()` for same-unit completed ages;
mixed-unit whole upper bounds subtract one in their original unit. Fractional
bounds and completed upper ages at or below the start use explicit right-open
notation. All-age bands use `All`; repeated generated text receives ordered
` #1`, ` #2`, etc. suffixes. Explicit labels retain existing validation and text.
Labels do not alter original boundaries, saved rules, normalized ivs intervals,
metadata, provenance, coverage, replacement or serialization behavior.

# Mixed-unit duration schemes

The initial sections record the original branch evaluation. The integration
section at the end describes the approved addition to main and refreshed results.

Branch: `codex/mixed-unit-scheme`, based on `852c6f1` from the current validated
scheme checkout. The original checkout and its untracked comparative benchmarks
were left untouched. The new worktree is attached to the chat. At that stage, no merge, version
increment, dependency change or native algorithm change was included.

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


## Integration into main — 2026-12-15

The retained implementation and summary commit 90ab46f were merged into main as
3fec42f. Main's newer compiled classification/elapsed-age optimizations and its
local age-conventions/benchmarking-vignette commit were preserved. Remote research
exclusions were reconciled first. Conflicts were limited to the NEWS introduction
and a duplicate worktree build exclusion; both intended behaviors were retained.

The initial benchmark/check files are archived under
`benchmarks/mixed-unit-scheme/initial-branch/`. Refreshed measurements and checks
at the parent directory describe integration with the optimized engine. The
historical table above describes the initial branch, not current main throughput.

### Refreshed integration benchmarks

Paired synthetic workloads, identical normalized definitions, one million
observations, seven attempted iterations. GC filtering retained only one
non-GC sample for ordinary month conversion, so its timing is particularly
uncertain; retained iteration/GC counts are in the CSV. The run used main's optimized engine before the
metadata-only version increment to 0.1.0.9007; session information retains the
measured 0.1.0.9006 version. Output identity passed at every tested size.

| Operation | Mixed ms | Ordinary ms | Mixed allocated MB | Ordinary allocated MB |
| --- | ---: | ---: | ---: | ---: |
| day classification | 125.2 | 124.6 | 12.0 | 12.0 |
| month conversion and classification | 132.2 | 134.3 | 36.0 | 72.0 |
| elapsed-date classification | 177.1 | 170.7 | 116.0 | 116.0 |
| all memberships | 468.5 | 478.9 | 610.0 | 610.0 |

The integrated single-assignment paths benefit from main's newer engine.
Scheme storage remains 8,832 versus 4,720 bytes. Timings remain host- and
GC-sensitive; these are comparative measurements, not performance guarantees.
No benchmark timing threshold or existing semantic test was weakened.

### Integration validation

`devtools::test()` on the combined implementation at version 0.1.0.9007 passed
6,845 assertions with zero failures/warnings and one optional mudnester skip.
Main's 72 optimization assertions and all 151 mixed-scheme assertions are
included. The merge preserves main's native source and Rcpp exports unchanged.
`devtools::check(document = FALSE)` passed with zero errors/warnings and three
existing notes (experiments directory, purrr_eval registration and compiler flag).
Installed tests, examples and vignette rebuilds passed. Refreshed evidence is in
`benchmarks/mixed-unit-scheme/package-check.log` and `validation.txt`. The final
summary/version commit contains metadata, documentation and evidence changes;
production code matches the checked merge. No remote CI result is asserted.

## Mapping mixed-unit schemes — integration 0.1.0.9010

Mixed-unit schemes are mapped through their already stored day intervals.
Mapping performs no conversion of source bands or observations and does not
compare or reconcile saved conversion policies. Exact day-coordinate agreement
does not establish that two duration policies or their associated values are
analytically compatible. Retain the schemes and assess that compatibility
separately before aggregation.
