# Classification execution and memory

categorize_age is an ordinary function, not an S3 generic. It checks input kind and policy arguments, extracts validated scheme definitions when supplied, sorts definitions or constructs numeric cuts, reconciles units, derives the explicit scheme domain, finds memberships, resolves overlap policy, constructs the ordered assignment and restores observation names/unit metadata.

The baseline disjoint path converts ages to numeric, uses findInterval on sorted lower bounds, masks unmatched values against exclusive upper bounds and constructs a needles/haystack data frame. age_match_indices checks duplicate observation identifiers and creates a second assignment vector. Factor construction then maps identifiers to labels, as.character expands them per observation, and age_group validates labels and matches them back to identifiers.

## Baseline stage measurements

| Stage | Milliseconds | MiB |
| --- | --- | --- |
| classification | 121.932 | 118.334 |
| elapsed | 24.629 | 95.370 |
| scheme_validation | 1.684 | 0.007 |
| alignment | 0.102 | 0.000 |
| locations | 44.393 | 49.633 |
| indices | 9.947 | 3.815 |
| construction | 56.908 | 61.054 |

These are separately timed operations at one million observations and 22 intervals, with unmatched=allow. They are not additive percentages. Rprof samples attributed 38.4% total time to locations and 42.9% to age_group; the full chain also includes factor construction and diagnostics. Sampling used the host's effective 10 ms interval. Rprofmem allocation traces identify observation-sized vectors separately from small definition metadata.

## Alternatives

| Method | Milliseconds | MiB |
| --- | --- | --- |
| label_construction | 60.498 | 49.601 |
| integer_construction | 0.009 | 0.000 |
| findInterval | 43.039 | 38.187 |
| binary_cpp | 37.732 | 3.815 |
| ivs | 531.498 | 142.099 |
| elapsed_cpp | 9.119 | 22.888 |
| elapsed_difftime | 12.296 | 53.406 |
| elapsed_R_seconds | 6.012 | 15.259 |
| elapsed_R_days | 3.877 | 15.259 |

The search experiment compares identifiers for base/C++ and a richer membership table for ivs. Binary search is shared with calendar classification via one private scalar helper. Regular-width arithmetic was screened separately, but 13 decimal-boundary mismatches reject a general replacement. No tolerance was introduced.

The integer-only experiment is an internal-constructor lower bound and deliberately excludes definition validation. The public implementation keeps validation using an empty age_group prototype, then builds assignments directly from validated identifiers. A category-sized factor preserves legacy duplicate-label collapsing and missing-level behavior; this is not an observation-sized intermediate factor.

Matching units already return the original age and interval objects from alignment. Its measured zero allocation does not justify a second unit system. Scheme extraction still validates the current object; no cached ordering, overlap or completeness flags are trusted. The private native caller checks present, sorted, disjoint current bounds on each call. Interval observations, overlaps, empty/missing definitions and unmatched diagnostics use the old general implementation. Under warn/error, the kernel returns NULL at the first unmatched value and diagnostics are produced by the original worker, preserving domain counts and sample indices.

The default warn policy formerly built observation-sized matched/unmatched sets even for fully matched data. The native search proves that every present value matched while producing codes; only genuinely unmatched data falls back to the full diagnostic worker. This preserves option validation and warning/error details without redundant diagnostic arrays for successful input.

Age-class input still makes one numeric coercion vector before the native search; plain numeric input avoids that copy. Zero-copy handling of additional numeric subclasses remains a possible future experiment requiring careful preservation of coercion dispatch.

Definitions and label validation scale with interval count; age conversion, searching and output construction scale with observations. Binary search is O(n log k); category validation/order remain O(k log k). All-membership classification is unchanged. Unmatched diagnostic fallbacks can perform an extra partial native search and allocation; full correctness is prioritized over forcing every input through the compact path.
