# Unit semantics and precision

A byte or a record field preserves a unit label. Neither representation changes
IEEE double arithmetic or supplies missing birth dates. Representation and
measurement policy must be evaluated separately.

| Comparison | Context-free result | Calendar interpretation |
|---|---|---|
| 7 days / 1 week | Equal elapsed duration | Seven 24-hour days |
| 28 days / 4 weeks | Equal elapsed duration | Twenty-eight 24-hour days |
| 30 days / 1 month | Ambiguous | Month length and birth-day rollback matter |
| 365 days / 1 year | Ambiguous | Leap days and yearly anniversary policy matter |
| 12 months / 1 year | Preserve existing approximation guard | Feb 29 + 12 months is Feb 28; default + 1 year is Mar 1 |
| 6 months / 0.5 years | Ambiguous | Half a yearly anniversary span is not generally six monthly anniversaries |

Within fixed units, integer seconds factors are 1, 60, 3600, 86400, 604800.
Integer-valued products are exactly representable while within 2^53. Fractions
such as 1/7 remain binary approximations. The prototype uses double arithmetic
with integer factors, not arbitrary-precision rational storage. Cross multiplication
with checked integer bounds could avoid some division, but R integer storage is
32-bit and overflow requires care. Rational factors do not solve calendar ambiguity.

Calendar comparison can mean ordering anniversary **dates** relative to the same
birth. This is different from converting fractional calendar ages. Both calendars
must share origin, anniversary policy and time basis. Mixed observations with
unrelated origins cannot recover those facts from value/unit pairs.

Explicit `normalize_mixed(..., allow_approx=TRUE)` delegates to existing `as_age()`
and units factors; it does not reinterpret a month as an exact fixed duration.
The default rejects ambiguous conversion. `mixed_compare()` supports same-unit
coordinates and cross-fixed-unit elapsed comparisons; ambiguous comparisons error.
For present values, record equality is reporting identity: 7 days and 1 week remain distinct source
reports even though explicit duration comparison returns equality. Missing-valued records collapse under vctrs equality/missingness even when stored original unit labels differ; group by separate value/unit columns to retain that reporting distinction. Missing values
are not assigned invented durations.

## What precision problems are actually addressed

- Floating-point representation: 0.1 + 0.2 differs from 0.3; none of A/B/C fixes it.
- Conversion rounding: repeated scale multiplication/division can perturb a value;
  native-unit comparisons avoid introducing these operations. See precision.csv.
- Truncation: `age_auto_unit()` and completed-age output discard fractions;
  storing that result in a new class cannot restore them.
- Information loss: numerical month/year conversion cannot recover birth dates.
- Calendar ambiguity: explicit dates and anniversary policies resolve it; bytes,
  integer codes and rational conversion factors do not.
- Classification boundary errors: D compares reference dates directly to whole
  anniversary boundaries, avoiding intermediate fractional-year conversion.
  Existing homogeneous fused classification already avoids age-vector allocation.

No tolerance is silently added to [start,end) membership. Exact lower boundaries
are included and upper boundaries excluded. Arbitrary fractional calendar bounds
need a specified interpolation policy; D deliberately rejects them rather than
inventing one. Existing homogeneous fractional interval behavior stays available.

## ivs ordering and scheme validation

ivs requires an ordered endpoint coordinate. Numeric code order (day < month <
year) is not chronological order. Fixed endpoints can normalize to seconds and
reuse agecraft's ivs-backed intervals without calendar approximation. Endpoints in
a single calendar coordinate can use the existing class. Arbitrary mixed calendar
and duration endpoints do not supply the context-free ordering needed by ivs.

D stores a small boundary definition separately. For one birth it resolves each
whole calendar boundary using baseline anniversary rules and each fixed boundary
using elapsed days, checks strict increase, then constructs ordinary ivs intervals.
Sorting, overlap/gap checks, spans, union and complement are reusable **after** this
resolution. Structural adjacency is explicit in the boundary sequence. Complete
coverage is relative to its first and last bounds; [0,Inf) is complete from birth.
A finite terminal bound does not prove coverage beyond it.

The illustrative nine boundaries are ordered under both leap-day policies over
all 146,097 birth dates in a Gregorian 400-year cycle. This establishes the tested
scheme's calendar behavior, not a validator for every possible mixed scheme.
For example [30 days,1 month) reverses for a February birth and may be zero-width
elsewhere. Global sorting/overlap/partition/completeness claims about arbitrary
mixed schemes must reject unresolved comparisons or be qualified by context.
Combining schemes requires resolving both to the same birth/policy coordinate;
ivs set operations then describe coverage and discard semantic labels as usual.

Serialization of D preserves values, canonical unit codes and labels using R
serialization; the dictionary version must accompany any durable external format.
Separate named value/unit columns are preferred for exchange. Production provenance,
replacement tracking, all-membership output and arbitrary overlap policies are
not implemented by this boundary-sequence prototype.
