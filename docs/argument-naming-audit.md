# Argument-naming audit

Reviewed 2026-12-27 on `main`, starting from development version `0.1.0.9018`.

## Scope and evidence

Inventory: **254 source-owned function bindings**: 30 exported functions, 132
registered method implementations, and 92 internal helpers. Each appears below.
This includes generated Rcpp wrappers and helper closures created by factories;
aliases sharing one implementation are listed separately. Imported functions are
excluded. The graph supplied code discovery; a live namespace and parsed source
assignment inventory supplied current signatures, including unregistered private
generics. Public implementations and all age constructor methods were inspected.
Internal helpers were reviewed for argument roles and forwarding relevant to the
public interfaces; unchanged computational algorithms were not re-audited.

The pre-existing edits in `R/Age_calculation.r` are outside this change and must
remain uncommitted. Baseline validation includes those working-tree edits.

## Naming principles

* Prefer a semantic role that stays true across supported inputs: `source`,
  `target`, `intervals`, `labels`, `scheme`, `unit`, and `by`.
* Retain `x` for polymorphic construction, coercion, inspection and predicates.
* Retain external generic formals (`x`, `object`, `e1`, `e2`, `to`, etc.).
* Use temporal `start`/`end` for calculation; numerical `lower`/`upper` for
  generation limits. Preserve the existing classification `by` interface.
* Preserve positional order, defaults, accepted types and results. Do not make
  cosmetic private renames or change algorithms to obtain a preferred spelling.

## Decisions and compatibility

`age()` and its five methods change `y` to `end`. Every date method uses that
argument only as an ending/reference date; numeric input rejects it explicitly.
Date still defaults to today, POSIXct/POSIXlt to the current instant. There is
no NULL default and no new mode. POSIXlt conversion and leap-day forwarding stay
in the existing methods. `x` remains polymorphic, not a birth-date-only argument.

`age_interval_to_char(groups)` becomes `age_interval_to_char(intervals)` because
it formats interval definitions, including bare numeric ivs inputs; it does not
consume categorical assignments. `valid_age_interval_symbol(x)` becomes
`valid_age_interval_symbol(labels)` because its input always contains text labels.

No compatibility aliases are added: this is an explicitly authorized development
API refinement and no demonstrated downstream need for aliases was found.
Old exact names and their partial spellings must migrate. `age(..., y = ...)`
reaches the existing empty-dots check for numeric/date methods and errors; the
unsupported-input default method retains its existing conversion error.
Old `groups =`/`x =` helper calls error as unused arguments. New unambiguous
prefixes can match in R (`e`/`en`, `i`, `l`); downstream code should use full names.
Positional calls retain their meaning. External `age()` methods must update
their second formal to `end` and review forwarding through dots.

### Retained and deferred interfaces

* `age_interval(start, end, unit, below, sep, above, by, lower, upper)`: defer paired-bound renaming.
  `lower`/`upper` already control scalar-width generation. Reusing them would
  conflate distinct modes or require another API decision. Stored ivs fields and
  endpoint table columns stay `start`/`end`; representation is unchanged.
* `compare_age_intervals(x, y)`: retain comparable operands. Union/intersection,
  ordering, differences, gaps and unary width do not share a source/target role.
* `age_auto_unit(birth, event)` and date classification `birth_date`/
  `reference_date`: retain explicit domain roles. Their civil-date reporting and
  classification interfaces are more specific than general age construction.
* `categorize_age(ages, by)` and `classify_age_scheme(ages, scheme)`: retain
  observations as ages, including uncertain interval-valued ages.
* Deprecated `age_cat`, `age.cat`, and `calc_age` keep compatibility signatures.
* `above.char` remains a known legacy display control in categorization and
  forwarding helpers. Standardizing it to `above` is deferred to a dedicated
  display-control migration; it is not positional ambiguity.
* Private short arguments such as validation `g`/`d` remain localized; changing
  them is cosmetic and adds no public discoverability.

### Downstream migration

