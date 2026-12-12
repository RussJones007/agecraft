# Private interval scheme extension contract

This is a maintainer contract, not a public subclassing API. There is no parent
constructor, exported generic, default coordinate implementation, or cohort class.

`interval_scheme_assess(x)` privately dispatches on the concrete scheme class.
The age method delegates to `age_scheme_assess(x)`, which retains its concrete
validation entry point and calls `interval_scheme_assess_impl()` with:

* a concrete predicate;
* `validate_intervals(g)`: establish a nonempty, valid, missing-free typed interval
  vector with one compatible coordinate domain and any concrete unit rules;
* `validate_domain(g, d)`: validate an explicit right-open range of the same
  coordinate type, containing all definitions;
* `overlaps(g)`: one nonmissing logical result for already validated intervals;
* `category_labels(g)`: exact stored labels, without repair or display fallback.

The common implementation checks the existing ordered list schema (including
legacy ancestry omission), warning flags, ancestry, identity, metadata, verification,
labels, policy and stored completeness. Order preserves existing age diagnostics.
It returns overlaps, gaps, covered, effective domain and domain_inferred.
Effective domain is a coverage range, not a coordinate-domain identifier.

`interval_scheme_coverage(groups, domain, overlap_worker)` expects validated,
nonempty, missing-free intervals and a NULL or compatible typed domain. It uses
ivs span and set difference with typed endpoints. The worker owns coordinate
safety for overlap computation. Age retains its sorted cumulative-maximum numeric
worker; Date fixtures supply a test worker and never invoke that numeric kernel.
No arithmetic, coercion, endpoint conversion or general interval engine is added.

`interval_scheme_definition_key(x, data)` privately dispatches on the original
concrete object, while data is an unclassed candidate list. Return all substantive
coordinate properties, bounds, ordered labels, policy and domain; exclude cosmetic
formatting and descriptive metadata. Preserve endpoint and domain types. The
shared envelope adds the original leading concrete class and uses identical()
comparison. The age method retains the existing age key including units and
numeric-domain normalization. There is no default method or domain guessing.

`interval_scheme_update(x, fields, values)` validates the original and builds a
raw candidate without recursive setters. It compares keys via the original
concrete dispatch, applies first-ancestor/source rules, assesses the complete
candidate, calculates completeness, preserves input class/attributes, and only
then warns and returns. Invalid edits cannot mutate the original. Existing legacy
objects retain their class on edits; reconstruction adds the parent. Stored
warning preferences survive. The original assessment is reused for warning
comparison, avoiding another validation or gap calculation.

Parent citation, overlap and replacement methods require the concrete assessment
hook. A parent tag alone cannot establish a coordinate domain. Their concrete
age methods explicitly forward, supporting serialized objects lacking the tag.
Summary uses shared assessment with age presentation; format, print, data-frame,
units, extraction and classification remain concrete. Future maintainers should
add display or input-preparation hooks only when a second implemented domain
justifies them. No speculative formatting or classification generic exists.
