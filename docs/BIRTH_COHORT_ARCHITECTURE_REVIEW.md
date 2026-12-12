# Birth cohort architecture review

**Status:** Architectural investigation and recommendations; no implementation authorized by this document.
**Reviewed:** 2026-12-12.
**Baseline:** `main` at `389fe0a37263a05ccd81f33b17ae801825c011bf`, agecraft 0.1.0.9004.
**Working branch:** `architecture/birth-cohort-review`.
**Scope:** Exact birth-date bands and intentionally overlapping generational bands; alternatives A, B and C. Existing formal class names are retained by maintainer instruction.

## 1. Executive summary

The existing architecture can accommodate birth cohorts without replacing its interval engine, changing scheme storage, or giving every classification result a common parent. The strongest shared abstraction is a documented interval classification scheme. Schemes already contain identity, provenance, validation policy and coverage assessment that go beyond `ivs`.

**Recommendation:** Prefer alternative B as the target architecture: direct `ivs` interval subclasses, a shared scheme superclass, and separate assignment classes. Introduce the scheme superclass in a separately approved, bounded change before the initial CRAN release **if** its real inherited behavior and compatibility tests can be completed. This is beneficial preparation, not a release blocker. If that work would expand the release scope or produce only an empty marker class, release the current hierarchy (A), retain concrete methods for old objects, and introduce B with the cohort family. Do not add a superclass merely to reserve its name.

Alternative C is viable for **single-assignment ordered factors**, but is not justified before release. Its potential contract is narrower than a universal classification-result abstraction. Current all-membership output is a plain long data frame, not `agecraft_group`. Overlapping generations do not make an ordered factor capable of storing several memberships per observation. A later group superclass should depend on a concrete cohort assignment implementation and measured reduction in invariant-preserving methods.

No existing age class should be renamed. In particular, `agecraft_interval` is the existing concrete age interval class, **not** a new common interval parent. Future `agecraft_birth_cohort`, `agecraft_cohort_scheme`, and `agecraft_cohort_group` names below are provisional. No placeholder classes, public functions, metadata fields, S7 changes, dependencies or algorithm changes are proposed for this review commit.

The most consequential contracts to settle are domain versus coordinate type, completeness versus nonoverlap, typed restoration, and single versus multiple membership. Most are already implemented for age; the task is to preserve their meaning while removing age assumptions from any future shared scheme layer.

## 2. Current class hierarchy and evidence

The following **class vectors were verified in the development-loaded package**, rather than inferred from historical diagrams:

| Object | Actual class vector | Storage and relationship |
| --- | --- | --- |
| Measured age | `agecraft_age`, `vctrs_vctr`, `double` | Numeric values with one unit; separate elapsed-age semantics |
| Age interval | `agecraft_interval`, `ivs_iv`, `vctrs_rcrd`, `vctrs_vctr` | Record of double `start` and `end` vectors; directly extends `ivs` |
| Age assignment | `agecraft_group`, `ordered`, `factor` | Integer codes plus levels and associated interval definitions |
| Age scheme | `agecraft_scheme` | Scalar S3 list containing the interval vector and metadata |
| Birth date | `Date` | Base R calendar coordinate; no agecraft value class needed |

Inheritance therefore runs from `vctrs_vctr` through `vctrs_rcrd` and `ivs_iv` to `agecraft_interval`. The scheme **contains** intervals, while a group **associates** one interval with each factor level. Neither schemes nor groups inherit from intervals. A scheme is not currently a vctrs vector: `vec_ptype(scheme)` rejects a scalar S3 list. Ordinary `scheme[1]` returns a plain list of fields, not a smaller valid scheme. These are existing behavior, not missing vector methods to fill in.

Sources: [interval constructors and restoration](../R/age-interval-class.R), [age values](../R/age-class.R), [group constructors and validation](../R/age-group.R), [scheme construction and assessment](../R/age-scheme-class.R), [class help](../R/class-help.R), and [registered methods](../NAMESPACE). Current documentation agrees on composition: [architecture](architecture.md), [interval contract](age_interval.md), [group contract](age_group.md), and the implemented portion of [scheme design](age_scheme.md).

Historical sections use previous names and versions. For example, the architecture guide still contains an old `new_iv(class = "age_interval")` description, while source constructs `agecraft_interval`. The current prefix policy and source take precedence; this review does not repeat the historical name as the current class.

## 3. Dependency responsibilities

Installed versions inspected: R 4.6.2, ivs 0.2.0, vctrs 0.7.4, checkmate 2.3.4, cli 3.6.6 and units 1.0.1. These are the audit environment, not newly imposed minimum versions. [DESCRIPTION](../DESCRIPTION) remains unchanged.

| Layer | Verified responsibility | Boundary to retain |
| --- | --- | --- |
| vctrs | Record/vector infrastructure, size and recycling, proxies, type negotiation, casting and restoration | It cannot infer age units, category-definition compatibility or provenance from raw values |
| ivs | Typed right-open intervals, matching, spans, grouping and coverage set algebra | It does not define age validity or documented classification schemes |
| Agecraft interval | Nonnegative age bounds, numeric age units, names and age display, stricter missing-pair validation | Future calendar endpoints must retain `Date`; do not pass through numeric age constructors |
| Agecraft scheme | Source-aware definitions, policy, domain, coverage, edits and ancestry | Keep scalar composition; no reason to make a scheme an interval vector |
| Agecraft group | One assignment per observation, ordered level-to-interval mapping, compatibility | Factor codes are category identifiers, never age/date coordinates |
| units / lubridate | Numerical unit conversion and calendar/date support | Numerical month/year conversion remains approximate; a date is not a duration |
| checkmate / cli | Input checks and structured diagnostics through existing package helpers | Shared validation must not create a competing validation/error framework |
| R / Rcpp / C++ | Domain policies, disjoint matching and calendar-age computation | Retain measured optimizations and existing fallbacks |