TerraPop/tarr.pop and other consumers should search for named `y` in `age()`,
`groups` in `age_interval_to_char()`, and `x` in `valid_age_interval_symbol()`,
including stored calls, do.call argument lists, wrappers and partial names.
Use `age(birth_date, end = diagnosis_date, unit = "year")`,
`age_interval_to_char(intervals = bands)` and
`valid_age_interval_symbol(labels = text)`. Positional uses and exact mapping
via `map_age_intervals(source, target)` need no change. No downstream repository
was modified or validated; these are interface impacts, not claims about its
current call sites. Export names, registrations, classes and C++ interfaces stay
unchanged. The release fixture updates only the eight reviewed signatures.

## Function-by-function inventory

Current means the starting working-tree signature; proposed means the result of
this audit. A retain decision covers all arguments in that row. Signatures show
defaults as well as argument names.

| Function | Current signature | Proposed signature | Decision | Rationale | Compatibility impact |
| --- | --- | --- | --- | --- | --- |
| `[.agecraft_group` | `(x, i, ..., drop = FALSE) ` | `(x, i, ..., drop = FALSE) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `[[.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `[[<-.agecraft_group` | `(x, i, ..., value) ` | `(x, i, ..., value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `[[<-.agecraft_interval_scheme` | `(x, ..., value) ` | `(x, ..., value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `[[<-.agecraft_scheme` | `(x, ..., value) ` | `(x, ..., value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `[<-.agecraft_group` | `(x, i, ..., value) ` | `(x, i, ..., value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `[<-.agecraft_interval_scheme` | `(x, i, ..., value) ` | `(x, i, ..., value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `[<-.agecraft_scheme` | `(x, i, ..., value) ` | `(x, i, ..., value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `$<-.agecraft_interval_scheme` | `(x, name, value) ` | `(x, name, value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `$<-.agecraft_scheme` | `(x, name, value) ` | `(x, name, value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `age` | `(x = double(), y = Sys.Date(), unit = "year", ...) ` | `(x = double(), end = Sys.Date(), unit = "year", ...) ` | rename | x is polymorphic; second input is exclusively the reference date, or rejected for numeric input. | Named/partial calls require migration; positional order and defaults unchanged. |
| `age_abort` | `(..., class = "agecraft_error", problem = NULL, remedy = NULL,      arg = NULL, call = age_diagnostic_call(), count = NULL, counts = NULL,      details = NULL) ` | `(..., class = "agecraft_error", problem = NULL, remedy = NULL,      arg = NULL, call = age_diagnostic_call(), count = NULL, counts = NULL,      details = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_align_units` | `(age, intervals, convert_units = c("age_to_group", "group_to_age",      "none"), allow_approx = FALSE, conversion_rules = NULL) ` | `(age, intervals, convert_units = c("age_to_group", "group_to_age",      "none"), allow_approx = FALSE, conversion_rules = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_auto_unit` | `(birth, event, allowed_units = c("day", "month", "year")) ` | `(birth, event, allowed_units = c("day", "month", "year")) ` | retain | Temporal endpoints or birth/reference roles and calculation controls are explicit. | None. |
| `age_cat` | `(ages, lower = 0, upper = 80, by = 10, sep = "-", above.char = " +") ` | `(ages, lower = 0, upper = 80, by = 10, sep = "-", above.char = " +") ` | retain | Deprecated compatibility wrapper: preserve historical names and forwarding. | None. |
| `age_check_unmatched` | `(ages, locations, intervals, domain = NULL) ` | `(ages, locations, intervals, domain = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_classification_domain` | `(scheme, ages, convert_units) ` | `(scheme, ages, convert_units) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_classify_cpp` | `(values, starts, ends, allow_unmatched) ` | `(values, starts, ends, allow_unmatched) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_common_unit` | `(x, y) ` | `(x, y) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_conversion_is_approximate` | `(from_unit, to_unit) ` | `(from_unit, to_unit) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_convert_values` | `(values, from_unit, to_unit) ` | `(values, from_unit, to_unit) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_diagnostic_call` | `() ` | `() ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_disjoint_indices` | `(ages, intervals) ` | `(ages, intervals) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_end_before_start` | `(start, end) ` | `(start, end) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_group` | `(x = character(), by, ..., intervals) ` | `(x = character(), by, ..., intervals) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group_classify` | `(x, by, ..., lower = 0, upper = 80, sep = "-", above.char = " +",      multiple = c("error", "first", "last"), convert_units = c("age_to_group",          "group_to_age", "none"), allow_approx = FALSE) ` | `(x, by, ..., lower = 0, upper = 80, sep = "-", above.char = " +",      multiple = c("error", "first", "last"), convert_units = c("age_to_group",          "group_to_age", "none"), allow_approx = FALSE) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group_common` | `(x, y) ` | `(x, y) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.agecraft_age` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.agecraft_group` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.agecraft_interval` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.character` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.Date` | `(x, by, ..., reference_date, unit = NULL, leap_day = c("mar1",      "feb28"), multiple = c("error", "first", "last")) ` | `(x, by, ..., reference_date, unit = NULL, leap_day = c("mar1",      "feb28"), multiple = c("error", "first", "last")) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.default` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.factor` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.ivs_iv` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.numeric` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.POSIXct` | `(x, by, ..., reference_date, unit = NULL, leap_day = c("mar1",      "feb28"), multiple = c("error", "first", "last")) ` | `(x, by, ..., reference_date, unit = NULL, leap_day = c("mar1",      "feb28"), multiple = c("error", "first", "last")) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_group.units` | `(x, by, ...) ` | `(x, by, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `age_inform` | `(text) ` | `(text) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_interval` | `(start = double(), end = double(), unit = NULL, below = "0-",      sep = "-", above = "+", by = NULL, lower = 0, upper = 80) ` | `(start = double(), end = double(), unit = NULL, below = "0-",      sep = "-", above = "+", by = NULL, lower = 0, upper = 80) ` | defer | Paired start/end coexist with lower/upper generation limits; direct renaming collides. | None now; separate mode/interface decision needed. |
| `age_interval_common_unit` | `(x, y) ` | `(x, y) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_interval_has_overlaps` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_interval_labels` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_interval_locations` | `(ages, intervals, domain = NULL) ` | `(ages, intervals, domain = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_interval_to_char` | `(groups, sep = get_symbols(groups)[["sep"]] %\|\|% "-",      above = get_symbols(groups)[["above"]] %\|\|% " +", below = get_symbols(groups)[["below"]] %\|\|%          "0", all_ages = "All") ` | `(intervals, sep = get_symbols(intervals)[["sep"]] %\|\|% "-",      above = get_symbols(intervals)[["above"]] %\|\|% " +", below = get_symbols(intervals)[["below"]] %\|\|%          "0", all_ages = "All") ` | rename | Always formats interval boundaries, not assignments. | Named/partial calls require migration; positional order and defaults unchanged. |
| `age_match_indices` | `(locations, n_needles, multiple = c("error", "first",      "last")) ` | `(locations, n_needles, multiple = c("error", "first",      "last")) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_observation_unit` | `(age) ` | `(age) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_problem_values` | `(indices, values = NULL) ` | `(indices, values = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme` | `(intervals, id, name, allow_overlap = FALSE, domain = NULL,      purpose = NULL, provenance = NULL, source = NULL, reference = NULL,      version = NULL, publication_date = NULL, verified = FALSE,      notes = NULL, warn_overlap = TRUE, warn_incomplete = TRUE) ` | `(intervals, id, name, allow_overlap = FALSE, domain = NULL,      purpose = NULL, provenance = NULL, source = NULL, reference = NULL,      version = NULL, publication_date = NULL, verified = FALSE,      notes = NULL, warn_overlap = TRUE, warn_incomplete = TRUE) ` | retain | Definitions, identity, provenance, conversion rules and cut/label controls already have distinct semantic names. | None. |
| `age_scheme_assess` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_check_warning_flag` | `(value, name) ` | `(value, name) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_coverage` | `(groups, domain) ` | `(groups, domain) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_definition` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_update` | `(x, fields, values) ` | `(x, fields, values) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_validate_domain` | `(g, d) ` | `(g, d) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_validate_intervals` | `(g) ` | `(g) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_validate_publication_date` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_validate_registry` | `(schemes) ` | `(schemes) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_scheme_warn` | `(x, coverage, previous = NULL, previous_coverage = NULL) ` | `(x, coverage, previous = NULL, previous_coverage = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_try_calendar_classification` | `(start, end, groups, unit, leap_day, output) ` | `(start, end, groups, unit, leap_day, output) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_unit_symbol` | `(unit) ` | `(unit) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_units_unit` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age_warn` | `(..., class = "agecraft_warning", problem = NULL, remedy = NULL,      arg = NULL, call = age_diagnostic_call(), counts = NULL,      details = NULL) ` | `(..., class = "agecraft_warning", problem = NULL, remedy = NULL,      arg = NULL, call = age_diagnostic_call(), counts = NULL,      details = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `age.cat` | `(.ages, .lower = 0, .upper = 80, .by = 10, .sep = "-",      .above.char = " +") ` | `(.ages, .lower = 0, .upper = 80, .by = 10, .sep = "-",      .above.char = " +") ` | retain | Deprecated compatibility wrapper: preserve historical names and forwarding. | None. |
| `age.Date` | `(x = double(), y = Sys.Date(), unit = "year", ..., leap_day = c("mar1",      "feb28")) ` | `(x = double(), end = Sys.Date(), unit = "year", ..., leap_day = c("mar1",      "feb28")) ` | rename | x is polymorphic; second input is exclusively the reference date, or rejected for numeric input. | Named/partial calls require migration; positional order and defaults unchanged. |
| `age.default` | `(x = double(), y = Sys.Date(), unit = "year", ...) ` | `(x = double(), end = Sys.Date(), unit = "year", ...) ` | rename | x is polymorphic; second input is exclusively the reference date, or rejected for numeric input. | Named/partial calls require migration; positional order and defaults unchanged. |
| `age.numeric` | `(x = double(), y = Sys.Date(), unit = "year", ...) ` | `(x = double(), end = Sys.Date(), unit = "year", ...) ` | rename | x is polymorphic; second input is exclusively the reference date, or rejected for numeric input. | Named/partial calls require migration; positional order and defaults unchanged. |
| `age.POSIXct` | `(x = double(), y = Sys.Date(), unit = "year", ..., leap_day = c("mar1",      "feb28")) ` | `(x = double(), end = Sys.Date(), unit = "year", ..., leap_day = c("mar1",      "feb28")) ` | rename | x is polymorphic; second input is exclusively the reference date, or rejected for numeric input. | Named/partial calls require migration; positional order and defaults unchanged. |
| `age.POSIXlt` | `(x = double(), y = Sys.Date(), unit = "year", ..., leap_day = c("mar1",      "feb28")) ` | `(x = double(), end = Sys.Date(), unit = "year", ..., leap_day = c("mar1",      "feb28")) ` | rename | x is polymorphic; second input is exclusively the reference date, or rejected for numeric input. | Named/partial calls require migration; positional order and defaults unchanged. |
| `as_age` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age_interval` | `(x = double(), below = "0-", sep = "-", above = "+",      unit = NULL) ` | `(x = double(), below = "0-", sep = "-", above = "+",      unit = NULL) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age_interval.agecraft_interval` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age_interval.character` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age_interval.double` | `(x = double(), below = "0-", sep = "-", above = "+",      unit = NULL) ` | `(x = double(), below = "0-", sep = "-", above = "+",      unit = NULL) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age_interval.factor` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age_interval.integer` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age_interval.ivs_iv` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | `(x, below = "0-", sep = "-", above = "+", unit = NULL) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age.agecraft_age` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age.default` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age.numeric` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_age.units` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | `(x, unit = NULL, allow_approx = FALSE, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `as_civil_date` | `(x, tz = lubridate::tz(x)) ` | `(x, tz = lubridate::tz(x)) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `as.character.agecraft_age` | `(x, ..., fractional = get_option("agecraft.display.fractional",      FALSE)) ` | `(x, ..., fractional = get_option("agecraft.display.fractional",      FALSE)) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.character.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.character.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.data.frame.agecraft_interval` | `(x, row.names = NULL, optional = FALSE, ..., stringsAsFactors = FALSE,      validRN = TRUE) ` | `(x, row.names = NULL, optional = FALSE, ..., stringsAsFactors = FALSE,      validRN = TRUE) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.data.frame.agecraft_mixed_scheme` | `(x, row.names = NULL, optional = FALSE, ...) ` | `(x, row.names = NULL, optional = FALSE, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.data.frame.agecraft_scheme` | `(x, row.names = NULL, optional = FALSE, ...) ` | `(x, row.names = NULL, optional = FALSE, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.double.agecraft_age` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.factor.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.factor.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.integer.agecraft_age` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.integer.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.integer.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.ordered.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `as.ordered.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `c.agecraft_group` | `(..., recursive = FALSE) ` | `(..., recursive = FALSE) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `calc_age` | `(start, end = lubridate::now(), unit = c("year", "day",      "hour", "minute", "month", "second", "week")) ` | `(start, end = lubridate::now(), unit = c("year", "day",      "hour", "minute", "month", "second", "week")) ` | retain | Deprecated compatibility wrapper: preserve historical names and forwarding. | None. |
| `calc_month` | `(start, end) ` | `(start, end) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `calc_year` | `(start, end, leap_day = "mar1") ` | `(start, end, leap_day = "mar1") ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `calculate_age` | `(start, end = lubridate::now(), unit = c("year", "day",      "hour", "minute", "month", "second", "week"), output = c("age",      "units", "numeric"), leap_day = c("mar1", "feb28")) ` | `(start, end = lubridate::now(), unit = c("year", "day",      "hour", "minute", "month", "second", "week"), output = c("age",      "units", "numeric"), leap_day = c("mar1", "feb28")) ` | retain | Temporal endpoints or birth/reference roles and calculation controls are explicit. | None. |
| `calendar_age_cpp` | `(start, end, yearly, fractional, march_first) ` | `(start, end, yearly, fractional, march_first) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `calendar_age_r` | `(start, end, yearly, fractional, leap_day) ` | `(start, end, yearly, fractional, leap_day) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `calendar_classify_cpp` | `(start, end, yearly, march_first, starts, ends, allow_unmatched = TRUE) ` | `(start, end, yearly, march_first, starts, ends, allow_unmatched = TRUE) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `categorize_age` | `(ages, lower = 0, upper = 80, by = 10, sep = "-", above.char = " +",      multiple = c("error", "first", "last"), convert_units = c("age_to_group",          "group_to_age", "none"), allow_approx = FALSE, output = c("factor",          "interval")) ` | `(ages, lower = 0, upper = 80, by = 10, sep = "-", above.char = " +",      multiple = c("error", "first", "last"), convert_units = c("age_to_group",          "group_to_age", "none"), allow_approx = FALSE, output = c("factor",          "interval")) ` | retain | ages consistently represents observations; by/scheme and conversion controls are explicit. | None. |
| `categorize_age_from_dates` | `(birth_date, reference_date, by, unit = NULL, leap_day = c("mar1",      "feb28"), multiple = c("error", "first", "last"), output = c("factor",      "interval")) ` | `(birth_date, reference_date, by, unit = NULL, leap_day = c("mar1",      "feb28"), multiple = c("error", "first", "last"), output = c("factor",      "interval")) ` | retain | Temporal endpoints or birth/reference roles and calculation controls are explicit. | None. |
| `classify_age_scheme` | `(ages, scheme, convert_units = c("age_to_group", "group_to_age",      "none"), allow_approx = FALSE) ` | `(ages, scheme, convert_units = c("age_to_group", "group_to_age",      "none"), allow_approx = FALSE) ` | retain | ages consistently represents observations; by/scheme and conversion controls are explicit. | None. |
| `compare_age_intervals` | `(x, y = NULL, operation = c("crosswalk", "membership",      "ordering", "age_gap", "intersection", "union", "difference",      "width"), membership = c("definite", "possible"), keep_empty = FALSE,      ambiguous = get_option("agecraft.compare.ambiguous", "allow",          c("allow", "warn", "error"))) ` | `(x, y = NULL, operation = c("crosswalk", "membership",      "ordering", "age_gap", "intersection", "union", "difference",      "width"), membership = c("definite", "possible"), keep_empty = FALSE,      ambiguous = get_option("agecraft.compare.ambiguous", "allow",          c("allow", "warn", "error"))) ` | retain | Comparable operands across multiple binary operations and unary width; no universal mapping direction. | None. |
| `droplevels.agecraft_group` | `(x, exclude = NA, ...) ` | `(x, exclude = NA, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `format.agecraft_age` | `(x, ..., fractional = get_option("agecraft.display.fractional",      FALSE)) ` | `(x, ..., fractional = get_option("agecraft.display.fractional",      FALSE)) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `format.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `format.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `format.agecraft_mixed_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `format.agecraft_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `format.agecraft_summary_age` | `(x, ..., digits = attr(x, "digits") %\|\|% 3L) ` | `(x, ..., digits = attr(x, "digits") %\|\|% 3L) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `format.agecraft_summary_interval` | `(x, ..., digits = attr(x, "digits") %\|\|% 3L) ` | `(x, ..., digits = attr(x, "digits") %\|\|% 3L) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `get_above` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_age_scheme` | `(id) ` | `(id) ` | retain | Registry identifiers or zero-argument discovery already communicate the operation. | None. |
| `get_all` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_below` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_locations` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_option` | `(name, default, choices = NULL) ` | `(name, default, choices = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_problems` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_separator` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_symbols` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_symbols_attr` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `get_unit` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `has_overlaps` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `has_overlaps.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `has_overlaps.agecraft_interval_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `has_overlaps.agecraft_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `import_mudnester_scheme` | `(id) ` | `(id) ` | retain | Registry identifiers or zero-argument discovery already communicate the operation. | None. |
| `interval_definitions` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `interval_definitions.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `interval_definitions.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `interval_definitions.agecraft_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `interval_definitions.default` | `(x, ...) ` | `(x, ...) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `interval_scheme_assess` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_assess_impl` | `(x, predicate, validate_intervals, validate_domain,      overlaps, category_labels = names) ` | `(x, predicate, validate_intervals, validate_domain,      overlaps, category_labels = names) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_assess.agecraft_scheme` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_coverage` | `(groups, domain, overlap_worker) ` | `(groups, domain, overlap_worker) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_current` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_definition` | `(x, data = x) ` | `(x, data = x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_definition_key` | `(x, data) ` | `(x, data) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_definition_key.agecraft_mixed_scheme` | `(x, data) ` | `(x, data) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_definition_key.agecraft_scheme` | `(x, data) ` | `(x, data) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `interval_scheme_update` | `(x, fields, values) ` | `(x, fields, values) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `is_age` | `(x) ` | `(x) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `is_age_group` | `(x) ` | `(x) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `is_age_interval` | `(x) ` | `(x) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `is_age_scheme` | `(x) ` | `(x) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `is_mixed_age_scheme` | `(x) ` | `(x) ` | retain | Primary input varies by class or inspection role; other controls already identify their roles. | None. |
| `iv_restore.agecraft_interval` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `levels<-.agecraft_group` | `(x, value) ` | `(x, value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `list_age_schemes` | `() ` | `() ` | retain | Registry identifiers or zero-argument discovery already communicate the operation. | None. |
| `map_age_intervals` | `(source, target, unit = NULL) ` | `(source, target, unit = NULL) ` | retain | source and target already express exact mapping direction; unit resolves coordinate units. | None. |
| `mapping_boundary_path` | `(starts, ends, lower, upper) ` | `(starts, ends, lower, upper) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mapping_intervals` | `(x, unit, arg) ` | `(x, unit, arg) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `median.agecraft_age` | `(x, na.rm = FALSE, ...) ` | `(x, na.rm = FALSE, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `mixed_age_scheme` | `(bands = NULL, id, name, conversion_rules = NULL, ...,      by = NULL, labels = NULL) ` | `(bands = NULL, id, name, conversion_rules = NULL, ...,      by = NULL, labels = NULL) ` | retain | Definitions, identity, provenance, conversion rules and cut/label controls already have distinct semantic names. | None. |
| `mixed_scheme_align` | `(ages, intervals, from, to, direction, rules) ` | `(ages, intervals, from, to, direction, rules) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_assess` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_bands` | `(bands) ` | `(bands) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_base` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_convert` | `(values, from, to, rules) ` | `(values, from, to, rules) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_cuts` | `(by, labels, rules) ` | `(by, labels, rules) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_default_rules` | `() ` | `() ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_intervals` | `(bands, rules) ` | `(bands, rules) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_labels` | `(bands, rules) ` | `(bands, rules) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_units` | `() ` | `() ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mixed_scheme_validate_rules` | `(rules) ` | `(rules) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mudnester_available` | `() ` | `() ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mudnester_catalogue` | `() ` | `() ` | retain | Registry identifiers or zero-argument discovery already communicate the operation. | None. |
| `mudnester_companion` | `(data, package_version) ` | `(data, package_version) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mudnester_convert_row` | `(row, package_version, warn = TRUE) ` | `(row, package_version, warn = TRUE) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mudnester_issues` | `(row) ` | `(row) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mudnester_snapshot` | `() ` | `() ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mudnester_validate_row` | `(row) ` | `(row) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `mudnester_validate_schema` | `(data) ` | `(data) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `names.agecraft_interval` | `(x) ` | `(x) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `names<-.agecraft_interval` | `(x, value) ` | `(x, value) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `new_age` | `(x = double(), unit = "year") ` | `(x = double(), unit = "year") ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `new_age_group` | `(codes, intervals, labels = age_interval_labels(intervals),      units = NULL) ` | `(codes, intervals, labels = age_interval_labels(intervals),      units = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `new_age_interval` | `(start = double(), end = double(), symbols = list(below = "0-",      sep = "-", above = "+"), unit = NULL) ` | `(start = double(), end = double(), symbols = list(below = "0-",      sep = "-", above = "+"), unit = NULL) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `normalize_age_unit` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `Ops.agecraft_group` | `(e1, e2) ` | `(e1, e2) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `print.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `print.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `print.agecraft_mixed_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `print.agecraft_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `print.agecraft_summary_age` | `(x, ..., digits = attr(x, "digits") %\|\|% 3L) ` | `(x, ..., digits = attr(x, "digits") %\|\|% 3L) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `print.agecraft_summary_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `print.agecraft_summary_scheme` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `reject_legacy_age_group` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `relevel.agecraft_group` | `(x, ref, ...) ` | `(x, ref, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `reorder.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `rep.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `show_message_once` | `(list_item, msg) ` | `(list_item, msg) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `summary.agecraft_age` | `(object, ..., digits = NULL, quantile.type = 7, maxsum = 7L) ` | `(object, ..., digits = NULL, quantile.type = 7, maxsum = 7L) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `summary.agecraft_interval` | `(object, ..., digits = NULL, maxsum = 7L) ` | `(object, ..., digits = NULL, maxsum = 7L) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `summary.agecraft_scheme` | `(object, ...) ` | `(object, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `toBibtex.agecraft_interval_scheme` | `(object, ...) ` | `(object, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `toBibtex.agecraft_scheme` | `(object, ...) ` | `(object, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `units.agecraft_age` | `(x) ` | `(x) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `units.agecraft_group` | `(x) ` | `(x) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `units.agecraft_interval` | `(x) ` | `(x) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `units.agecraft_scheme` | `(x) ` | `(x) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `valid_age_interval_symbol` | `(x) ` | `(labels) ` | rename | Always checks textual completed-age labels. | Named/partial calls require migration; positional order and defaults unchanged. |
| `validate_age_group` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `validate_age_interval` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `validate_age_scheme` | `(x) ` | `(x) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `validate_age_unit` | `(unit) ` | `(unit) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |
| `vec_arith.agecraft_age` | `(op, x, y, ...) ` | `(op, x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_arith.agecraft_age.agecraft_age` | `(op, x, y, ...) ` | `(op, x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_arith.agecraft_age.default` | `(op, x, y, ...) ` | `(op, x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_arith.agecraft_age.numeric` | `(op, x, y, ...) ` | `(op, x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_arith.numeric.agecraft_age` | `(op, x, y, ...) ` | `(op, x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_cast.agecraft_age.agecraft_age` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_cast.agecraft_group.agecraft_group` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_cast.agecraft_interval.agecraft_interval` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_cast.agecraft_interval.ivs_iv` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_cast.double.agecraft_age` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_cast.ivs_iv.agecraft_interval` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_math.agecraft_age` | `(.fn, .x, ...) ` | `(.fn, .x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_proxy_compare.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_proxy_equal.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_proxy.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_proxy.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype_abbr.agecraft_age` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype_abbr.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype_abbr.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype_finalise.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype_full.agecraft_age` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype_full.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype_full.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype.agecraft_group` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype.agecraft_interval` | `(x, ...) ` | `(x, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_age.agecraft_age` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_group.agecraft_group` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_group.character` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_group.factor` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_group.ordered` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_interval.agecraft_interval` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_interval.double` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.agecraft_interval.ivs_iv` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.character.agecraft_group` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.double.agecraft_interval` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.factor.agecraft_group` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.ivs_iv.agecraft_interval` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_ptype2.ordered.agecraft_group` | `(x, y, ...) ` | `(x, y, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_restore.agecraft_age` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_restore.agecraft_group` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `vec_restore.agecraft_interval` | `(x, to, ...) ` | `(x, to, ...) ` | retain | Preserve external generic/operator conventions and signature compatibility, including method-specific controls. | None. |
| `warn_deprecated_once` | `(id, text) ` | `(id, text) ` | retain | Private helper: current names describe local operands, metadata or forwarding roles; no material benefit from cosmetic renaming. | None. |

## Validation and review

Executed on 2026-12-27, with `TZ=America/Chicago` for post-baseline R commands:

* Baseline `devtools::test()`: 8,700 passes, zero failures/test warnings, one
  skip (`mudnester` unavailable). The initial R process also reported the
  container's unavailable timedatectl service; setting TZ avoided that message.
* `devtools::document()`: regenerated the three affected help topics. No
  namespace registrations or help aliases changed. An unrelated pre-existing
  wrapping-only difference in calculate_age.Rd was excluded.
* Constructor/naming tests: 95 passes. The first full post-change run found
  three historical-snapshot expectation failures; explicit approved-signature
  adjustments in test-shared-scheme.R resolved them. The release fixture itself
  changes only the eight intended signatures. Both API snapshot tests then
  passed, and manual assertions verified new partial-name matching.
* Final `devtools::test()`: **8,750 passes, zero failures, zero test warnings,
  one skip** (`mudnester` unavailable). Existing classification, exact mapping,
  mixed schemes, numerical calculation and metadata tests ran in this suite.
* `Rscript scripts/precompute-vignettes.R`: executed all nine authoritative
  `.orig` guides. Older positional numeric-unit calls in the arithmetic source
  were corrected to named `unit`; no unintended captured errors remain. Two
  deliberately failing overlap/multiple-match demonstrations remain in the
  schemes guide. Generated output also replaces stale captured errors from
  earlier constructor/accessor interfaces.
* Getting Started rendered with rmarkdown to
  `/tmp/agecraft-rendered/v01-getting-started.html`. Direct parse_Rd/checkRd and
  Rd2HTML calls validated and rendered all 26 topics to `/tmp/agecraft-help`;
  the rendered age usage and argument table show `end`. The existing
  scripts/validation/audit-documentation.R stopped because it assumes each
  deprecated wrapper has a standalone alias, contrary to the current help
  policy; that pre-existing script limitation was bypassed with direct checks.
* Baseline `devtools::check(document = FALSE, args = "--no-manual", ...)`:
  **zero errors, one warning, six notes**, with examples and all ten vignettes
  built/checked. Logs: `/tmp/agecraft-baseline-check.log`.
* `git diff --check` and staged diff review completed. The pre-existing
  R/Age_calculation.r edits are excluded from the staged changes.

The baseline warning concerns deliberately undocumented deprecated exports
`age_cat`, `age.cat`, and `calc_age`. The six baseline notes concern `.lintr`,
network-dependent clock verification, `experiments`, the unregistered legacy
`age.cat` name resembling an S3 method, purrr factory closure native calls, and
an environment compiler flag (`-mno-omit-leaf-frame-pointer`). Optional mudnester
integration was skipped, and network repository lookups were unavailable in
the sandbox. These issues predate this audit and were not changed to satisfy a
naming-only task. PDF manual generation was not run.

Final version `0.1.0.9019` package check used the same command and flags:
**zero errors, one warning, six notes**, matching the baseline issue categories.
Installed-package tests passed 8,750 assertions with one optional-dependency
skip. Examples, all ten package vignettes, and vignette rebuilding passed.
No new check warning or note was introduced. Log:
`/tmp/agecraft-validated-check.log`; check directory:
`/tmp/agecraft-validated-check/agecraft.Rcheck`.
