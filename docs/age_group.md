> Current formal S3 identifiers (2026-12-12): `agecraft_age`,
> `agecraft_interval`, `agecraft_group`, `agecraft_scheme`. Constructors and
> predicates retain their public names. See [the naming policy](API_POLICY.md)
> and [implementation report](s3_class_prefix_refactor.md).

# age_group contract

## Shared inspection — 2026-12-11

Use age_intervals() for one defining interval per level, including unused levels.
group_intervals() remains a compatible class-specific forwarding interface.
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

Construct with age_group(x, intervals), where x is character labels or a factor.
Retrieve definitions with group_intervals(). Empty definitions and observations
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
