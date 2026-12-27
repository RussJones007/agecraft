> Current formal S3 identifiers (2026-12-12): `agecraft_age`,
> `agecraft_interval`, `agecraft_group`, `agecraft_scheme`. Constructors and
> predicates retain their public names. See [the naming policy](API_POLICY.md)
> and [implementation report](s3_class_prefix_refactor.md).

# age_group contract

## Shared inspection — 2026-12-11

Use interval_definitions() for one defining interval per level, including unused levels.
units(group) returns symbolic definition units, not legacy observation units.
These accessors validate without reclassification or structural mutation.


An age_group is an integer ordered-factor subclass with classes
`c("agecraft_group", "ordered", "factor")`. It stores assignments, not original
ages or scheme provenance. The intervals attribute contains one age_interval interval
per level, in chronological order; levels are unique nonblank labels. Observation
names are independent of category names. Missing and unmatched ages use NA.

## Agreed contracts

1. Subsetting preserves every level and definition. Explicit droplevels removes
   unused levels and corresponding intervals together.
2. Combining requires identical ordered bounds, labels and definition units.
   Conflicting cosmetic symbols normalize to age_interval defaults. Mixing with
   ordinary factors or character vectors requires explicit conversion.
3. Unique nonblank relabeling is allowed. Reordering, implicit merging and
   structural edits are rejected. New boundaries require reclassification from
   original ages; disconnected categories cannot become one interval.

Construct with `age_group(x, by = age_interval(by = 10, above = " +"), ...)`, an S3 generic dispatching on `x`.
Character and factor inputs match already assigned labels to interval
definitions; ordered factors use the factor method. Their `by` must be a
chronologically ordered interval vector or a scheme with present, uniquely
labeled definitions. Numeric widths and cuts are not label definitions.

Numeric (including integer), `agecraft_age`, numeric `units`,
`agecraft_interval`, and bare `ivs_iv` inputs share the private classification
engine with `categorize_age()`, with factor output fixed. Numeric `by` is a width when scalar and explicit cut
points otherwise; interval vectors and schemes are also accepted. Matching,
unit conversion, approximation consent, overlap handling and unmatched
diagnostics retain the existing classification rules. Observed intervals
require full containment. Classification options are forwarded through dots;
label methods require empty dots. No method accepts `output`.

Date and POSIXct methods require a named `reference_date` and delegate to
`categorize_age_from_dates(..., output = "factor")`. There is no current-date
default. Definitions must be intervals or a scheme, with a supported unit
inferred from the definition or supplied explicitly for unitless intervals.
Optional `unit`, `leap_day` and `multiple` retain the date engine's contracts,
including fused classification, diagnostics and mixed-scheme duration rules.
Date inputs return one assignment per recycled date pair. POSIXlt inputs
require explicit conversion to POSIXct. The standalone date-classification
function remains supported, including interval output.

Existing `agecraft_group` inputs are rejected: reclassify original ages or
explicitly extract labels for label construction. Logical values (including
bare NA), POSIXlt, lists and tables are rejected. All successful methods return
`c("agecraft_group", "ordered", "factor")`.

Definitions are supplied through `by`; the former `intervals` alias is removed.
Existing second-positional definitions remain supported. The default
`x = character()` constructs empty assignments with the default ten-unit bands.
Default character/factor values must match the default labels. Date inputs
using default definitions require explicit `unit` and `reference_date`.
Retrieve definitions with interval_definitions(). Empty definitions and observations
are allowed. Definition intervals must be present. Duplicate identical intervals
with the same label are collapsed by categorize_age for legacy factor behavior;
identical intervals with distinct labels remain separate categories.

The legacy units attribute records original observation units, while intervals
stores definition units. Combining drops differing observation-unit attributes;
it never changes definition coordinates. Unitless input groups inherit the
observation unit. Interval output remains unchanged.

Base and vctrs slicing, repetition, concatenation and replacement preserve the
mapping. Use vctrs::vec_rbind for binding: base rbind.data.frame reconstructs
factors internally and may discard the subclass and metadata.
Direct data.table row binding can also strip the class and definitions, even
when the factor levels match, and does not validate differing definitions.
Use validated vctrs/dplyr binding before converting a compatible table.
Explicit generics::as.factor/as.ordered conversion drops metadata; base
as.factor/as.ordered return existing factor subclasses unchanged.
Arbitrary attr/class mutation bypasses S3 validation and is unsupported.

Printing identifies the class, length and category-definition unit. vctrs full
type descriptions use `age_group [week]`, for example; abbreviated descriptions
use `aGrp-week`. Unitless definitions display `unspecified` in the full description, `unk` in the
abbreviation and `unknown` in the print header.

## Compatibility

categorize_age factor output gains this subclass and intervals metadata. Factor
codes, readable labels and ordered status remain. Exact class/attribute checks
and previously permissive factor combinations may require changes. The naming transition itself did not change interval matching.

## Reused class name and legacy objects

Before the earlier naming refactor, `age_group` was an ivs interval record.
The current `agecraft_group` is an integer ordered-factor assignment.
`is_age_group()` identifies only the current representation, without acting as
a full metadata validator. No methods are registered for the old `age_group`
tag. Explicit constructor/accessor boundaries still reject old interval records
with reconstruction guidance. Do not operate on saved objects until their
primitive values and nested interval definitions have been reconstructed. See
the migration guide and the current class-prefix report.
