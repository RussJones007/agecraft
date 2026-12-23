# Exact age interval mapping — approved design (2026-12-22)

## Purpose and scope

Expose `map_age_intervals(source, target, unit = NULL)` as a regular function
for proving exact whole-interval mappings of already aggregated age definitions.
Unlike classification or pairwise comparison, this answers whether a target
can be tiled by existing source intervals without gaps, splits or overlap.
Agecraft owns interval mathematics; consumers such as tarr.pop own values,
statistical applicability, missing estimates and lazy aggregation.

## Public contract

Accept plain integer/double cut vectors (at least two if nonempty), character
completed-age labels, agecraft_interval, agecraft_group (all level definitions,
including unused), and agecraft_scheme. Use existing constructors/accessors;
preserve original definition order and names. Numeric cuts are explicit: no
scalar width, implicit terminal cut or inferred domain. Use age_interval(by = ...)
for regular bands. Reject missing definitions, NULL and other unsupported types.
Empty typed definitions are valid.

Both sides must have the same supported time unit or both be unspecified.
The optional unit explicitly fills unspecified units and must agree with any
existing unit; no conversion or approximation is done. Use stored double
boundaries exactly, including fractional and infinite upper endpoints.

Return an ordinary named list of normalized `source`, `target` interval vectors
and `mapping`, a data frame with one row per target in input order:
target_index, target_label, source_indices (unique mapping only), contained_indices,
partial_indices, exact_match_indices, uncovered (interval vectors), complete
(union of contained candidates covers target), overlaps (contained candidates
overlap), exact_derivable, status (unique, ambiguous, not_derivable).
Index lists reference positions in normalized source order; no reliance on labels.
Use integer(0) for absent or unselected indices. Retain actual bounds and unit in
uncovered intervals, without inherited names. Preserve target names as display
labels, falling back to formatted ranges; duplicate labels do not merge definitions.
Keep original schemes separately for provenance.

Partial overlaps are diagnostic and do not prevent a valid whole-interval mapping.
Independent targets may overlap; downstream additive operations must assess
cross-target disjointness separately. Exact derivability is existence of at least
one nonoverlapping full-cover subset, not necessarily uniqueness. Duplicate
source rows are distinct choices. With ambiguous mappings, return no selected
indices, even if a direct match exists.

## Implementation

Use the ivs overlap locator instead of a Cartesian pairwise comparison; use
ivs set difference for uncovered coverage and the shared overlap kernel.
For disjoint contained candidates, complete coverage establishes a unique mapping.
For overlapping candidates, treat intervals as directed edges from lower to
upper boundary. Count paths from target start to end, saturating at two, and
recover the original source indices only for a unique path. This avoids
enumerating exponentially many alternatives; no new dependency or formal class.
Keep all helpers private. Do not alter existing compare/classify APIs or their
ambiguity options.

## Testing and documentation

Cover direct matches, adjacent combinations, gaps and boundary crossings,
complete coverage without a tiling, overlapping candidates with a unique tiling,
ambiguous alternate tilings, duplicate rows, overlapping targets, open ends,
fractional and adjacent numeric boundaries, exact unit compatibility, names,
schemes and groups, empty/missing/invalid input and original ordering.
Cross-check small randomized cases against exhaustive subset enumeration.
Add roxygen reference help, an example in the comparison vignette, README
and reference index; update API fixture, API policy, architecture, NEWS and
CURRENT_STATE. Run focused tests, full suite and package check; record validation.

## Deferred

Automatic mapping selection, full enumeration of alternatives, a mapping class,
mapping composition, conversion of units and any aggregation of associated values
are outside the initial scope.

## Mapping mixed-unit schemes — integration 0.1.0.9010

Mixed-unit schemes are mapped through their already stored day intervals.
Mapping performs no conversion of source bands or observations and does not
compare or reconcile saved conversion policies. Exact day-coordinate agreement
does not establish that two duration policies or their associated values are
analytically compatible. Retain the schemes and assess that compatibility
separately before aggregation.
