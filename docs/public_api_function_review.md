# Agecraft public API and class-method review

> Historical audit at 55d9dd2. Subsequent maintainer-approved classification
> consolidation supersedes the retention recommendation and numeric terminal-cut
> distinction. See [the current follow-up](api_review/classification_consolidation.md)
> and API_POLICY.md. The original observations below are preserved as evidence.

Review date: 2026-12-11. This is an audit and design proposal, not an API decision or implementation authorization.

## Baseline and scope

| Property | Reviewed checkout |
| --- | --- |
| Repository | `/home/russ/R/Projects/agecraft` |
| Branch | `main` |
| Commit | `55d9dd2b6527df4a4baca49ba854e666c5d27a9c` |
| Package version | `0.1.0.9000` |
| Initial working tree | Clean; `main...origin/main [ahead 3]` |
| Scope | Current local source, NAMESPACE, generated help, design/release documents, tests and runtime |

The tracking-ref comparison is local; no fetch or remote verification was performed. No pre-existing uncommitted changes were present. Only new review documents/evidence were created. Source, tests, help, vignettes, dependencies, branches and existing documents were not edited. No commit, push, merge or publication was performed.

The supplied brief ends literally after the beginning of another item following `sort()`. It specifies an inventory and review but the supplied portion does not name output documents. This report, its function inventory and evidence tables implement the available scope without assuming missing instructions.

Required architecture, interval, group, scheme, coding, API-policy, current-state and documentation guidance were consulted, together with the release plan, class-naming migration, and Phase 3–5 reports. The current API freeze remains binding for implementation. Historical design sections proposing subclasses or earlier accessor names do not supersede the implemented contracts. The release roadmap's earlier statement that DESCRIPTION is 0.1.0 is historical: the current development checkout is 0.1.0.9000 after the diagnostic migration.

## Verdict

Retain all four classes and the current public surface for the frozen release. Most apparent duplication serves different input, output, validation or compatibility semantics. The clearest future interface improvement is consistent access to definition intervals and units, rather than reducing exports indiscriminately.

Several inherited or generic-facing behaviors need attention before treating interoperability as complete. One concrete data-frame conversion defect and one unit-output inconsistency are reproduced below. Passing existing tests does not cover those contracts. No critical defect in the reviewed calendar calculation or shared interval matcher was established by this audit.

The complete [function-by-function inventory](audits/function-review-2026-12-11/functions.md) records all 30 exports, exact signatures/default expressions, accepted inputs, output contracts, source/help links, direct package dependencies, related interfaces, individual dispositions, existing test references and actual observations. The [machine-readable inventory](audits/function-review-2026-12-11/functions.csv) supports filtering. The [104-method inventory](audits/function-review-2026-12-11/methods.csv) includes every registered S3 method, its signature, source, implementation, review disposition and explicitly dated historical execution evidence. Registered infrastructure methods are not ordinary exported functions.

## Findings requiring a correctness or contract decision

### F1 — P2: scheme data-frame conversion creates an unintended column

At `R/age-scheme-methods.R:98`, `as.data.frame.age_scheme()` passes `optional = optional` to `data.frame()`. That function collects it as data through `...`, producing an `optional` column rather than implementing the `as.data.frame()` naming convention. `as.data.frame(s)` has seven columns, including `optional = FALSE`; `data.frame(value = s)` includes `value.optional = TRUE`.

```r
bands <- age_interval(breaks = c(0, 5, Inf), unit = "year")
names(bands) <- c("Young", "Older")
s <- age_scheme(bands, "audit", "Audit")
names(as.data.frame(s))
# "scheme_id" "group_index" "label" "start" "end" "unit" "optional"
```

The help also describes `optional` as passed to `data.frame()`, so implementation and that argument description share the mistake. Recommended follow-up: implement the naming/check-names convention deliberately and remove the incidental column, with a schema regression test. This changes observed table columns and needs compatibility acknowledgement, even though it corrects the generic contract. No fix made here. Evidence: `scheme.data.frame.columns`, `age_scheme:data.frame`.

### F2 — P2: interval classification output omits an inherited unit

At `R/Age_calculation.r:364`, the interval branch returns `groups[idx]` instead of the aligned interval definitions. With unitless supplied intervals and day ages, matching interprets bounds as days, factor output retains day-bearing definitions, but interval output remains unitless.