The [ivs introduction](https://davisvaughan.github.io/ivs/articles/ivs.html) demonstrates typed Date endpoints and right-open interval operations. Its [developer constructor](https://davisvaughan.github.io/ivs/reference/new_iv.html) supports subclasses but performs minimal checking. The [vctrs proxy/restore reference](https://vctrs.r-lib.org/reference/vec_proxy.html) distinguishes scalar S3 lists from vectors and explains why data-dependent attributes need restoration. The [S3 vector guide](https://vctrs.r-lib.org/articles/s3-vector.html) describes type negotiation and casts. These dependency capabilities support the division above; they do not supply Agecraft's domain contracts.

Installed `help("iv_restore", package = "ivs")` and namespace bodies were also inspected. `iv_restore(x, to)` dispatches on **to**; its `ivs_iv` method returns x. A direct `new_iv()` subclass normally needs no `iv_proxy()` method because its start/end fields already work, but needs restoration when class-specific metadata must be reconstructed. Agecraft correctly has its own `iv_restore` method. The web tool could not retrieve the standalone ivs restoration reference; the installed help is the version-specific authority for that part of the audit.

## 4. Class property audit

Categories below identify ownership: **V** vctrs, **I** ivs, **A** age, **S** scheme, **G** assignment, **H** potentially shared with cohorts, **R** potentially redundant. A shared property need not require inheritance.

| Class/property | Ownership | Verified role and disposition |
| --- | --- | --- |
| Interval start/end record layout and vector size | V, I | Retain; dependency-owned storage and equal-length fields |
| Interval `[start,end)`, positive width | I, H | Retain; no extra interval superclass required |
| Double endpoints, nonnegative finite start, upper `Inf` | A | Retain only for age; cohorts need typed calendar validation and their own open-end policy |
| Paired missing endpoints | I, A, H | ivs supports missing pairs; agecraft rejects partial pairs before dependency construction, whereas public `ivs::iv()` normalizes them |
| Interval `unit` | A | One normalized optional string; schemes require a supported explicit time unit; cohort calendar precision is not an elapsed-age unit |
| Interval `symbols` (`below`, `sep`, `above`) | A | Three named scalar strings; completed-age notation is not a general date formatter |
| Interval `group_names`, exposed through `names()` | H | Optional per-element labels, separate from record field names and identity; retain restoration behavior |
| Interval class vector | V, I, A | Preserve concrete class and external parent order; no extra common interval parent |
| General proxy `.group_names` / `.group_named` | V, H | Transient transport of element metadata through vector operations, not persistent scheme fields |
| Equality/comparison proxies of bounds only | V, H | Intentional omission of labels; shared structural idea, still domain-checked |
| Group integer codes / `levels` / ordered status | Base factor, G, H | One code per observation, one interval per level; suitable candidate contract for a later single-assignment superclass |
| Group `intervals` | G, H | Complete level-aligned definitions, including unused levels; validate chronology and labels |
| Group observation `names` | Base R, G, H | Distinct from category names; retain through supported operations |
| Group legacy `units` attribute | A, R | Original observation unit, not definition coordinates; keep for compatibility, do not require in a shared parent |
| Group provenance or source observations | Absent | Original ages, dates and scheme provenance are not stored; do not invent a requirement |
| Scheme `intervals` | S, H | Nonempty valid named intervals with no missing definitions; age-specific concrete type check stays in age subclass |
| Scheme `id`, `name` | S, H | Required scalar identity and title; IDs follow existing syntax, not guaranteed globally unique |
| Scheme `purpose`, `notes` | S, H | Optional text; there is no separate implemented `description` field |
| Scheme `organization`, `source`, `reference`, `version` | S, H | Optional issuer/resource/citation/edition; unknown values remain NULL |
| Scheme `verified` | S, H | Caller claim requiring source/reference/version, not independent verification |
| Scheme `derived_from` | S, H | First tracked ancestor identity/source metadata; protected ordinary replacement, not full history |
| Scheme `type` | S, H | Validation policy: partition rejects overlap; classification permits it |
| Scheme `domain` | S, A, H | Stored NULL inference policy or two unclassed numeric age bounds; future shared layer must preserve endpoint type |
| Scheme `complete` | S, R | Stored calculated value checked against coverage; legacy NA accepted and assessed on inspection; keep schema compatibility rather than remove as apparent cache duplication |
| Scheme warning attributes | S, H | FALSE opt-outs stored separately from definition/provenance; absent means TRUE, including older objects |
| Derived coverage `overlaps`, `gaps`, `covered`, effective domain and inference flag | I, S, H | Assessment/summary outputs, not additional persistent scheme fields |
| Summary result classes and display `digits` | Inspection | Separate inspection outputs, not additional domain representations or necessary common parents |

There is no stored generic coordinate-domain tag, calendar precision, multiple-membership group attribute, source-verification service, complete event history, or separate partition/coverage superclass. Do not add fields merely because a future family could use them.

## 5. Method-by-method audit

The tables below inventory source-defined methods for the three classes, both directions of double dispatch, coercion methods into intervals, and retained bare-ivs compatibility methods. Each row records the generic, responsibility, relevant dependency support, domain/future applicability, disposition and risk. Names are exact source function names, even when NAMESPACE registers a qualified generic such as `base::units` or `generics::as.factor`.

**Notation:** H = structural idea potentially reusable for cohorts; A = age-specific; G = single-assignment semantics; S = documented-scheme semantics. “Generalize later” means adapt a private helper or inherited contract after typed validation, never reuse numeric age methods on Date values. Risk describes consequences of changing/removing the method. Concrete wrappers should remain for older serialized objects if behavior later moves to a parent.

### 5.1 Interval methods and coercion

| Method / source | Generic | Current responsibility | Dependency support | Domain / cohort applicability | Disposition | Risk |
| --- | --- | --- | --- | --- | --- | --- |
| [`age_intervals.agecraft_interval`](../R/age-accessors.R#L40) | age_intervals | Validate and extract/return definitions | S3 dispatch; no dependency scheme accessor | H; future typed accessor | Retain wrappers; scheme may inherit later | Wrong definition type or lost validation |
| [`vec_ptype_abbr.agecraft_interval`](../R/age-interval-class.R#L131) | vec_ptype_abbr | Report age-specific type and optional unit | vctrs type display | A/G display; analogous cohort method | Retain | Incorrect type labels or unit interpretation |
| [`vec_ptype_full.agecraft_interval`](../R/age-interval-class.R#L135) | vec_ptype_full | Report age-specific type and optional unit | vctrs type display | A/G display; analogous cohort method | Retain | Incorrect type labels or unit interpretation |
| [`vec_restore.agecraft_interval`](../R/age-interval-class.R#L144) | vec_restore | Rebuild validated class and aligned names/definitions | vctrs proxy/restore | H mechanism; current constructor concrete | Retain specialized reconstruction | Hard-coded constructors can erase future subclasses |
| [`iv_restore.agecraft_interval`](../R/age-interval-class.R#L154) | iv_restore | Reconstruct interval bounds/unit/symbols; discard names | ivs restoration on to | H policy; current endpoints A | Retain | Merged/split coverage must not retain misleading labels |
| [`names.agecraft_interval`](../R/age-interval-class.R#L298) | names | Expose group_names instead of record field names | Base names; vctrs record storage | H element metadata | Retain | Record field names are not category names |
| [`names<-.agecraft_interval`](../R/age-interval-class.R#L301) | names<- | Set optional per-interval names with length handling | Base names conventions | H label storage | Retain | Padding, missing and empty labels differ from scheme rules |
| [`vec_proxy.agecraft_interval`](../R/age-interval-class.R#L312) | vec_proxy | Expose endpoints plus label transport columns | vctrs proxy infrastructure | H structure; typed bounds required | Retain | Default restoration cannot align vectorized metadata |
| [`vec_proxy_equal.agecraft_interval`](../R/age-interval-class.R#L321) | vec_proxy_equal | Use bounds only, excluding names | vctrs equality and ordering | H within compatible domains | Retain | Labels could incorrectly change identity/order |
| [`vec_proxy_compare.agecraft_interval`](../R/age-interval-class.R#L327) | vec_proxy_compare | Use bounds only, excluding names | vctrs equality and ordering | H within compatible domains | Retain | Labels could incorrectly change identity/order |
| [`vec_ptype.agecraft_interval`](../R/age-interval-coerce.R#L17) | vec_ptype | Construct zero-length prototype retaining definition metadata | vctrs prototype lifecycle | H mechanism, concrete construction | Retain | Empty values may lose metadata; class extension needs review |
| [`vec_ptype_finalise.agecraft_interval`](../R/age-interval-coerce.R#L22) | vec_ptype_finalise | Construct zero-length prototype retaining definition metadata | vctrs prototype lifecycle | H mechanism, concrete construction | Retain | Empty values may lose metadata; class extension needs review |
| [`vec_ptype2.agecraft_interval.agecraft_interval`](../R/age-interval-coerce.R#L27) | vec_ptype2 | Negotiate compatible unit/definition prototype | vctrs double dispatch | A units / G definitions; policy H | Retain domain-specific negotiation | Silently mixing units or different category definitions |
| [`vec_cast.agecraft_interval.agecraft_interval`](../R/age-interval-coerce.R#L35) | vec_cast | Validate compatibility and rebuild target metadata | vctrs cast + package constructor | A/G; typed reconstruction H | Retain | Names, units and category mapping may be lost |
| [`vec_ptype2.agecraft_interval.double`](../R/age-interval-coerce.R#L43) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.double.agecraft_interval`](../R/age-interval-coerce.R#L48) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.agecraft_interval.ivs_iv`](../R/age-interval-coerce.R#L53) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.ivs_iv.agecraft_interval`](../R/age-interval-coerce.R#L58) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_cast.ivs_iv.agecraft_interval`](../R/age-interval-coerce.R#L64) | vec_cast | Explicitly erase age metadata to bare intervals | ivs::iv and endpoint extraction | A; cohort requires typed export | Retain | Numeric erasure intentionally loses semantics |
| [`vec_cast.agecraft_interval.ivs_iv`](../R/age-interval-coerce.R#L69) | vec_cast | Validate compatibility and rebuild target metadata | vctrs cast + package constructor | A/G; typed reconstruction H | Retain | Names, units and category mapping may be lost |
| [`as.integer.agecraft_interval`](../R/age-interval-coerce.R#L76) | as.integer | Truncate interval lower bounds | Base coercion | G codes / A bounds; not dates | Retain | Category codes or lower ages confused with original observations |
| [`as_age_interval.factor`](../R/age-interval-coerce.R#L178) | as_age_interval | Parse displayed labels via character coercion | Base factor + age parser | A; cohort parser separate | Retain | Labels lose original precision/definitions |
| [`as_age_interval.character`](../R/age-interval-coerce.R#L185) | as_age_interval | Parse completed-age labels, add exclusive upper boundary | stringr + validated constructor | A; no date reuse | Retain | Inclusive whole-age interpretation would change |
| [`as_age_interval.integer`](../R/age-interval-coerce.R#L262) | as_age_interval | Forward integer cuts as doubles | Numeric coercion | A; typed cuts idea H | Retain | Avoid implicit date-to-number coercion |
| [`as_age_interval.double`](../R/age-interval-coerce.R#L269) | as_age_interval | Consecutive cut pairs; empty allowed, singleton rejected | vctrs construction | A; typed cuts idea H | Retain | Explicit final boundary and Inf policy |
| [`as_age_interval.ivs_iv`](../R/age-interval-coerce.R#L299) | as_age_interval | Explicit bare-interval conversion through age constructor | ivs endpoints + vctrs cast | A; calendar input must reject | Retain | Class/metadata loss and wrong-domain conversion |
| [`as_age_interval.agecraft_interval`](../R/age-interval-coerce.R#L307) | as_age_interval | Rebuild symbols/names; reject unit reinterpretation | Validated constructor | A; reconstruction idea H | Retain | Unit metadata cannot relabel existing coordinates |
| [`has_overlaps.agecraft_interval`](../R/age-interval-overlaps.R#L31) | has_overlaps | Validate then assess overlap; schemes delegate | ivs alternatives; sorted R predicate | H; type-preserving adaptation | Retain; scheme may inherit later | Touching bounds, duplicates, missingness and exact gaps |
| [`format.agecraft_interval`](../R/age-interval-print.R#L8) | format | Render completed-age or fractional interval notation | Base + age_interval_to_char | A; dates need explicit formatter | Retain | Subtracting one from an end is not a generic calendar policy |
| [`print.agecraft_interval`](../R/age-interval-print.R#L13) | print | Render completed-age or fractional interval notation | Base + age_interval_to_char | A; dates need explicit formatter | Retain | Subtracting one from an end is not a generic calendar policy |
| [`as.character.agecraft_interval`](../R/age-interval-print.R#L106) | as.character | Render completed-age or fractional interval notation | Base + age_interval_to_char | A; dates need explicit formatter | Retain | Subtracting one from an end is not a generic calendar policy |
| [`as.factor.agecraft_interval`](../R/age-interval-print.R#L128) | as.factor | Build chronological levels from interval labels | Base factors + generics dispatch | G/H; age rendering for intervals | Retain | base coercers may bypass methods for existing factor subclasses |
| [`as.ordered.agecraft_interval`](../R/age-interval-print.R#L139) | as.ordered | Build chronological levels from interval labels | Base factors + generics dispatch | G/H; age rendering for intervals | Retain | base coercers may bypass methods for existing factor subclasses |
| [`summary.agecraft_interval`](../R/age-summaries.R#L98) | summary | Assess validated coverage and return inspection list | ivs coverage + base inspection | A extrema; H coverage | Retain age summary | Inferred span confused with declared population coverage |
| [`units.agecraft_interval`](../R/age-units.R#L49) | units | Inspect definition coordinate unit | base units + units symbolic construction | A; calendar precision needs separate policy | Retain concrete age method | Date precision misrepresented as duration unit |

### 5.2 Assignment methods

| Method / source | Generic | Current responsibility | Dependency support | Domain / cohort applicability | Disposition | Risk |
| --- | --- | --- | --- | --- | --- | --- |
| [`age_intervals.agecraft_group`](../R/age-accessors.R#L48) | age_intervals | Validate and extract/return definitions | S3 dispatch; no dependency scheme accessor | H; future typed accessor | Retain wrappers; scheme may inherit later | Wrong definition type or lost validation |
| [`[.agecraft_group`](../R/age-group.R#L123) | [ | Validate and slice assignments, preserving all definitions | Base factor slicing | G/H one-assignment vectors | Retain; C requires validation changes | Unused levels and names must survive; drop explicit |
| [`[[.agecraft_group`](../R/age-group.R#L133) | [[ | Validate and slice assignments, preserving all definitions | Base factor slicing | G/H one-assignment vectors | Retain; C requires validation changes | Unused levels and names must survive; drop explicit |
| [`droplevels.agecraft_group`](../R/age-group.R#L136) | droplevels | Drop unused levels and matching definitions together | Base droplevels | G/H; one-assignment contract | Retain | Level-to-interval alignment and missing categories |
| [`levels<-.agecraft_group`](../R/age-group.R#L149) | levels<- | Permit unique nonblank relabeling, reject merging/reordering | Base factor levels | G/H chronological assignment contract | Retain | Disconnected intervals cannot be merged into one level |
| [`as.factor.agecraft_group`](../R/age-group.R#L164) | as.factor | Drop definitions explicitly to ordinary factors | Base factors + generics dispatch | G/H; age rendering for intervals | Retain | base coercers may bypass methods for existing factor subclasses |
| [`as.ordered.agecraft_group`](../R/age-group.R#L172) | as.ordered | Drop definitions explicitly to ordinary factors | Base factors + generics dispatch | G/H; age rendering for intervals | Retain | base coercers may bypass methods for existing factor subclasses |
| [`rep.agecraft_group`](../R/age-group.R#L179) | rep | Repeat indices through validated slicing | Base rep | G/H | Retain | Metadata and observation names must remain aligned |
| [`[<-.agecraft_group`](../R/age-group.R#L186) | [<- | Replace using existing labels and compatible definitions | Base replacement + package validation | G/H mapping | Retain | Invalid edits, lost ancestry or unmapped codes |
| [`c.agecraft_group`](../R/age-group.R#L219) | c | Combine only matching category definitions | Base concatenation + age_group_common | G/H; domain-specific compatibility | Retain | Matching labels alone cannot establish compatibility |
| [`vec_proxy.agecraft_group`](../R/age-group.R#L237) | vec_proxy | Expose codes with names | vctrs proxy infrastructure | H structure; typed bounds required | Retain | Default restoration cannot align vectorized metadata |
| [`vec_restore.agecraft_group`](../R/age-group.R#L245) | vec_restore | Rebuild validated class and aligned names/definitions | vctrs proxy/restore | H mechanism; current constructor concrete | Retain specialized reconstruction | Hard-coded constructors can erase future subclasses |
| [`vec_ptype2.agecraft_group.agecraft_group`](../R/age-group.R#L254) | vec_ptype2 | Negotiate compatible unit/definition prototype | vctrs double dispatch | A units / G definitions; policy H | Retain domain-specific negotiation | Silently mixing units or different category definitions |
| [`vec_cast.agecraft_group.agecraft_group`](../R/age-group.R#L257) | vec_cast | Validate compatibility and rebuild target metadata | vctrs cast + package constructor | A/G; typed reconstruction H | Retain | Names, units and category mapping may be lost |
| [`[[<-.agecraft_group`](../R/age-group.R#L265) | [[<- | Replace using existing labels and compatible definitions | Base replacement + package validation | G/H mapping | Retain | Invalid edits, lost ancestry or unmapped codes |
| [`Ops.agecraft_group`](../R/age-group.R#L271) | Ops | Check definitions before factor operations | Base ordered-factor Ops | G/H within domain | Retain | Cross-domain or different definitions compared as same codes |
| [`vec_ptype2.agecraft_group.factor`](../R/age-group.R#L282) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.factor.agecraft_group`](../R/age-group.R#L287) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.agecraft_group.ordered`](../R/age-group.R#L289) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.ordered.agecraft_group`](../R/age-group.R#L291) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.agecraft_group.character`](../R/age-group.R#L293) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype2.character.agecraft_group`](../R/age-group.R#L295) | vec_ptype2 | Reject implicit mixing; reverse methods forward | vctrs incompatible-type mechanism | H rejection pattern; add explicit cross-domain cases later | Retain | Superclass fallback must not permit age/date mixing |
| [`vec_ptype_full.agecraft_group`](../R/age-group.R#L298) | vec_ptype_full | Report age-specific type and optional unit | vctrs type display | A/G display; analogous cohort method | Retain | Incorrect type labels or unit interpretation |
| [`vec_ptype_abbr.agecraft_group`](../R/age-group.R#L305) | vec_ptype_abbr | Report age-specific type and optional unit | vctrs type display | A/G display; analogous cohort method | Retain | Incorrect type labels or unit interpretation |
| [`print.agecraft_group`](../R/age-group.R#L312) | print | Validate and delegate factor labels/display, print definition unit | Base ordered-factor methods | G; common concept with domain display hook | Retain; consider C later | Validation or definition-unit header may disappear |
| [`reorder.agecraft_group`](../R/age-group.R#L322) | reorder | Reject level reordering of chronological assignments | stats factor operations | G/H contract; generation labels are not semantic rank | Retain | Order change invalidates chronological mapping |
| [`relevel.agecraft_group`](../R/age-group.R#L328) | relevel | Reject level reordering of chronological assignments | stats factor operations | G/H contract; generation labels are not semantic rank | Retain | Order change invalidates chronological mapping |
| [`as.character.agecraft_group`](../R/age-group.R#L336) | as.character | Validate and delegate factor labels/display, print definition unit | Base ordered-factor methods | G; common concept with domain display hook | Retain; consider C later | Validation or definition-unit header may disappear |
| [`as.integer.agecraft_group`](../R/age-group.R#L342) | as.integer | Extract category codes | Base coercion | G codes / A bounds; not dates | Retain | Category codes or lower ages confused with original observations |
| [`format.agecraft_group`](../R/age-group.R#L348) | format | Validate and delegate factor labels/display, print definition unit | Base ordered-factor methods | G; common concept with domain display hook | Retain; consider C later | Validation or definition-unit header may disappear |
| [`vec_ptype.agecraft_group`](../R/age-group.R#L354) | vec_ptype | Construct zero-length prototype retaining definition metadata | vctrs prototype lifecycle | H mechanism, concrete construction | Retain | Empty values may lose metadata; class extension needs review |
| [`units.agecraft_group`](../R/age-units.R#L55) | units | Inspect definition coordinate unit | base units + units symbolic construction | A; calendar precision needs separate policy | Retain concrete age method | Date precision misrepresented as duration unit |

### 5.3 Scheme methods

| Method / source | Generic | Current responsibility | Dependency support | Domain / cohort applicability | Disposition | Risk |
| --- | --- | --- | --- | --- | --- | --- |
| [`age_intervals.agecraft_scheme`](../R/age-accessors.R#L56) | age_intervals | Validate and extract/return definitions | S3 dispatch; no dependency scheme accessor | H; future typed accessor | Retain wrappers; scheme may inherit later | Wrong definition type or lost validation |
| [`has_overlaps.agecraft_scheme`](../R/age-interval-overlaps.R#L39) | has_overlaps | Validate then assess overlap; schemes delegate | ivs alternatives; sorted R predicate | H; type-preserving adaptation | Retain; scheme may inherit later | Touching bounds, duplicates, missingness and exact gaps |
| [`toBibtex.agecraft_scheme`](../R/age-scheme-bibtex.R#L28) | toBibtex | Export recorded identity/source and derivative attribution | utils bibentry/toBibtex | S/H; no coordinate computation | Generalize later | Citation must not invent authority, authors or dates |
| [`format.agecraft_scheme`](../R/age-scheme-format.R#L19) | format | Validate and display documented scheme identity/coverage context | Base formatting/printing | S; shared layout with domain hooks | Generalize later; retain concrete display | Age unit/title assumptions and output compatibility |
| [`print.agecraft_scheme`](../R/age-scheme-methods.R#L42) | print | Validate and display documented scheme identity/coverage context | Base formatting/printing | S; shared layout with domain hooks | Generalize later; retain concrete display | Age unit/title assumptions and output compatibility |
| [`summary.agecraft_scheme`](../R/age-scheme-methods.R#L57) | summary | Assess validated coverage and return inspection list | ivs coverage + base inspection | S/H | Generalize scheme assessment later | Inferred span confused with declared population coverage |
| [`as.data.frame.agecraft_scheme`](../R/age-scheme-methods.R#L94) | as.data.frame | Export six group columns plus scheme_metadata attribute | Base data frame | S/H layout; typed endpoints/unit column need hooks | Generalize later | Table is inspection, not automatic round-trip reconstruction |
| [`$<-.agecraft_scheme`](../R/age-scheme-replace.R#L55) | $<- | Validate allowed field edits through atomic provenance transaction | Base replacement + package validation | S/H transaction | Generalize scheme transaction later | Invalid edits, lost ancestry or unmapped codes |
| [`[[<-.agecraft_scheme`](../R/age-scheme-replace.R#L63) | [[<- | Validate allowed field edits through atomic provenance transaction | Base replacement + package validation | S/H transaction | Generalize scheme transaction later | Invalid edits, lost ancestry or unmapped codes |
| [`[<-.agecraft_scheme`](../R/age-scheme-replace.R#L82) | [<- | Validate allowed field edits through atomic provenance transaction | Base replacement + package validation | S/H transaction | Generalize scheme transaction later | Invalid edits, lost ancestry or unmapped codes |
| [`units.agecraft_scheme`](../R/age-units.R#L61) | units | Inspect definition coordinate unit | base units + units symbolic construction | A; calendar precision needs separate policy | Retain concrete age method | Date precision misrepresented as duration unit |

### 5.4 Bare-ivs compatibility methods

| Method / source | Generic | Current responsibility | Dependency support | Domain / cohort applicability | Disposition | Risk |
| --- | --- | --- | --- | --- | --- | --- |
| [`summary.ivs_iv`](../R/utils.r#L23) | summary | Combine extrema and unique count in one vector | ivs extrema/unique + base concatenation | Endpoint-type dependent; Date count is coerced to Date | Investigate separately; specialize cohort summary | Unique_n becomes a calendar string for Date endpoints |
| [`as.character.ivs_iv`](../R/utils.r#L39) | as | Render bare endpoints in right-open notation | ivs endpoint extraction + base formatting | H; Date rendering verified | Retain compatibility; explicit cohort methods still needed | Global bare-ivs dispatch and missing-value conventions |

### 5.5 Inherited methods and duplication assessment

Interval slicing, repetition, concatenation, sorting, uniqueness, record sizing and comparison are largely inherited from ivs/vctrs and work through the package's proxies, restoration and type checks. Their ownership remains external; adding copies of all these methods would duplicate infrastructure. Group names and levels partly use base factor behavior, with explicit guards and reconstruction where definitions matter. Group `summary()` is inherited factor summary, not a custom provenance or membership summary. Scheme `$` and `[[` inspection use list extraction; there are no scheme cast/common-type/interval-algebra methods.

The package methods are generally adapters, not competing vector/interval implementations. In particular, `vec_restore` and `iv_restore` are **not redundant**: the former transports per-element names through proxy operations, while the latter deliberately drops labels on changed coverage. Rejecting bare intervals and numeric common types adds safety beyond a dependency fallback. Explicit factor coercion methods make metadata loss intentional. Formatting and summary specializations add domain interpretation.

The existing bare-ivs registrations need separate consideration ([utils](../R/utils.r)). `as.character.ivs_iv()` formats extracted endpoints in right-open notation and successfully rendered Date endpoints in a runtime probe. `summary.ivs_iv()` concatenates typed extrema with a numeric count: for one Date interval `[1990-01-01,2000-01-01)`, its `Unique_n` became the string `"1970-01-02"` instead of count 1. This is a verified mixed-type summary defect, not a reason to remove both compatibility methods. A cohort must have its own typed summary. Address the bare-Date summary separately with a compatibility decision on its return representation; leave the production method unchanged in this investigation.

## 6. Constructor and validation audit

| Entry / helper | Current separation | Recommended boundary |
| --- | --- | --- |
| `age_interval()` | Paired bounds or validated explicit cuts; calls internal constructor | Retain age-only input handling |
| `new_age_interval()` | Casts doubles, recycles end, validates symbols/unit/bounds/missingness, then calls minimal `ivs::new_iv()` | Do not reuse for Date; it is validated construction, not an unchecked allocator |
| `validate_age_interval()` | Checks actual class/record layout, plain double fields and group names; reuses constructor validation without repairing object | Keep strict stored-object checks, separate from user coercion |
| `as_age_interval.*()` | Converts user formats, parses completed-age labels, negotiates metadata | Keep age grammar and cut rules separate from cohort date input |
| `age_scheme()` | Builds complete fixed-field list, assesses once, stores calculated completeness, then warns | Preserve construction versus diagnostic separation |
| `age_scheme_assess()` | Mixes schema, ancestry, text, verification, interval type, age unit, labels, numeric domain, coverage and policy validation | Best seam for shared schema/metadata checks plus specialized coordinate validation; do not simply rename wholesale |
| `age_scheme_coverage()` | Uses endpoints, optimized overlap predicate and ivs span/set difference | Strong shared algorithm candidate once type preservation and bounds are validated |
| `age_scheme_update()` | Validates original, makes candidate, identifies substantive/source edits, tracks ancestry, assesses completed candidate and warns | Strong common scheme transaction; definition fingerprint must dispatch by domain |
| `age_group()` / `validate_age_group()` | Validates definitions, labels, chronology and membership codes; validator demands exact class vector | C requires explicit constructor/validator redesign; generic label/code checks can still be private helpers |
| `new_age_group()` | Compact integer factor allocation with concrete class; called by validated workflows and fused path | Retain fast internal route; do not add repeated observation-scale validation for uniformity |

Current checks combine base predicates, vctrs casts and checkmate; they do not already delegate all validation to checkmate. Follow the established [coding guidelines](coding_guidelines.md) and [diagnostics](../R/diagnostics.R): use checkmate where appropriate, preserve structured cli conditions and existing warning timing. Do not rewrite validation wholesale to satisfy architectural symmetry.

A future shared scheme assessment can proceed through: common schema/identity/ancestry checks; concrete interval and coordinate checks; shared label/policy checks; typed coverage assessment; consistency checks for stored calculated fields. Existing `validate_age_scheme()` must remain age-specific. Moving generic inspection or replacement to a superclass requires a private dispatch boundary for concrete validation; a common method must not call the age-only validator on a cohort scheme.

## 7. Computational audit

| Routine / source | Current computation and dependency relationship | Cohort relevance / recommendation |
| --- | --- | --- |
| `age_interval_has_overlaps()` in [overlaps](../R/age-interval-overlaps.R) | Sort starts; compare to cumulative maximum prior ends; exact `<`, ignores missing intervals; no pair table | Order/endpoint algorithm is general, current `cummax` path needs typed Date investigation; share only after typed tests. Retain optimized age worker |
| `age_scheme_coverage()` in [validation](../R/age-scheme-validation.R) | Rebuild bare typed intervals, infer span, subtract coverage from domain with ivs | Already mostly domain-independent; Date `c()` and reconstruction must retain Date; empty schemes excluded by validator |
| `age_interval_locations()` in [classification helpers](../R/age-interval-classify.R) | Disjoint points: sorted `findInterval`, exclusive-end check, original index map. Otherwise ivs between/within matching | Share algorithm shape; current point branch calls `as.numeric`, so validate domain first and adapt typed routing. Do not feed Date into current age classifier |
| `age_match_indices()` | Resolve multiple locations or raise counted error; first/last in haystack order | Index computation reusable, diagnostics presently age-specific; preserve sorted versus original order distinction |
| `age_interval_labels()` | Names override age formatting; reject label collisions between distinct intervals | Generic label uniqueness useful; default formatter remains domain-specific |
| `age_align_units()`, `age_convert_values()`, `age_classification_domain()` | Explicit unit direction, approximation safeguards, zero-offset dependency scale optimization | Age-specific; calendar dates must not be scaled into age coordinates. Keep separate from shared coverage/matching |
| `compare_age_intervals()` in [comparison](../R/age-interval-compare.R) | Delegates coverage algebra to ivs; pairwise crosswalk/membership/order/gap formulas allocate n×m rows | Typed overlap/containment formulas potentially shared; age-gap output and width units domain-specific. Do not infer aggregate count allocation |
| `age_group_common()` / `age_scheme_definition()` | Exact label/order/bounds/unit comparison; latter uses `as.double(domain)` | General compatibility/fingerprint idea reusable; numeric fingerprint must not erase Date type or coordinate identity |
| `calendar_age_r()`, `calc_year()`, `calc_month()`, `as_civil_date()` in [age calculation](../R/Age_calculation.r) | Calendar anniversaries, birth-zone civil dates, elapsed alternatives and native fallback | Remain age calculations. Cohort classification from a birth date does not calculate age |
| `anniversary()`, `supports_day_count()`, `calendar_age_value()`, `calendar_age_cpp()` in [native source](../src/calendar-age.cpp) | RcppDate calendar calculations and supported integral day range; shared scalar year/month logic | Age-specific. Numeric Date storage at a validated native boundary is acceptable, not permission to mix domains |
| `calendar_classify_cpp()` and `age_try_calendar_classification()` in [date classifier](../R/categorize-age-from-dates.R) | Fuses calendar age computation and disjoint binary search; fallback for overlaps, unsupported dates and diagnostics | Retain unchanged. It classifies **age at a reference date**, not birth cohorts. No new native engine justified |
| [RcppExports.R](../R/RcppExports.R), [RcppExports.cpp](../src/RcppExports.cpp) | Generated bridges for two native entry points | No independent semantics to generalize or edit |

The sorted overlap/disjoint point paths avoid unnecessary membership enumeration, while all-membership output inherently scales with matches. They partly overlap dependency capabilities but have package-specific performance and diagnostic reasons. The repository's [performance report](../benchmarks/reports/performance_summary.md), [fused results](../benchmarks/reports/fused_engine_results.md) and [unit conversion results](../benchmarks/reports/unit_conversion_results.md) document paired gains: about 2.16× for million-row date classification and about 75× for million-row mixed-unit classification on that host. These are **prior measured results**, not benchmarks rerun in this review. They justify preservation, not assumptions that a new superclass has zero cost. The Boolean overlap algorithm has independent oracle tests, but this review does not claim a new standalone timing comparison against ivs.

## 8. Type compatibility, restoration and serialization

| Operation | Verified current behavior / source evidence | Consequence for B or C |
| --- | --- | --- |
| Interval subsetting/sorting | vctrs proxy transports names; restore reconstructs unit and symbols | Keep concrete interval class; no new interval parent needed |
| Interval concatenation/common type | Matching normalized units required; conflicting cosmetics canonicalized; NA names may normalize to blank | Shared code must not weaken metadata checks or combine age and calendar domains |
| Interval casts | Age-to-bare ivs loses metadata explicitly; bare-to-age uses validated double casting | Tested Date-backed ivs conversion to age errors rather than silently erasing Date |
| Interval set operations | ivs machinery calls `iv_restore` on target; age reconstruction drops labels | A scheme must not inherit ivs restoration or transfer source identity through set operations |
| Group slice/repeat/drop | Preserve mapping; explicit droplevels removes levels and definitions together | C must preserve old and new class vectors through all construction paths |
| Group common type/cast/combination | Exact ordered definitions, labels and units; ordinary factor/character mixing rejected | A shared parent is not evidence that different domains have a common type |
| Group restoration | Rebuilds `agecraft_group` explicitly; validates exact three-class vector | Appending a group parent alone fails validation; moving a method alone does not preserve subclasses |
| Scheme field subset | Base `[` returns plain list; replacement validates full candidate atomically | Do not reinterpret field slicing as category slicing or vectorization |
| Scheme replacement | Copies `class(x)` back after candidate assessment; ancestry protected | B is storage-compatible in principle, but needs typed assessment/fingerprint hooks |
| Scheme vctrs operations | No proxy, cast, common-type or restoration contract; scalar object rejected as vector | Preserve scalar behavior; store schemes in list columns if needed rather than add vctrs inheritance |
| Serialization | Fresh interval, group and scheme each survive serialize/unserialize identically | Parent addition changes new serialized class vectors; retain concrete entry points for old ones |
| Legacy schemes | Fixed schema accepts absence of derived_from and unknown completeness; assessment calculates without mutation | Shared code must keep this reader behavior; no invented ancestry or silent class upgrade |
| Table interoperability | Supported vctrs/dplyr binding checks metadata; base/data.table factor reconstruction can strip it | A superclass cannot repair third-party reconstruction; retain documented limits |

The runtime probe also confirmed that `as_age_interval(ivs::iv(Date, Date))` fails with a Date-to-double casting error. Public `categorize_age()` and `classify_age_scheme()` explicitly reject Date/POSIXt point observations. This provides useful existing protection, but unclassed epoch numbers cannot be recognized as dates after their type was removed by a caller. Future cohort constructors and casts must validate before numerical extraction and reject foreign age classes explicitly.

A scheme parent placed **after** `agecraft_scheme` preserves existing first-choice S3 methods. If methods move to the parent, old saved objects lack that parent and require retained concrete forwarding methods or an explicit reconstruction path. New objects read by an old package will dispatch first to the recognized concrete class where available; that does not guarantee exact-class checks, downstream method behavior, or reverse compatibility for new cohort objects. Do not claim migration is free simply because storage is unchanged.

An especially important C risk is `NextMethod()` in factor methods: any new method inserted between `agecraft_group` and `ordered` changes the chain. vctrs double dispatch is a separate mechanism; adding an S3 parent does not define mixed age/cohort common types. Test each dispatch path rather than assuming ordinary inheritance solves it.

## 9. Architectural alternatives

| Criterion | A: independent classes/shared helpers | B: shared scheme parent | C: shared scheme and assignment parents |
| --- | --- | --- | --- |
| Conceptual clarity | Clear separate domains; scheme concept expressed through helpers | Strong explicit documented-scheme contract, composition retained | Clear only if group parent means one ordered assignment, not every result |
| Implementation complexity | Lowest initial work; explicit domain wrappers | Moderate: shared assessment, editing and inspection need typed hooks | Highest: B plus exact-class validators, factor dispatch and constructors |
| Maintainability | Shared private algorithms easy to evolve; duplicate dispatch wrappers | Central scheme invariants and provenance transactions | Central assignment invariants possible, but more extension surface |
| Method duplication | Concrete wrappers repeated; computation can still be shared | Reduce scheme metadata/edit/inspection duplication | Additionally reduce assignment mapping methods once second implementation exists |
| Extensibility | New families implement explicit adapters | Natural source-aware scheme polymorphism | Useful for factor-like results; multi-membership table still separate |
| Type safety | Explicit domain gates; no implied common types | Safe if shared metadata logic delegates coordinate validation | Extra risk from factor coercion and cross-domain Ops/common-type fallback |
| Dependency compatibility | Existing mechanisms retained | Schemes remain scalar; intervals retain ivs/vctrs contracts | Requires careful base factor and vctrs integration; groups remain ordered factors |
| Performance | Existing algorithms untouched; future duplicate wrappers cheap | Metadata-scale overhead likely small, but must measure | Risk of extra validation in observation-scale paths and fused construction |
| Tests | Two concrete families plus shared helper contracts | A plus parent dispatch, typed domain hooks, old-object readers | B plus factor lifecycle, mixed-domain negotiation, class reconstruction |
| Public API stability | No present class-vector change | New parent is observable even with unchanged exported signatures | Two observable class-vector changes; exact current group validator incompatible |
| Serialization | Current readers unchanged; future classes additive | Old concrete tags require retained methods; new tags recorded | Same plus factor definition/level metadata and nested cohort intervals |
| Future migration cost | More work when common behavior becomes clear | Lower scheme duplication with one bounded migration | Could lower group duplication, or lock in wrong result abstraction |

**Assessment:** B has meaningful agecraft-specific shared properties and behavior already demonstrated in one implemented scheme family. C has a plausible structural contract, but no demonstrated need to share all its methods yet; most factor machinery already comes from base/vctrs. A remains a sound release fallback and a useful implementation technique even when B is adopted. Inheritance and shared helpers are complementary, not mutually exclusive.

### 9.1 Exact and overlapping birth-cohort cases

The examples below are invented test scenarios, not authoritative generational definitions.

| Case | Calendar definitions | Required behavior | Architectural consequence |
| --- | --- | --- | --- |
| Exact bands | `[2000-01-01,2005-01-01)`, `[2005-01-01,2010-01-01)` | Jan 1, 2005 belongs only to second band; complete/disjoint on the explicit combined domain | Same coverage/partition contract as age, with Date validation |
| Overlapping generation labels | A `[1980-01-01,1997-01-01)`, B `[1995-01-01,2011-01-01)` | Jan 1, 1996 has two memberships; one-result interface errors unless selection is explicit | Shared scheme works; all-membership table needed independently of group inheritance |
| Equal bounds, distinct source labels | Two categories with identical Date endpoints | Both original labels/indices remain in all-membership output; partition policy rejects overlap | Do not deduplicate category identity using interval equality alone |
| Coverage gap | Two bands omit one or more days inside explicit domain | Incomplete even if intervals individually valid; missing observations remain distinct from gap observations | Coverage and input missingness remain independent |
| Different sources/editions | Source A and source B disagree on boundaries | Preserve definitions and provenance separately | Prefer separate source schemes; combining is a documented local derivative, not automatic authority |

Chronological ordering of cohort intervals is a useful technical ordering for assignments, not a sociological ranking of generations. Label conventions cannot determine exact dates without source and edition. Interpreting a year label as Jan 1 through the next Jan 1 is a proposed input policy to specify later, not an implemented conversion.

## 10. Recommended future hierarchy

**Proposed B, preserving every existing concrete identifier:**

| Role | Age | Cohort | Shared parent / foundation |
| --- | --- | --- | --- |
| Value | `agecraft_age` | Base `Date` | No new common value parent |
| Interval | `agecraft_interval` | `agecraft_birth_cohort` | Each directly extends `ivs_iv`, `vctrs_rcrd`, `vctrs_vctr` |
| Scheme | `agecraft_scheme` | `agecraft_cohort_scheme` | `agecraft_interval_scheme` (provisional name); each contains its own interval type |
| Single assignment | `agecraft_group` | `agecraft_cohort_group` | Independent ordered-factor subclasses initially |
| All memberships | Existing long table | Corresponding typed long table | No new formal result class required by this audit |

For B, a new age scheme would have `c("agecraft_scheme", "agecraft_interval_scheme")`; it would remain the same scalar list representation. The cohort scheme would have its own concrete class first. This is a proposed class vector only: nothing in this branch constructs it. No generic `agecraft_interval` superclass can be added under that name because it already names the concrete age interval class.

If C is justified later, single-assignment vectors could use `c("agecraft_group", "agecraft_interval_group", "ordered", "factor")` and the analogous cohort vector. That requires replacing exact class assumptions and teaching reconstruction the intended concrete type. Keep the parent outside all-membership tables unless a separate result contract is justified.

## 11. Proposed superclass contracts

### 11.1 Scheme parent: justified conceptual contract

A documented interval scheme is a scalar value object containing a finite, nonempty collection of valid, present interval definitions in one coordinate domain, unique category labels, identity/source metadata and a validation policy. Its intervals need not be disjoint or complete. The parent does not itself inherit from ivs or vctrs and supplies no interval arithmetic.

| Term | Contract preserving current behavior |
| --- | --- |
| Coordinate domain | The kind of values being classified: elapsed age with a unit, or calendar birth dates. This is distinct from the stored `domain` coverage range; do not repurpose that field as a type tag |
| Effective domain | One right-open coverage range `[d0,d1)` of the same coordinate type as the interval bounds; stored NULL means infer enclosing span on assessment/edit |
| Coverage | Union of category intervals, independently of labels, duplicates and membership counts |
| Overlap | At least one shared coordinate value; touching exclusive/inclusive boundaries do not overlap; duplicates and nesting do |
| Gap | Effective domain minus coverage; represented by typed bare ivs intervals |
| Completeness | No gaps within effective domain; does not promise coverage outside inferred span, source authority or single membership |
| Partition | Derived mathematical property: disjoint and complete relative to effective domain. Existing `type = "partition"` enforces only nonoverlap; preserve that public policy distinction |
| Valid classification scheme | Valid scalar schema, identity/provenance shape, typed intervals, labels and domain containment, consistency of calculated coverage and policy. A valid classification may overlap or be incomplete |

Shared behavior should include schema/metadata validation, validated metadata edits and first-ancestor tracking, coverage assessment, definition extraction, and common source/coverage inspection. Concrete subclasses must validate coordinate type, interval class and domain boundaries; supply definition fingerprints and formatting; and govern classification input/coercion. Shared helper calls are preferable to adding a public generic for every private step.

Keep all existing fields and their meanings; no mandatory `description`, calendar precision, domain-type field, source history or new version field is needed for the parent. If a future cohort requires precision metadata, establish that requirement with its concrete constructor; do not make it a speculative age-scheme field. A domain discriminator can initially come from validated concrete class/method dispatch rather than duplicate stored metadata.

Existing empty/missing policies remain: interval vectors may be empty or missing; assignment vectors may have no observations/levels; schemes reject empty or missing definitions. Age upper `Inf` remains supported. Future unbounded Date endpoints, fractional Date values, historical ranges and precision rules require their own explicit decision and dependency tests. Do not inherit age's nonnegative epoch constraint or silently use numeric infinities as dates without a contract.

Classification can share matching/index assembly after concrete input validation. `categorize_age()` is an ordinary function, not a generic. The parent does not authorize changing it into a generic or letting it accept birth dates. A future common classification generic may be considered with the cohort API; current age-only functions remain compatible wrappers if one is approved.

### 11.2 Assignment parent: plausible but deferred contract

A potential `agecraft_interval_group` is one integer category code or NA per observation, ordered levels with one present interval per level, and names independent of labels. Slicing preserves unused levels; droplevels removes matching definitions; combining requires identical definitions and coordinate domain; relabeling cannot merge or reorder categories. Reconstruction must preserve concrete class and mapping.

This is meaningful shared structure beyond helper organization, but excludes original observations, provenance storage, automatic cross-domain coercion and multiple memberships per element. It also must not require the age-specific legacy observation-unit attribute. Date-based generation assignments may satisfy it; that needs a second implementation to establish. Do not add C merely because both current and planned results have readable labels.

## 12. Changes before the initial CRAN release

| Priority | Recommendation | Compatibility / acceptance requirement |
| --- | --- | --- |
| Required | Freeze and document the current concrete names, representations, partition-policy distinction, coverage inference and separate membership cardinalities | Preserve existing behavior; source/help/tests already largely establish these contracts. No class rename or new field is required by this review |
| Required | Ensure any approved superclass migration retains old concrete methods and a deliberate serialized-object policy | Relevant only if B/C is implemented; do not ship half a migration or assume unchanged storage guarantees dispatch |
| Beneficial | Implement B in a bounded follow-up with genuine shared metadata/edit/coverage behavior and concrete typed validation hooks | Separate approval; unchanged constructor signatures/storage/algorithms, regression suite and dispatch/serialization probes; exact-class change documented |
| Beneficial | Isolate common scheme schema/metadata checks from age-coordinate checks where needed for B | No broad constructor rewrite; reusable private contracts can be established even if B is deferred |
| Beneficial | Add reusable contract test helpers for existing coverage, edits and definition compatibility | Run first against age; later supply Date fixtures through the second family |
| Beneficial | Resolve bare-Date ivs summary count coercion in a separate focused fix, with explicit return-type compatibility review | Existing age interval summary is already specialized; add a Date-backed bare-ivs regression case, without weakening current age tests |
| Beneficial | Correct stale developer descriptions of class names and the generic status of categorization in a separate focused documentation pass | Keep historical reports marked historical; no roxygen regeneration needed for this review document |

**Timing judgment:** Before release is the cheaper time for an observable scheme parent addition, because new objects can start with a stable class vector before downstream methods and archives proliferate. B can retain the composed list and concrete first class. However, no present source inconsistency requires a superclass, and one concrete family cannot prove cohort-specific semantics. Adopt B before release only with real shared behavior and the tests above; otherwise A is preferable to a speculative marker. C adds substantially more migration work at precisely the ordered-factor boundary and should wait.

## 13. Defer and do not recommend

**Defer until the cohort release:** Birth-cohort constructors, Date validation/formatting, precision and unbounded-date policy, cohort schemes and registry, point/interval date membership, explicit all-membership output, and possible common classification dispatch. Reevaluate C when a concrete cohort factor exists. Evaluate named generations as source/edition-specific definitions and epidemiological/historical bands as user-defined schemes using the same contracts. Age-period-cohort utilities remain separate future analytical work.

Conversions between age bands and birth dates must require an explicit reference date and a separate calendar/boundary/leap-day/precision specification. Inverting an age interval is not generally just subtracting its endpoints from a date: decreasing mappings alter inclusion, fractional anniversaries complicate boundaries, and interval-valued observations may imply uncertainty. Do not promise a lossless inverse from stored numeric ages alone.

**Not recommended:** An additional common interval superclass; scheme inheritance from intervals; a scheme vctrs representation rewrite; forced universal assignment classes for long membership tables; mandatory source/provenance attributes on every assignment; speculative metadata fields; replacing optimized algorithms with dependency calls solely for symmetry; new C++ cohort kernels; S7 migration; placeholder public APIs; new bare-ivs methods; general-purpose interval-package expansion; silent age/date numerical coercion.

## 14. Risks, unresolved questions and investigation limits

1. **Name collisions and historical documents:** Preserve current class identifiers. Provisional parent/cohort suffixes need a deliberate naming decision before implementation; no extra age-specific aliases are necessary.
2. **Calendar precision and bounds:** Decide whether Date endpoints must be whole days, whether year/month inputs are conveniences expanded to day boundaries, and how unknown/unbounded dates work. This does not block the current source audit or require an age API change.
3. **Result cardinality:** Maintain the existing distinction between one assignment and all memberships. Generation source disagreements should ordinarily be separate documented schemes; intentional combined overlaps must retain original indices and derivative attribution.
4. **Parent migration:** B must preserve old readers and concrete dispatch; C must additionally address exact-class validation, constructors and NextMethod chains. Neither has been implemented or proven by this document.
5. **Metadata restoration:** The package preserves its specified metadata, not arbitrary attributes added by users. Do not promise arbitrary attribute retention or provenance reconstruction from exported tables.
6. **Dependency versions:** Local versions were inspected; web vctrs references reported 0.7.3 while local vctrs was 0.7.4. Installed behavior anchors the audit. This review did not repeat a minimum-version/CRAN matrix or fetch newer package sources.
7. **Graph coverage:** The existing graph project is `home-russ-R-Projects-agecraft`. Graph search found modules/documentation but did not provide useful R function definitions for this audit. Graph-augmented search was used to find source files, then direct source inspection and runtime probes supplied missing detail. No repository reindex or graph artifact change was needed.
8. **No performance proof for abstractions:** Prior benchmark evidence supports preserving existing implementations. No superclass or cohort benchmark was run; estimated dispatch/validation cost is a proposal to measure.
9. **Documentation versus implementation:** The public API policy contains historical sections superseded by later decisions; source and current tests resolve current names, explicit cuts and ordinary categorization. This review does not edit those historical records or certify any external generational source.

No further maintainer answer is required to complete this review. Implementation approval should choose B now versus A until the cohort release, confirm the parent name, and accept the concrete migration/test plan. Calendar input and cohort APIs can be decided with the subsequent feature design.

## 15. Proposed implementation sequence

1. Review and accept or revise this recommendation; explicitly decide whether B belongs in the initial release. Keep this investigation branch separate from production work.
2. In an approved implementation branch, capture pre-change public objects, methods, class vectors, classification outputs and serialized fixtures. Define expected deliberate differences before updating release fixtures.
3. Separate scheme metadata/schema assessment from age interval/unit/domain checks. Preserve exact source-edit ancestry, warning timing, legacy schemas and coverage calculations; keep algorithms unchanged.
4. If B is approved, add the concrete-first parent vector and actual common scheme behavior through typed internal hooks. Retain existing age constructor, validator and concrete methods for old objects. Do not add cohort placeholders.
5. Run focused then complete behavioral/API tests and package checks, plus bounded benchmarks of scheme construction/inspection and large classification workloads. Review any class/registration fixture changes explicitly.
6. Release the age-focused package when its own checks pass. If B was deferred, document that current concrete methods remain supported and follow the same migration safeguards later.
7. With the cohort release, implement typed Date intervals first; reuse ivs, verify formatting/restoration and cross-domain rejection. Add cohort schemes and both disjoint and overlapping membership tests.
8. Add cohort single-assignment factors; use that evidence to reassess C independently of B. Add the group parent only if inherited mapping behavior and reduced maintenance justify its migration cost.
9. Design any age/cohort conversion and analytical utilities separately, with explicit reference dates and calendar policies.

## 16. Testing strategy and validation record

### 16.1 Existing evidence and future contracts

| Area | Existing evidence inspected | Additional acceptance tests for architectural work |
| --- | --- | --- |
| Public API / names | `test-release-api.R`, `test-s3-class-prefix.R`, [policy](API_POLICY.md) | Compare exports/signatures; approve parent-vector changes explicitly; prove old concrete dispatch still works |
| Interval invariants / vector metadata | `test-age-interval-contract.R`, `test-vector-metadata.R`, `test-named-groups.R`, `test-age-scheme-structure.R` | Reusable typed fixture contract; Date endpoints never silently become age doubles |
| Schemes / coverage | `test-age-scheme-class.R`, `test-age-scheme-coverage.R`, `test-age-scheme-inferred-domain.R`, `test-age-scheme-duplicates.R` | All four overlap/completeness combinations; equal-bound distinct labels; exact day gaps/touching boundaries |
| Metadata edits / ancestry | `test-age-scheme-provenance.R`, `test-scheme-warnings.R`, `test-age-scheme-inspection.R` | Old schema and parent-tagged objects; atomic invalid edits; unchanged cosmetics; domain-sensitive definition fingerprints |
| Assignment lifecycle | `test-age-group.R`, `test-age-group-migration.R`, `test-age-accessors.R`, `test-age-unit-accessors.R` | If C: slice/rep/drop/replace/concatenate/cast/prototype round trips preserve concrete class, levels and definitions; NextMethod dispatch remains correct |
| Matching and diagnostics | `test-classification-fast-path.R`, `test-classification-diagnostics.R`, `test-age-scheme-classify.R` | Typed point/interval membership oracle; first/last sorted order versus original all-match indices; missing/unmatched separate; empty observations preserve output schema |
| Calendar/fused performance | `test-fused-calendar-classification.R`, `test-categorize-dates.R`, `test-unit-conversion-performance.R`, benchmark runner/reports | No regression of full object outputs, warnings, native fallback or timing/allocation; do not replace accepted algorithms for uniformity |
| Serialization / interoperability | Existing provenance and migration tests; scoped table contracts | Serialize/read old and new scheme/group objects; nested interval metadata; vctrs/dplyr supported workflows; documented base/data.table losses remain explicit |
| Domain rejection | Current Date/POSIXt point rejection; Date-backed ivs-to-age cast probe | Bidirectional age/cohort common-type, cast, comparison, matching and combining rejection; reference-date conversions only through approved explicit API |

Reusable behavioral contracts should accept fixture constructors and type-aware assertions rather than coerce all endpoints to numeric. Common cases include lower inclusion/upper exclusion, duplicate categories, gaps, nesting, zero observations, missing points, missing definitions rejected by schemes, complete versus incomplete explicit/inferred domains, and immutable originals on failed edits. Age-only cases (nonnegative years, month/year approximation, upper Inf) stay in age tests; date-only precision, historical dates and calendar-open-end rules stay in cohort tests. Do not weaken current tests merely to make an unintended migration pass.

### 16.2 What this investigation actually ran

- Read source, registered methods, relevant test cases, primary class vignettes, architecture/policy/status documents and prior benchmark reports.
- Loaded the current development package and inspected actual class vectors, scheme fields and installed dependency implementations/help.
- Verified identical serialize/unserialize round trips for fresh interval, group and scheme objects; verified scalar scheme rejection by `vec_ptype`, ordinary field subsetting to list, and rejection of Date-backed ivs conversion to age intervals.
- Ran the existing full development test suite with `Rscript -e 'devtools::test(reporter="summary")'`: completed successfully (exit 0), no failures or warnings reported, one optional installed-mudnester catalogue test skipped because mudnester is not installed. Log: `/tmp/agecraft-birth-cohort-review-tests.log`. Assertion counts from prior reports are not presented as a fresh count.
- Probed the existing bare-ivs methods on Date endpoints: character formatting succeeded; summary coerced `Unique_n = 1` into the calendar string `"1970-01-02"`. This finding is documented without changing the method.
- Validated document links, method inventory coverage and whitespace; no roxygen regeneration, vignette rebuild, package check, new performance benchmark or cross-platform CI run is needed to validate this developer-document-only commit. Future implementation requires the broader checks above.

This review changes only this Markdown document. No production code, tests, APIs, class vectors, dependencies or algorithms were modified; the investigation branch is committed without merging or pushing.
