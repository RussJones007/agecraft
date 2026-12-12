# Proposal: fuse calendar ages and disjoint classification

Status: approved by the maintainer in chat on 2026-12-12.
This file records the milestone-2 design. Implementation and measured outcomes
are documented in [the fused-engine results](fused_engine_results.md).

## Existing path

`categorize_age_from_dates()` validates dates, definitions and the requested unit.
A scheme accessor validates the scheme. `calculate_age()` then recycles dates,
applies reversed-date policy, normalizes civil dates, calls `calendar_age_cpp()`
for years/months (with an R fallback), and constructs a validated age vector.
Finer units use elapsed seconds through `difftime()`. `categorize_age()` sorts the
intervals, aligns units, locates matches, checks unmatched observations, resolves
multiple matches and constructs an ordered factor followed by a validated group.
It retains the original observation unit and names but does not retain dates.

Disjoint point matching already uses `findInterval()` plus exclusive-end checking.
Overlap and interval containment use ivs. Replacing that dependency code alone
has no demonstrated end-to-end benefit. See the baseline report and CSV for
measured separation of the public workflow, calendar kernel and matching path.

## Measured limitations

At 1,000,000 observations and 20 equal-width disjoint categories, the optimized
baseline measured 207 ms / 202 MiB R-visible allocation for date classification,
113 ms / 118 MiB for classifying existing ages with a scheme, and 49.9 ms /
7.63 MiB for the calendar kernel alone. These are separate benchmark medians;
they are not additive exclusive timings. Calendar arithmetic is already fast.
The allocation gap motivates fusion, while the classification cost also points
to R construction work. Neither observation proves that custom binary search
beats base `findInterval()`.

Observation-unit conversion is a larger separate bottleneck (about 12.8 seconds
for converting one million day ages to hours). Direct date classification avoids
that conversion already, so this cost cannot be counted as a prospective fused
engine saving. Its investigation belongs to the later approved optimization phase.

## Recommended scope

Implement an internal fast path for date classification against disjoint,
nonmissing definitions. Preserve the existing public function and signatures.
Retain the staged path for overlapping definitions, unsupported native dates,
and initially for elapsed-time units. This limits the first change to the
calendar work for which native support already exists. Do not introduce a
second general classifier, persistent caches or additional compiled dependencies.

Extract a shared scalar calendar calculation helper from `src/calendar-age.cpp`.
Both the existing vector kernel and a new internal fused kernel must call this
helper. Preserve operation order, anniversary arithmetic, supported date range,
leap-day choice and exact double comparison; the helper must not floor ages.
This extraction needs equivalence tests before connecting the fast path.

Suggested private native interface:

```
calendar_classify_cpp(start_days, end_days, yearly, march_first,
                      sorted_starts, sorted_ends)
```

Return integer category indices with NA for absent/unmatched observations and
NULL for a date-range fallback, as the current calendar kernel does. The initial
interface can retain equal-length recycled dates; scalar-native recycling is a
separate optimization requiring evidence. R continues to validate and normalize
inputs, sort definitions, apply date policies and construct results.

The native loop calculates one fractional age and immediately searches interval
starts with binary search, then checks the exclusive upper bound. Complexity is
O(k log k + n log k), with O(n) integer results instead of a materialized double
age vector and location data frame. Interrupt checks remain every 65,536 rows.
Map categories to the existing sorted definition order before result construction.

Unmatched diagnostics require additional design attention: the existing helper
accepts ages to distinguish outside-domain and gap counts and reports indices.
Prefer returning compact status/count information from the kernel, then reuse
the R diagnostic formatter. Audit exact condition classes, fields, counts and
call attribution. Do not recompute the complete age vector on every successful
call merely to support the warning path. A staged fallback on diagnostic cases
is a simpler first implementation if measured fast-path benefits survive it.

## Alternatives and expected benefits

| Alternative | Assessment |
| --- | --- |
| Keep current path | Reliable reference; recommended if acceptance thresholds fail |
| Binary search in fused loop | First candidate; handles unequal widths and gaps |
| Arithmetic indexing | Defer: fractional boundary rounding risks and small practical gain unmeasured |
| Linear scan | Benchmark only for very small k; O(n*k) can lose badly on large schemes |
| Sweep line / interval tree | Defer overlap specialization; ivs already handles output-sensitive matching |
| Construct groups directly from existing match indices in R | Separate promising allocation optimization; validate metadata equivalence first |

Avoiding one double vector saves at least 8*n payload bytes, but this is not a
prediction of total allocated memory or resident memory. Calendar arithmetic
still runs once per observation, and validation/output construction remain.
The baseline does not prove that fusion will reach a 25% end-to-end gain.
No production speedup is claimed and no fused prototype has yet been measured.

## Correctness and compatibility

Preserve half-open exact comparisons, gaps, open-ended upper bounds, missing
pairs, empty input, names, units, metadata and original date recycling errors.
Calendar years/months must use original civil dates and start time zones.
Out-of-range dates must take the R fallback. POSIXct daylight-saving and date
coercion policies remain in R. Overlaps, identical definitions and first/last
resolution use the existing path until an independently reviewed extension.
No approximate conversion is added: direct date classification already calculates
in the definition unit. All-membership classification remains unchanged.

Test deterministic birthdays, both leap-day policies, month-end rollback,
randomized dates, exact/fractional boundaries and immediately adjacent doubles,
missing and reversed pairs, empty/scalar/vector inputs, Date/POSIXct/time zones,
native range fallback, unsorted definitions, gaps, overlap fallback, both output
formats and all seven units. Compare complete objects and diagnostic conditions
against the staged public reference, not just integer codes. Retain the staged
public composition as a testing oracle and fallback.

## Implementation and acceptance

1. Extract and test the shared calendar scalar helper without changing results.
2. Build the private disjoint fused kernel; benchmark binary and small linear searches.
3. Integrate guarded R dispatch, existing constructors and diagnostic behavior.
4. Run randomized and boundary equivalence tests, full tests and package checks.
5. Repeat the baseline on the same hardware with at least ten measured iterations
   for decision cases; test small data and opt-in ten-million-row workloads.
6. Report compiled-size delta and verify supported Linux, macOS and Windows CI.

Accept only with identical semantics and a meaningful benefit: target >=25%
end-to-end improvement or >=30% R-visible allocation reduction at 100,000 and
1,000,000 observations, with no material small-input regression. These are review
criteria, not guaranteed outcomes. Reject or revise fusion if the complexity is
not justified. C++ standard portability, interrupt handling, existing RcppDate
headers and native date limitations must remain unchanged.

After approval, complete and review the fused-engine milestone before selecting
additional interval optimizations. Production code, APIs and dependencies are
unchanged by this proposal.