```r
g <- age_interval(0, 5)
a <- age(2, "day")
x <- categorize_age(a, by = g, output = "interval")
attr(x, "unit")                             # NULL
attr(group_intervals(categorize_age(a, by = g)), "unit") # "day"
```

The current help promises original group units for interval output, while broader interval contracts say unspecified groups inherit observation units. Thus this is both an output asymmetry and a contract tension; it is not evidence that numeric matching was incorrect. A result stripped of the known matching unit can later be interpreted in a different unit. Prefer preserving the inherited unit when the supplied definition was unspecified, while retaining original explicit coordinates under `group_to_age`. That is an observable metadata change requiring a reviewed decision and focused tests. Evidence: `interval.inherit.unit`, `factor.inherit.unit`.

### F3 — P2: base factor conversion of ages depends on display precision

The inherited base conversion uses `as.character.age()`, whose default deliberately displays completed units. Thus `base::as.factor(age(c(1.2, 1.8)))` returns two assignments to the same level `"1"`. The stored ages remain distinct. Changing `agecraft.display.fractional` can change factor levels without changing data. This is a consequence of combining intentional display behavior with a non-generic coercer, not a defect in `categorize_age()`.

Recommend documenting the exact distinction and directing exact-value factoring to `factor(as.numeric(x))`, while age-band classification continues through `categorize_age()`. A future `generics::as.factor.age`/`as.ordered.age` could preserve exact numeric categories, but base's non-generic entry points would still differ. Do not change `as.character.age()` into a lossless serialization interface just to influence factor construction. Evidence: `factor.fractional`, base and generics factor probes.

### F4 — P2: character parser silently changes long numeric boundaries

At `R/age-interval-coerce.R:219`, endpoint extraction limits matches to seven digits even though the grammar accepts longer integers. `as_age_interval("12345678+", unit = "second")` stores `[1234567, Inf)`, and `as_age_interval("12345678-12345679", unit = "second")` stores `[1234567, 2345680)`. These are accepted, materially different boundaries, not merely a formatting issue. Large second-based coordinates are a plausible use case.

Recommended follow-up: extract complete numeric tokens or explicitly reject lengths beyond a documented range before extraction, and test large closed labels/open-ended labels using iv_start/iv_end rather than print snapshots. This corrects accepted erroneous output and warrants a compatibility note. Numeric endpoint construction is the available safe route. Evidence: `parser.large.suffix`, `parser.large.range`.

There are two related documentation/validation gaps of lower severity. The help advertises `:` as a separator but `as_age_interval("5:9")` errors. Also, standalone numeric text is limited to three digits by `valid_age_interval_symbol()`, unlike ranges and the grammar. Correct the colon claim and decide on consistent documented numeric limits. Evidence: `parser.colon`, `parser.large`.

### F5 — P3: reserved dots silently ignore misspelled conversion arguments

`as_age(2, unti = "day")` produces age 2 in years. The generic validates `allow_approx`, but methods ignore `...`. The help calls dots reserved, so rejecting supplied dots would give a useful error instead of accepting a plausible wrong-unit call. Make any stricter validation a deliberate compatibility change; extension methods may use dots. This is not grounds to add alternate conversion functions. Evidence: `as_age.dots`.

## Generic integration and simplification priorities

| Interface | Current assessment | Recommendation and compatibility |
| --- | --- | --- |
| `print`, `format`, `as.character` | Ages, intervals and groups have meaningful display; schemes have print but inherited list format/character | Retain existing methods. Consider `format.age_scheme` for one meaningful description; do not treat raw list formatting as a scheme export format. Keep display distinct from numeric precision. |
| `summary` | Scheme summary is rich; group inherits factor counts; interval inherits compatibility summary on bare ivs; age summary errors | Add an age summary only after specifying quantiles, missingness and units. Prefer a class-specific interval summary over extending bare ivs further. Preserve scheme summary fields. |
| `as.numeric`, `as.double` | Age gives stored fractions; group gives codes; interval errors; scheme errors | Keep distinct meanings. Codes are never measured ages. Do not invent numeric midpoints for intervals. Age coercers currently drop observation names; record or improve explicitly if naming preservation is promised later. |
| `as.integer` | Age truncates completed units; interval truncates lower bounds; group yields codes | Retain compatibility, explicitly describe all three meanings. Prefer `ivs::iv_start()` for interval starts. Do not standardize these returns by discarding semantic differences. |
| `as.factor`, `as.ordered` | Base functions are not S3 generics; generics package enables methods. Base retains existing group subclasses, whereas explicit generics conversion drops definitions | Keep namespaced examples. Do not claim registering a method makes base dispatch. Address F3 and avoid a new package-specific factor converter. |
| `as.data.frame` | Age/interval/group use inherited vector routes; scheme flattens group definitions with metadata attribute | Fix F1 in separate work. An inspection table is not an automatic scheme round trip. No new export is needed. |
| `names`, `names<-` | Observation names for ages/groups; category names for intervals; schema field names for schemes | Existing interval accessors are appropriate. Do not redefine scheme names as category labels: use names of extracted intervals. Scheme field renaming through inherited names replacement can invalidate the schema; it is not validated editing. |
| `levels`, `levels<-` | Factors supply group labels; group setter preserves definitions and rejects merges/reordering | Retain. Do not overload levels for arbitrary overlapping interval observations or scheme identity. An interval-definition accessor handles the shared concept better. |
| `units` | No applicable method for any of the four agecraft classes in current probes | Strong future candidate: read-only methods for age and interval, delegating for group definition units and schemes. Choose/document a consistent return compatible with the existing units package, and NULL/unspecified handling. Distinguish original observation units from definition units. |
| `units<-` | No applicable current methods | Defer general conversion setter. Bare replacement has no `allow_approx` argument, and scheme changes must convert domain and ancestry transactionally. A getter does not require a permissive setter. Existing `as_age(..., allow_approx=)` remains the controlled conversion path. |
| `[`, `[[`, replacements | vctrs vector semantics for age/interval; mapped factor methods for groups; field replacement transaction for schemes | Retain. Scheme extraction is field/list extraction, not category selection. Do not turn a composed definition into a vector to make these superficially uniform. |
| `c`, `rep`, `length` | Vector size and metadata for first three classes; inherited list behavior for schemes | Retain supported vector behavior. A scheme's length is currently 14 fields, not category count; use summary$n_groups or extracted intervals. A future deliberate rejection of scheme c/rep would be stricter behavior. |
| `unique`, `duplicated`, `anyDuplicated`, `sort`, `order` | vctrs values/bounds and factor codes for vector classes | Retain existing inherited support with compatibility checks. Bounds-based equality intentionally ignores interval labels; group definition compatibility is stricter. Scheme list operations do not compare reusable definitions analytically. |
| `is.na`, `anyNA` | Observation missingness for vectors; inherited list-field behavior for schemes | Retain; no invented missing-scheme sentinel. Scheme validation is separate from checking list fields for NA. |
| `Ops`, `Math`, `Summary`, mean, median | Age has controlled age-valued operations; ordered-factor operations are category operations; scheme arithmetic has no meaning | Keep supported/rejected operations explicit. Do not replace age offsets with unconstrained units arithmetic or allow aggregate sums of measured ages by accident. |
| `cut` | Natural familiar band-classification generic, but default right closure and scalar breaks semantics differ | A future additive `cut.age` may be useful, but it must honor cut's number-of-bands semantics and explicit boundary choices. It cannot transparently replace categorize_age's width, units, overlap and metadata policies. No release-time rename recommended. |
| `ivs::iv_start`, `iv_end`, relation and set functions | Existing endpoint/interval engine; coverage set operations already used | Prefer these for interval mechanics. Keep compare_age_intervals for domain-specific tables. Set union/intersection must not preserve names or scheme source authority after splitting/merging. |
| `utils::toBibtex` | Existing validated scheme method exports recorded attribution | Keep; no new citation generic or dependency. It does not verify source claims or infer publication dates. |
| dplyr verbs and vctrs binding | Vector protocols already support table operations | Improve shared vctrs correctness, not separate agecraft wrappers for mutate/filter/arrange. Keep validated binding guidance and third-party limits. |

Base documents units access as generic, so read access can be integrated without inventing a package-specific name. [R units reference](https://stat.ethz.ch/R-manual/R-devel/library/base/html/units.html). Returning symbolic units would align with the current units dependency; calendar safeguards still belong to Agecraft. [units reference](https://r-quantities.github.io/units/reference/units.html).

The factor dispatch distinction is explicit in the generics package's design. [generics factor coercion](https://generics.r-lib.org/reference/coercion-factor.html). Base's treatment of existing factors and numeric codes also explains why group coercion cannot stand in for reconstructing ages. [R factor reference](https://www.stat.ethz.ch/R-manual/R-devel/library/base/html/factor.html).

For table compatibility, vctrs separates common type/cast decisions from proxy/restoration. Preserve both layers rather than simply copying attributes after a transformation. [vctrs coercion](https://vctrs.r-lib.org/reference/theory-faq-coercion.html), [proxy and restoration](https://vctrs.r-lib.org/reference/vec_proxy.html). For classification, cut's scalar argument is a band count, whereas categorize_age's scalar by is a width; this prevents a mechanical substitution. [R cut reference](https://stat.ethz.ch/R-manual/R-devel/library/base/html/cut.html).

### One consistent definition accessor

`group_intervals()` and `scheme_intervals()` both return category-definition intervals, despite different storage and validation. They are the strongest consolidation candidate. No existing base/stats/units generic exactly expresses that concept; `levels()` only supplies labels, and `ivs::iv_start()`/`iv_end()` expect intervals, not composed schemes or assignments.

For a future API revision, choose one documented definition-accessor generic with methods for age_group and age_scheme; decide whether identity on age_interval actually helps. Keep existing accessors as forwarding wrappers. Do not expose schemes as intervals through implicit coercion, discard provenance, or return one matched interval per observation from the same accessor. Name and extension contract need maintainer approval before implementation. This proposal adds consistency; it does not justify breaking the frozen release for a lower export count.

## Class architecture and inherited behavior

### `age`: measured age values

A double vector with classes `age/vctrs_vctr/double`, one normalized supported time-unit attribute, optional observation names, and finite nonnegative present values. NA and NaN are missing. Constructors/restoration validate results; `is_age` only checks inheritance. Dates and calculation basis are not retained, so later calendar conversion cannot reconstruct original anniversaries.

Supported numeric and units coercion is explicit. Double coercion preserves fractions, integer truncates, and character formatting usually floors. Arithmetic allows finite numeric offsets and age-plus-age with right-to-left conversion and no implicit calendar approximation; age subtraction from age is unsupported. Mean, median, min/max/range, abs and rounding retain units/class; sums and many other math operations error. Empty extrema cannot produce invalid infinite ages. Matching units are required for common types and comparisons even though arithmetic can explicitly align elapsed units.

Inherited vctrs methods supply slicing, extraction, compatible replacement, repetition, concatenation, missingness, sorting and duplicate handling. Names work for the vector, but numeric/integer coercion drops them in current probes. Data-frame/tibble columns preserve the vector; retain validated binding. `summary(age)` currently errors, despite meaningful mean/median/extrema support. Serialization/unserialization preserved the example exactly; that does not upgrade objects from old package versions.

### `age_interval`: interval observations or definitions

An ivs/vctrs record with double start/end fields and `age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr` inheritance. Every interval is `[start,end)`; upper Inf is permitted, starts finite and nonnegative, and missing endpoints occur together. Gaps and overlaps remain valid. Optional vector unit, required below/sep/above symbols and optional group_names are metadata; `names()` exposes category/observation names rather than physical record fields.

Use exact endpoint construction or breaks; coercion from completed-age text is intentionally different. A finite numeric terminal cut gains a one-unit band through the legacy converter. Unit metadata here may be any nonblank scalar string after normalization; it is not independently certified as a supported age unit until stricter age/scheme/classification validation. Do not silently strengthen that public constructor in an audit.

vctrs handles slice, compatible replacement/combine, missingness, sort, order, uniqueness and bounds equality. Label names do not participate in equality; separate proxies preserve names during vector operations. ivs restoration intentionally discards group names for changed coverage. Matching units are required for comparison/casts/combination; differing cosmetic symbols normalize. Explicit casts to bare ivs discard age metadata. Integer coercion returns truncated starts; double coercion is unsupported. Printing/formatting renders bounds, whereas classification labels prefer nonblank names. Base factor coercion and generics methods can therefore produce different labels. Fractional text formatting is not a parser round trip.

Data-frame/tibble columns and serialization work in supported routes. Direct data.table interval-record columns are a documented boundary. Summary currently dispatches to the package's compatibility method on bare ivs, returning Min/Max/Unique_n; it is not scheme coverage analysis. Width and coverage operations are interval operations, not measured-age arithmetic or inferred allocation weights.

### `age_group`: assigned categories

An integer `age_group/ordered/factor`, with levels, level-aligned intervals, optional observation names and legacy original-observation units. Levels must be unique, nonblank and chronological; present codes reference valid definitions. Missing assignments combine missing and unmatched observations, so retain original input or all-membership status output when that distinction matters. Original ages and scheme provenance are absent by design.

Construct from known character/factor labels or classify ages. Subsetting retains unused levels; droplevels removes levels and definitions together. Replacement accepts existing labels and compatible definitions. Unique relabeling updates interval names; implicit merging and category reordering are rejected. Concatenation requires identical labels, ordered bounds and definition units; differing original-observation unit metadata can be dropped. Comparisons between groups validate definition compatibility. Ordered-factor arithmetic is not measured-age arithmetic. Numeric/integer conversion yields category codes, and summary gives category counts.

Base as.factor/as.ordered return the existing subclass; explicit generics conversions strip definitions. This difference is essential when feeding ordinary factor tooling. Base data-frame binding can rebuild factors and lose metadata; use vctrs/dplyr validated binding. R serialization preserves example definitions. Old interval records bearing this class name require reconstruction, not just retagging. The class predicate distinguishes that legacy representation but does not validate all metadata.

### `age_scheme`: one documented reusable definition

A composed S3 named list containing intervals, id, name, type, domain, calculated complete, purpose, organization, source, reference, version, verified, notes and derived_from. Warning preferences are separate attributes. It neither inherits intervals nor represents one element per observation/category. Intervals must be nonempty, present, uniquely named and explicitly unit-bearing. Source verification is a recorded claim, not external certification.

Construction/validation enforce schema, domain and provenance requirements. A partition type prohibits overlap but does not prove completeness; effective-domain coverage is separately assessed. NULL domain infers enclosing span and cannot detect omitted external ages. Scheme_intervals validates before extraction. Summary exposes effective domain, gaps, overlaps and provenance. Print is concise; inherited list format/character is not a useful scheme report. As.data.frame supplies one group row and a scheme_metadata attribute, subject to F1. Tibble columns require explicit list storage for a reusable scheme; a bare scheme is not a vector column.

Ordinary `$<-`, `[[<-` and batch `[<-` use validated transactions. Substantive definition/source changes capture ancestry, localize identity and clear verification/version as appropriate. Complete and ancestry cannot be freely overwritten. Descriptive/cosmetic changes preserve identity. Inherited names replacement can still corrupt schema, and arbitrary class/attribute manipulation remains unsupported. Field extraction and list c/rep/length/uniqueness are not category-level operations. No analytical ordering, arithmetic or missing-scheme class is promised. Serialize/read back and validate retained definitions; migration from older schema needs deliberate reconstruction. Coverage/set operations on extracted intervals do not carry scheme provenance.

The [observed generic matrix](audits/function-review-2026-12-11/generic-matrix.md) distinguishes errors, inherited results and class-preserving results across all four classes. Full expressions, warnings and dumped outputs are retained in [observations.csv](audits/function-review-2026-12-11/observations.csv). Success of an inherited operation does not by itself establish that the operation is an endorsed public contract.

## Additional public surface

### Data and compatibility names

`age_interval_presets`, `age_group_presets`, and `age.groups` are three publicly accessible dataset names for identical eight-entry lists: ILI, IMM, Yr.5, Yr.10, Spec, Annual, School and Covid. They are data API despite not appearing as explicit function export directives. Cut points lack attached units; they inherit caller interpretation when used numerically. Registry schemes make years explicit. Keep values and aliases through the promised release; numeric presets are historical conventions, not verified current guidance. The installed extdata provenance CSV is a documented resource, not an R function export.

### Session options

| Option | Default | Values and effect |
| --- | --- | --- |
| `agecraft.end_before_start` | `"warn"` | warn with NA results, or `"error"`; date calculation and reporting wrappers |
| `agecraft.display.fractional` | `FALSE` | Scalar TRUE/FALSE; supplies omitted fractional display argument |
| `agecraft.compare.ambiguous` | `"allow"` | allow/warn/error for supported ambiguous interval comparisons; explicit argument overrides |
| `agecraft.classify.unmatched` | `"warn"` | allow/warn/error for present unmatched observations, including domain diagnostics |

Options are read at use time and validated without modifying session settings. Missing observations are not unmatched failures. Constructor warning flags are per-scheme preferences, not additional global options. Do not expose private one-session deprecation state as configurable API.

### Metadata and conditions

Public metadata comprises the age unit; interval unit, symbols and names; factor levels, associated intervals and legacy observation-unit attribute; all documented scheme fields, warning preferences and minimal ancestry; summary fields; scheme_metadata on inspection tables; and classification status/index/group columns. Use existing accessors for intervals, levels/names generics and scheme fields/summary rather than teaching record-field or arbitrary-attribute mutation for routine tasks. A unit getter is the remaining ordinary access gap.

Documented unmatched conditions expose counts (outside_domain, within_domain, no_domain), and multiple-match conditions expose count. The recent diagnostic migration retains these and introduces shared agecraft_error/agecraft_warning parents and domain-specific invalid-age/interval/conversion classes. Exact rendered text is not a stable replacement for those condition contracts. Dependency-owned checkmate/vctrs/ivs conditions remain their own classes. Rcpp entry points, matching kernels, record proxies and validation helpers are internal infrastructure, even where discoverable with namespace introspection.

## Recommended sequence after review

1. Resolve F1, F2 and the silent boundary corruption in F4 as correctness/metadata follow-ups with focused regression tests and explicit compatibility notes. Keep this audit separate from implementation.
2. Correct the colon documentation claim and make the base-factor precision boundary discoverable. Decide on rejecting reserved dots and on parser limits.
3. Specify read-only unit methods and a common definition-interval accessor. Preserve existing names and unit-conversion safeguards. These are proposals requiring an intentional API snapshot review.
4. Consider age summary and scheme formatting before adding alternative classification/coercion names. Keep existing comparison/set interfaces unless concrete use cases justify additional generics.
5. Retain deprecated wrappers/aliases for the promised release. Release checks, downstream coordination and external scheme verification remain separate work; this review does not authorize release or certify CRAN readiness.

## Validation and limitations

Fresh local execution:

- `Rscript scripts/validation/audit-public-api.R /tmp/agecraft-function-review`: 30 function exports documented, all 104 registered methods resolved, three dataset names inventoried, four class hierarchies inspected.
- `Rscript scripts/validation/audit-interoperability.R /tmp/agecraft-function-review/interoperability.csv`: all 30 properties observed, including four documented unsupported/metadata-loss boundaries; see the retained interoperability table.
- Temporary AST/source/help inventory and 194 runtime observations, including 41 operations for each class and 30 targeted observations. Expected errors and warnings are captured as evidence rather than counted as test failures. The probes use explicit `base::as.factor/as.ordered` separately from the generics package.
- `Rscript -e 'devtools::test()'`: 4,674 passing assertions, zero failures/warnings, one optional installed-mudnester skip; duration 66 seconds. Fixture-based optional-provider tests still ran. A passing suite does not refute the newly identified gaps.

The dated Phase 4 method-execution column in methods.csv comes from existing coverage evidence, not a new coverage run; explicit per-export test references are static references, not exact coverage percentages. No new persistent tests were added. No roxygen generation or package check was run for these audit documents; executable package content was not changed. Historical package checks must not be read as fresh release certification.

The knowledge graph was queried first. It returned code definitions but empty outgoing traces for `categorize_age()`, despite visible calls; snippet spans for some one-line definitions also included subsequent code. Source AST/runtime inspection supplemented that incomplete graph evidence. No graph-derived absence of calls was treated as proof of independence. Current installed dependency versions and R session details are retained with the evidence.

Live mudnester import/catalogue could not be exercised because the optional package is absent; their missing-dependency diagnostics were observed and fixture tests reviewed. No external source-edition verification, new performance benchmark, remote CI, cross-platform check, downstream cube test or CRAN submission was performed. Native/calendar matching correctness is supported by the existing suite and reviewed implementation, not an exhaustive proof over all inputs.
