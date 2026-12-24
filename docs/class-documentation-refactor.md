# Class documentation refactor inventory

Baseline inventory for development version 0.1.0.9012 at commit
`66010c0287a8ee56c30dac7305913d4b1bb67c09`. Source locations refer to the pre-refactor revision.

153 roxygen blocks; 35 generated Rd topics.

## Roxygen blocks

| Source | Following definition | Topic and registration tags |
| --- | --- | --- |
| `R/age-interval-compare.R:1` | `compare_age_intervals <- function(x, y = NULL,` | `@export` |
| `R/age-scheme-classify.R:1` | `classify_age_scheme <- function(ages, scheme,` | `@export` |
| `R/age-arithmetic.R:3` | `vec_arith.agecraft_age <- function(op, x, y, ...) UseMethod("vec_arith.agecraft_age", y)` | `@exportS3Method vctrs::vec_arith` |
| `R/age-arithmetic.R:6` | `vec_arith.agecraft_age.default <- function(op, x, y, ...) {` | `@export` |
| `R/age-arithmetic.R:11` | `vec_arith.agecraft_age.agecraft_age <- function(op, x, y, ...) {` | `@export` |
| `R/age-arithmetic.R:18` | `vec_arith.agecraft_age.numeric <- function(op, x, y, ...) {` | `@export` |
| `R/age-arithmetic.R:29` | `vec_arith.numeric.agecraft_age <- function(op, x, y, ...) {` | `@exportS3Method vctrs::vec_arith.numeric` |
| `R/age-arithmetic.R:37` | `median.agecraft_age <- function(x, na.rm = FALSE, ...) {` | `@exportS3Method stats::median` |
| `R/age-scheme-bibtex.R:1` | `toBibtex.agecraft_scheme <- function(object, ...) {` | `@export` |
| `R/age-scheme-bibtex.R:33` | `toBibtex.agecraft_interval_scheme <- function(object, ...) {` | `@rdname toBibtex.agecraft_scheme; @export` |
| `R/age-interval-overlaps.R:1` | `has_overlaps <- function(x, ...) {` | `@export` |
| `R/age-interval-overlaps.R:29` | `has_overlaps.agecraft_interval <- function(x, ...) {` | `@rdname has_overlaps; @export` |
| `R/age-interval-overlaps.R:37` | `has_overlaps.agecraft_scheme <- function(x, ...) {` | `@rdname has_overlaps; @export` |
| `R/age-interval-overlaps.R:57` | `has_overlaps.agecraft_interval_scheme <- function(x, ...) {` | `@rdname has_overlaps; @export` |
| `R/age-interval-coerce.R:16` | `vec_ptype.agecraft_interval <- function(x, ...) {` | `@exportS3Method vctrs::vec_ptype` |
| `R/age-interval-coerce.R:21` | `vec_ptype_finalise.agecraft_interval <- function(x, ...) {` | `@exportS3Method vctrs::vec_ptype_finalise` |
| `R/age-interval-coerce.R:26` | `vec_ptype2.agecraft_interval.agecraft_interval <- function(x, y, ...) {` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-interval-coerce.R:34` | `vec_cast.agecraft_interval.agecraft_interval <- function(x, to, ...) {` | `@exportS3Method vctrs::vec_cast` |
| `R/age-interval-coerce.R:42` | `vec_ptype2.agecraft_interval.double <- function(x, y, ...) {` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-interval-coerce.R:47` | `vec_ptype2.double.agecraft_interval <- function(x, y, ...) {` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-interval-coerce.R:52` | `vec_ptype2.agecraft_interval.ivs_iv <- function(x, y, ...) {` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-interval-coerce.R:57` | `vec_ptype2.ivs_iv.agecraft_interval <- function(x, y, ...) {` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-interval-coerce.R:63` | `vec_cast.ivs_iv.agecraft_interval <- function(x, to, ...) {` | `@exportS3Method vctrs::vec_cast` |
| `R/age-interval-coerce.R:68` | `vec_cast.agecraft_interval.ivs_iv <- function(x, to, ...) {` | `@exportS3Method vctrs::vec_cast` |
| `R/age-interval-coerce.R:75` | `as.integer.agecraft_interval <- function(x, ...){` | `@exportS3Method base::as.integer agecraft_interval` |
| `R/age-interval-coerce.R:82` | `as_age_interval <- function(x = double(), below = "0-", sep = "-", above = "+", unit = NULL) {` | `@export` |
| `R/age-interval-coerce.R:176` | `as_age_interval.factor <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {` | `@rdname as_age_interval; @exportS3Method as_age_interval factor` |
| `R/age-interval-coerce.R:183` | `as_age_interval.character <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {` | `@rdname as_age_interval; @exportS3Method as_age_interval character` |
| `R/age-interval-coerce.R:260` | `as_age_interval.integer <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {` | `@rdname as_age_interval; @exportS3Method as_age_interval integer` |
| `R/age-interval-coerce.R:267` | `as_age_interval.double <- function(x = double(), below = "0-", sep = "-", above = "+", unit = NULL) {` | `@rdname as_age_interval; @exportS3Method as_age_interval double` |
| `R/age-interval-coerce.R:297` | `as_age_interval.ivs_iv <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {` | `@rdname as_age_interval; @exportS3Method as_age_interval ivs_iv` |
| `R/age-interval-coerce.R:305` | `as_age_interval.agecraft_interval <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {` | `@rdname as_age_interval; @exportS3Method as_age_interval agecraft_interval` |
| `R/age-interval-data-frame.R:1` | `as.data.frame.agecraft_interval <- function(x, row.names = NULL, optional = FALSE, ...,` | `@export` |
| `R/age-interval-class.R:36` | `new_age_interval <- function(start = double(),` | `@keywords internal` |
| `R/age-interval-class.R:123` | `is_age_interval <- function(x){ inherits(x, "agecraft_interval")}` | `@rdname as_age_interval; @export` |
| `R/age-interval-class.R:129` | `vec_ptype_abbr.agecraft_interval <- function(x, ...){"aInt"}` | `@keywords internal; @exportS3Method vctrs::vec_ptype_abbr` |
| `R/age-interval-class.R:133` | `vec_ptype_full.agecraft_interval <- function(x, ...) {` | `@keywords internal; @exportS3Method vctrs::vec_ptype_full` |
| `R/age-interval-class.R:142` | `vec_restore.agecraft_interval <- function(x, to, ...){` | `@keywords internal; @exportS3Method vctrs::vec_restore` |
| `R/age-interval-class.R:152` | `iv_restore.agecraft_interval <- function(x, to, ...){` | `@keywords internal; @exportS3Method ivs::iv_restore` |
| `R/age-interval-class.R:164` | `valid_age_interval_symbol <- function(x){` | `@export` |
| `R/age-interval-class.R:205` | `age_interval <- function(start = double(), end = double(), unit = NULL,` | `@export` |
| `R/age-interval-class.R:318` | `names.agecraft_interval <- function(x) attr(x, "group_names")` | `@exportS3Method base::names agecraft_interval` |
| `R/age-interval-class.R:321` | ``names<-.agecraft_interval` <- function(x, value) {` | `@exportS3Method base::`names<-` agecraft_interval` |
| `R/age-interval-class.R:332` | `vec_proxy.agecraft_interval <- function(x, ...) {` | `@exportS3Method vctrs::vec_proxy` |
| `R/age-interval-class.R:341` | `vec_proxy_equal.agecraft_interval <- function(x, ...) {` | `@exportS3Method vctrs::vec_proxy_equal` |
| `R/age-interval-class.R:347` | `vec_proxy_compare.agecraft_interval <- function(x, ...) vec_proxy_equal.agecraft_interval(x)` | `@exportS3Method vctrs::vec_proxy_compare` |
| `R/age-scheme-mudnester.R:1` | `import_mudnester_scheme <- function(id) {` | `@export` |
| `R/age-scheme-mudnester.R:60` | `mudnester_catalogue <- function() {` | `@rdname import_mudnester_scheme; @export` |
| `R/age-class.R:1` | `age <- function(x = double(), unit = "year") {` | `@export` |
| `R/age-class.R:140` | `is_age <- function(x) inherits(x, "agecraft_age")` | `@rdname age; @export` |
| `R/age-class.R:144` | `as_age <- function(x, unit = NULL, allow_approx = FALSE, ...) {` | `@rdname age; @export` |
| `R/age-class.R:153` | `as_age.default <- function(x, unit = NULL, allow_approx = FALSE, ...) {` | `@exportS3Method` |
| `R/age-class.R:158` | `as_age.numeric <- function(x, unit = NULL, allow_approx = FALSE, ...) {` | `@exportS3Method` |
| `R/age-class.R:163` | `as_age.agecraft_age <- function(x, unit = NULL, allow_approx = FALSE, ...) {` | `@exportS3Method` |
| `R/age-class.R:184` | `as_age.units <- function(x, unit = NULL, allow_approx = FALSE, ...) {` | `@exportS3Method` |
| `R/age-class.R:191` | `format.agecraft_age <- function(x, ..., fractional = get_option("agecraft.display.fractional", FALSE)) {` | `@rdname as.character.agecraft_age; @exportS3Method` |
| `R/age-class.R:206` | `as.character.agecraft_age <- function(x, ..., fractional = get_option("agecraft.display.fractional", FALSE)) {` | `@exportS3Method` |
| `R/age-class.R:241` | `vec_ptype_abbr.agecraft_age <- function(x, ...) paste0("age-", attr(x, "unit"))` | `@exportS3Method vctrs::vec_ptype_abbr` |
| `R/age-class.R:244` | `vec_ptype_full.agecraft_age <- function(x, ...) paste0("age (", attr(x, "unit"), ")")` | `@exportS3Method vctrs::vec_ptype_full` |
| `R/age-class.R:247` | `vec_restore.agecraft_age <- function(x, to, ...) new_age(x, attr(to, "unit"))` | `@exportS3Method vctrs::vec_restore` |
| `R/age-class.R:259` | `vec_ptype2.agecraft_age.agecraft_age <- function(x, y, ...) new_age(unit = age_common_unit(x, y))` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-class.R:262` | `vec_cast.agecraft_age.agecraft_age <- function(x, to, ...) {` | `@exportS3Method vctrs::vec_cast` |
| `R/age-class.R:267` | `vec_cast.double.agecraft_age <- function(x, to, ...) vctrs::vec_data(x)` | `@exportS3Method vctrs::vec_cast` |
| `R/age-class.R:270` | `as.double.agecraft_age <- function(x, ...) as.double(vctrs::vec_data(x))` | `@exportS3Method` |
| `R/age-class.R:274` | `vec_math.agecraft_age <- function(.fn, .x, ...) {` | `@exportS3Method vctrs::vec_math` |
| `R/age-class.R:286` | `as.integer.agecraft_age <- function(x, ...) as.integer(vctrs::vec_data(x))` | `@exportS3Method` |
| `R/class-help.R:1` | `NULL` | `@name age_group-class` |
| `R/class-help.R:65` | `NULL` | `@name agecraft-classes` |
| `R/age-group.R:1` | `age_group <- function(x = character(), intervals) {` | `@export` |
| `R/age-group.R:109` | `is_age_group <- function(x) {` | `@rdname age_group; @export` |
| `R/age-group.R:116` | `group_intervals <- function(x) {` | `@rdname age_group; @export` |
| `R/age-group.R:122` | ``[.agecraft_group` <- function(x, i, ..., drop = FALSE) {` | `@export` |
| `R/age-group.R:132` | ``[[.agecraft_group` <- function(x, ...) x[..., drop = FALSE]` | `@export` |
| `R/age-group.R:135` | `droplevels.agecraft_group <- function(x, exclude = NA, ...) {` | `@export` |
| `R/age-group.R:148` | ``levels<-.agecraft_group` <- function(x, value) {` | `@export` |
| `R/age-group.R:163` | `as.factor.agecraft_group <- function(x, ...) {` | `@export` |
| `R/age-group.R:171` | `as.ordered.agecraft_group <- function(x, ...) {` | `@export` |
| `R/age-group.R:178` | `rep.agecraft_group <- function(x, ...) {` | `@export` |
| `R/age-group.R:185` | ``[<-.agecraft_group` <- function(x, i, ..., value) {` | `@export` |
| `R/age-group.R:218` | `c.agecraft_group <- function(..., recursive = FALSE) {` | `@export` |
| `R/age-group.R:236` | `vec_proxy.agecraft_group <- function(x, ...) {` | `@exportS3Method vctrs::vec_proxy` |
| `R/age-group.R:244` | `vec_restore.agecraft_group <- function(x, to, ...) {` | `@exportS3Method vctrs::vec_restore` |
| `R/age-group.R:253` | `vec_ptype2.agecraft_group.agecraft_group <- function(x, y, ...) age_group_common(x, y)` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-group.R:256` | `vec_cast.agecraft_group.agecraft_group <- function(x, to, ...) {` | `@exportS3Method vctrs::vec_cast` |
| `R/age-group.R:264` | ``[[<-.agecraft_group` <- function(x, i, ..., value) {` | `@export` |
| `R/age-group.R:270` | `Ops.agecraft_group <- function(e1, e2) {` | `@export` |
| `R/age-group.R:281` | `vec_ptype2.agecraft_group.factor <- function(x, y, ...) {` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-group.R:286` | `vec_ptype2.factor.agecraft_group <- function(x, y, ...) vec_ptype2.agecraft_group.factor(y, x, ...)` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-group.R:288` | `vec_ptype2.agecraft_group.ordered <- function(x, y, ...) vec_ptype2.agecraft_group.factor(x, y, ...)` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-group.R:290` | `vec_ptype2.ordered.agecraft_group <- function(x, y, ...) vec_ptype2.agecraft_group.factor(y, x, ...)` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-group.R:292` | `vec_ptype2.agecraft_group.character <- function(x, y, ...) vec_ptype2.agecraft_group.factor(x, y, ...)` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-group.R:294` | `vec_ptype2.character.agecraft_group <- function(x, y, ...) vec_ptype2.agecraft_group.factor(y, x, ...)` | `@exportS3Method vctrs::vec_ptype2` |
| `R/age-group.R:297` | `vec_ptype_full.agecraft_group <- function(x, ...) {` | `@exportS3Method vctrs::vec_ptype_full` |
| `R/age-group.R:304` | `vec_ptype_abbr.agecraft_group <- function(x, ...) {` | `@exportS3Method vctrs::vec_ptype_abbr` |
| `R/age-group.R:311` | `print.agecraft_group <- function(x, ...) {` | `@export` |
| `R/age-group.R:321` | `reorder.agecraft_group <- function(x, ...) {` | `@exportS3Method stats::reorder` |
| `R/age-group.R:327` | `relevel.agecraft_group <- function(x, ref, ...) {` | `@exportS3Method stats::relevel` |
| `R/age-group.R:335` | `as.character.agecraft_group <- function(x, ...) {` | `@export` |
| `R/age-group.R:341` | `as.integer.agecraft_group <- function(x, ...) {` | `@export` |
| `R/age-group.R:347` | `format.agecraft_group <- function(x, ...) {` | `@export` |
| `R/age-group.R:353` | `vec_ptype.agecraft_group <- function(x, ...) {` | `@exportS3Method vctrs::vec_ptype` |
| `R/age-interval-print.R:7` | `format.agecraft_interval <- function(x, ...){` | `@exportS3Method` |
| `R/age-interval-print.R:12` | `print.agecraft_interval <- function(x, ...){` | `@exportS3Method` |
| `R/age-interval-print.R:23` | `age_interval_to_char <- function(groups, sep = get_symbols(groups)[["sep"]] %&#124;&#124;% "-",` | `@keywords internal; @export` |
| `R/age-interval-print.R:97` | `as.character.agecraft_interval <- function(x, ...){` | `@exportS3Method base::as.character agecraft_interval` |
| `R/age-interval-print.R:111` | `as.factor.agecraft_interval <- function(x, ...) {` | `@exportS3Method generics::as.factor agecraft_interval` |
| `R/age-interval-print.R:132` | `as.ordered.agecraft_interval <- function(x, ...) {` | `@exportS3Method generics::as.ordered agecraft_interval` |
| `R/categorize-age-from-dates.R:1` | `categorize_age_from_dates <- function(birth_date, reference_date, by,` | `@export` |
| `R/age-units.R:1` | `NULL` | `@name units.agecraft` |
| `R/age-units.R:41` | `units.agecraft_age <- function(x) {` | `@rdname units.agecraft; @exportS3Method base::units` |
| `R/age-units.R:47` | `units.agecraft_interval <- function(x) {` | `@rdname units.agecraft; @exportS3Method base::units` |
| `R/age-units.R:53` | `units.agecraft_group <- function(x) {` | `@rdname units.agecraft; @exportS3Method base::units` |
| `R/age-units.R:59` | `units.agecraft_scheme <- function(x) {` | `@rdname units.agecraft; @exportS3Method base::units` |
| `R/age-interval-map.R:1` | `map_age_intervals <- function(source, target, unit = NULL) {` | `@export` |
| `R/age-scheme-registry.R:1` | `NULL` | `@name age_scheme_registry` |
| `R/age-scheme-registry.R:51` | `age_schemes <- function() {` | `@rdname age_scheme_registry; @export` |
| `R/age-scheme-registry.R:75` | `get_age_scheme <- function(id) {` | `@rdname age_scheme_registry; @export` |
| `R/Age_calculation.r:6` | `calculate_age <- function(start,` | `@export` |
| `R/Age_calculation.r:163` | `calc_age <- function(start,` | `@export` |
| `R/Age_calculation.r:199` | `calc_year <- function(start, end, leap_day = "mar1"){` | `@noRd` |
| `R/Age_calculation.r:233` | `age.cat <- function(.ages, .lower = 0, .upper = 80, .by = 10,` | `@export` |
| `R/Age_calculation.r:257` | `categorize_age <- function(ages, lower = 0, upper = 80, by = 10,` | `@rdname calculate_age; @export` |
| `R/Age_calculation.r:369` | `age_auto_unit <- function(birth, event, allowed_units = c("day", "month", "year")) {` | `@export` |
| `R/Age_calculation.r:437` | `age_cat <- function(ages, lower = 0, upper = 80, by = 10,` | `@export` |
| `R/age-scheme-class.R:1` | `age_scheme <- function(intervals, id, name, allow_overlap = FALSE,` | `@export` |
| `R/age-scheme-class.R:188` | `is_age_scheme <- function(x) inherits(x, "agecraft_scheme")` | `@rdname age_scheme; @export` |
| `R/age-scheme-class.R:193` | `scheme_intervals <- function(x) {` | `@rdname age_scheme; @export` |
| `R/age-scheme-class.R:199` | `validate_age_scheme <- function(x) {` | `@rdname age_scheme; @export` |
| `R/age-scheme-methods.R:1` | `NULL` | `@name age_scheme_methods` |
| `R/age-scheme-methods.R:40` | `print.agecraft_scheme <- function(x, ...) {` | `@rdname age_scheme_methods; @export` |
| `R/age-scheme-methods.R:57` | `summary.agecraft_scheme <- function(object, ...) {` | `@rdname age_scheme_methods; @export` |
| `R/age-scheme-methods.R:72` | `print.agecraft_summary_scheme <- function(x, ...) {` | `@rdname age_scheme_methods; @export` |
| `R/age-scheme-methods.R:94` | `as.data.frame.agecraft_scheme <- function(x, row.names = NULL, optional = FALSE, ...) {` | `@rdname age_scheme_methods; @export` |
| `R/age-accessors.R:1` | `age_intervals <- function(x, ...) UseMethod("age_intervals")` | `@export` |
| `R/age-accessors.R:30` | `age_intervals.default <- function(x, ...) {` | `@rdname age_intervals; @exportS3Method` |
| `R/age-accessors.R:38` | `age_intervals.agecraft_interval <- function(x, ...) {` | `@rdname age_intervals; @exportS3Method` |
| `R/age-accessors.R:46` | `age_intervals.agecraft_group <- function(x, ...) {` | `@rdname age_intervals; @exportS3Method` |
| `R/age-accessors.R:54` | `age_intervals.agecraft_scheme <- function(x, ...) {` | `@rdname age_intervals; @exportS3Method` |
| `R/age-scheme-replace.R:59` | ``$<-.agecraft_scheme` <- function(x, name, value) {` | `@rdname age_scheme; @export` |
| `R/age-scheme-replace.R:66` | ``$<-.agecraft_interval_scheme` <- function(x, name, value) {` | `@rdname age_scheme; @export` |
| `R/age-scheme-replace.R:72` | ``[[<-.agecraft_scheme` <- function(x, ..., value) {` | `@rdname age_scheme; @export` |
| `R/age-scheme-replace.R:80` | ``[[<-.agecraft_interval_scheme` <- function(x, ..., value) {` | `@rdname age_scheme; @export` |
| `R/age-scheme-replace.R:98` | ``[<-.agecraft_scheme` <- function(x, i, ..., value) {` | `@rdname age_scheme; @export` |
| `R/age-scheme-replace.R:105` | ``[<-.agecraft_interval_scheme` <- function(x, i, ..., value) {` | `@rdname age_scheme; @export` |
| `R/age-summaries.R:1` | `summary.agecraft_age <- function(object, ..., digits = NULL, quantile.type = 7, maxsum = 7L) {` | `@exportS3Method` |
| `R/age-summaries.R:43` | `format.agecraft_summary_age <- function(x, ..., digits = attr(x, "digits") %&#124;&#124;% 3L) {` | `@rdname summary.agecraft_age; @exportS3Method` |
| `R/age-summaries.R:53` | `print.agecraft_summary_age <- function(x, ..., digits = attr(x, "digits") %&#124;&#124;% 3L) {` | `@rdname summary.agecraft_age; @exportS3Method` |
| `R/age-summaries.R:65` | `summary.agecraft_interval <- function(object, ..., digits = NULL, maxsum = 7L) {` | `@exportS3Method` |
| `R/age-summaries.R:117` | `format.agecraft_summary_interval <- function(x, ..., digits = attr(x, "digits") %&#124;&#124;% 3L) {` | `@rdname summary.agecraft_interval; @exportS3Method` |
| `R/age-summaries.R:130` | `print.agecraft_summary_interval <- function(x, ...) {` | `@rdname summary.agecraft_interval; @exportS3Method` |
| `R/agecraft-package.R:1` | `"_PACKAGE"` | `@keywords internal` |
| `R/agecraft-package.R:83` | `NULL` | `` |
| `R/age-scheme-format.R:1` | `format.agecraft_scheme <- function(x, ...) {` | `@exportS3Method` |

## Generated topics and help aliases

| Topic | Aliases |
| --- | --- |
| `age` | `age`, `is_age`, `as_age` |
| `age.cat` | `age.cat` |
| `age_auto_unit` | `age_auto_unit` |
| `age_cat` | `age_cat` |
| `age_group` | `age_group`, `is_age_group`, `group_intervals` |
| `age_group-class` | `age_group-class` |
| `age_interval` | `age_interval` |
| `age_interval_to_char` | `age_interval_to_char` |
| `age_intervals` | `age_intervals`, `age_intervals.default`, `age_intervals.agecraft_interval`, `age_intervals.agecraft_group`, `age_intervals.agecraft_scheme` |
| `age_scheme` | `age_scheme`, `agecraft_scheme`, `agecraft_interval_scheme`, `is_age_scheme`, `scheme_intervals`, `validate_age_scheme`, `$<-.agecraft_scheme`, `$<-.agecraft_interval_scheme`, `[[<-.agecraft_scheme`, `[[<-.agecraft_interval_scheme`, `[<-.agecraft_scheme`, `[<-.agecraft_interval_scheme` |
| `age_scheme_methods` | `age_scheme_methods`, `print.agecraft_scheme`, `summary.agecraft_scheme`, `print.agecraft_summary_scheme`, `as.data.frame.agecraft_scheme` |
| `age_scheme_registry` | `age_scheme_registry`, `age_schemes`, `get_age_scheme` |
| `agecraft-classes` | `agecraft-classes` |
| `agecraft-package` | `agecraft`, `agecraft-package` |
| `as.character.agecraft_age` | `format.agecraft_age`, `as.character.agecraft_age` |
| `as.character.agecraft_interval` | `as.character.agecraft_interval` |
| `as.data.frame.agecraft_interval` | `as.data.frame.agecraft_interval` |
| `as.factor.agecraft_interval` | `as.factor.agecraft_interval` |
| `as.ordered.agecraft_interval` | `as.ordered.agecraft_interval` |
| `as_age_interval` | `is_age_interval`, `as_age_interval`, `as_age_interval.factor`, `as_age_interval.character`, `as_age_interval.integer`, `as_age_interval.double`, `as_age_interval.ivs_iv`, `as_age_interval.agecraft_interval` |
| `calc_age` | `calc_age` |
| `calculate_age` | `calculate_age`, `categorize_age` |
| `categorize_age_from_dates` | `categorize_age_from_dates` |
| `classify_age_scheme` | `classify_age_scheme` |
| `compare_age_intervals` | `compare_age_intervals` |
| `format.agecraft_scheme` | `format.agecraft_scheme` |
| `has_overlaps` | `has_overlaps`, `has_overlaps.agecraft_interval`, `has_overlaps.agecraft_scheme`, `has_overlaps.agecraft_interval_scheme` |
| `import_mudnester_scheme` | `import_mudnester_scheme`, `mudnester_catalogue` |
| `map_age_intervals` | `map_age_intervals` |
| `new_age_interval` | `new_age_interval` |
| `summary.agecraft_age` | `summary.agecraft_age`, `format.agecraft_summary_age`, `print.agecraft_summary_age` |
| `summary.agecraft_interval` | `summary.agecraft_interval`, `format.agecraft_summary_interval`, `print.agecraft_summary_interval` |
| `toBibtex.agecraft_scheme` | `toBibtex.agecraft_scheme`, `toBibtex.agecraft_interval_scheme` |
| `units.agecraft` | `units.agecraft`, `units.agecraft_age`, `units.agecraft_interval`, `units.agecraft_group`, `units.agecraft_scheme` |
| `valid_age_interval_symbol` | `valid_age_interval_symbol` |

## Namespace baseline

All directives are compared byte-for-byte after roxygen regeneration.

```r
# Generated by roxygen2: do not edit by hand

S3method("$<-",agecraft_interval_scheme)
S3method("$<-",agecraft_scheme)
S3method("[",agecraft_group)
S3method("[<-",agecraft_group)
S3method("[<-",agecraft_interval_scheme)
S3method("[<-",agecraft_scheme)
S3method("[[",agecraft_group)
S3method("[[<-",agecraft_group)
S3method("[[<-",agecraft_interval_scheme)
S3method("[[<-",agecraft_scheme)
S3method("levels<-",agecraft_group)
S3method(Ops,agecraft_group)
S3method(age_intervals,agecraft_group)
S3method(age_intervals,agecraft_interval)
S3method(age_intervals,agecraft_scheme)
S3method(age_intervals,default)
S3method(as.character,agecraft_age)
S3method(as.character,agecraft_group)
S3method(as.data.frame,agecraft_interval)
S3method(as.data.frame,agecraft_scheme)
S3method(as.double,agecraft_age)
S3method(as.factor,agecraft_group)
S3method(as.integer,agecraft_age)
S3method(as.integer,agecraft_group)
S3method(as.ordered,agecraft_group)
S3method(as_age,agecraft_age)
S3method(as_age,default)
S3method(as_age,numeric)
S3method(as_age,units)
S3method(as_age_interval,agecraft_interval)
S3method(as_age_interval,character)
S3method(as_age_interval,double)
S3method(as_age_interval,factor)
S3method(as_age_interval,integer)
S3method(as_age_interval,ivs_iv)
S3method(base::`names<-`,agecraft_interval)
S3method(base::as.character,agecraft_interval)
S3method(base::as.integer,agecraft_interval)
S3method(base::names,agecraft_interval)
S3method(base::units,agecraft_age)
S3method(base::units,agecraft_group)
S3method(base::units,agecraft_interval)
S3method(base::units,agecraft_scheme)
S3method(c,agecraft_group)
S3method(droplevels,agecraft_group)
S3method(format,agecraft_age)
S3method(format,agecraft_group)
S3method(format,agecraft_interval)
S3method(format,agecraft_scheme)
S3method(format,agecraft_summary_age)
S3method(format,agecraft_summary_interval)
S3method(generics::as.factor,agecraft_interval)
S3method(generics::as.ordered,agecraft_interval)
S3method(has_overlaps,agecraft_interval)
S3method(has_overlaps,agecraft_interval_scheme)
S3method(has_overlaps,agecraft_scheme)
S3method(ivs::iv_restore,agecraft_interval)
S3method(print,agecraft_group)
S3method(print,agecraft_interval)
S3method(print,agecraft_scheme)
S3method(print,agecraft_summary_age)
S3method(print,agecraft_summary_interval)
S3method(print,agecraft_summary_scheme)
S3method(rep,agecraft_group)
S3method(stats::median,agecraft_age)
S3method(stats::relevel,agecraft_group)
S3method(stats::reorder,agecraft_group)
S3method(summary,agecraft_age)
S3method(summary,agecraft_interval)
S3method(summary,agecraft_scheme)
S3method(toBibtex,agecraft_interval_scheme)
S3method(toBibtex,agecraft_scheme)
S3method(vctrs::vec_arith,agecraft_age)
S3method(vctrs::vec_arith.numeric,agecraft_age)
S3method(vctrs::vec_cast,agecraft_age.agecraft_age)
S3method(vctrs::vec_cast,agecraft_group.agecraft_group)
S3method(vctrs::vec_cast,agecraft_interval.agecraft_interval)
S3method(vctrs::vec_cast,agecraft_interval.ivs_iv)
S3method(vctrs::vec_cast,double.agecraft_age)
S3method(vctrs::vec_cast,ivs_iv.agecraft_interval)
S3method(vctrs::vec_math,agecraft_age)
S3method(vctrs::vec_proxy,agecraft_group)
S3method(vctrs::vec_proxy,agecraft_interval)
S3method(vctrs::vec_proxy_compare,agecraft_interval)
S3method(vctrs::vec_proxy_equal,agecraft_interval)
S3method(vctrs::vec_ptype,agecraft_group)
S3method(vctrs::vec_ptype,agecraft_interval)
S3method(vctrs::vec_ptype2,agecraft_age.agecraft_age)
S3method(vctrs::vec_ptype2,agecraft_group.agecraft_group)
S3method(vctrs::vec_ptype2,agecraft_group.character)
S3method(vctrs::vec_ptype2,agecraft_group.factor)
S3method(vctrs::vec_ptype2,agecraft_group.ordered)
S3method(vctrs::vec_ptype2,agecraft_interval.agecraft_interval)
S3method(vctrs::vec_ptype2,agecraft_interval.double)
S3method(vctrs::vec_ptype2,agecraft_interval.ivs_iv)
S3method(vctrs::vec_ptype2,character.agecraft_group)
S3method(vctrs::vec_ptype2,double.agecraft_interval)
S3method(vctrs::vec_ptype2,factor.agecraft_group)
S3method(vctrs::vec_ptype2,ivs_iv.agecraft_interval)
S3method(vctrs::vec_ptype2,ordered.agecraft_group)
S3method(vctrs::vec_ptype_abbr,agecraft_age)
S3method(vctrs::vec_ptype_abbr,agecraft_group)
S3method(vctrs::vec_ptype_abbr,agecraft_interval)
S3method(vctrs::vec_ptype_finalise,agecraft_interval)
S3method(vctrs::vec_ptype_full,agecraft_age)
S3method(vctrs::vec_ptype_full,agecraft_group)
S3method(vctrs::vec_ptype_full,agecraft_interval)
S3method(vctrs::vec_restore,agecraft_age)
S3method(vctrs::vec_restore,agecraft_group)
S3method(vctrs::vec_restore,agecraft_interval)
S3method(vec_arith.agecraft_age,agecraft_age)
S3method(vec_arith.agecraft_age,default)
S3method(vec_arith.agecraft_age,numeric)
export(age)
export(age.cat)
export(age_auto_unit)
export(age_cat)
export(age_group)
export(age_interval)
export(age_interval_to_char)
export(age_intervals)
export(age_scheme)
export(age_schemes)
export(as_age)
export(as_age_interval)
export(calc_age)
export(calculate_age)
export(categorize_age)
export(categorize_age_from_dates)
export(classify_age_scheme)
export(compare_age_intervals)
export(get_age_scheme)
export(group_intervals)
export(has_overlaps)
export(import_mudnester_scheme)
export(is_age)
export(is_age_group)
export(is_age_interval)
export(is_age_scheme)
export(map_age_intervals)
export(mudnester_catalogue)
export(scheme_intervals)
export(valid_age_interval_symbol)
export(validate_age_scheme)
importFrom(Rcpp,evalCpp)
importFrom(generics,
  as.factor,
  as.ordered
)
importFrom(ivs,
  iv,
  iv_end,
  iv_start
)
importFrom(purrr,
  attr_getter,
  compose,
  pluck
)
importFrom(rlang,"%||%")
importFrom(stringr,
  regex,
  str_detect,
  str_extract,
  str_replace,
  str_to_lower,
  str_trim
)
importFrom(utils,toBibtex)
importFrom(vctrs,field)
useDynLib(agecraft, .registration = TRUE)
```

## Consolidation decisions

* `age-methods`: measured-age display, coercion and numerical summaries.
* `age_interval-methods`: interval display, factor coercion, endpoint tables and coverage summaries.
* `age_group-class`: assignment invariants and specialized factor/subsetting behavior.
* `age_scheme_methods`: scheme inspection, formatting and recorded citation export. Validated replacement and ancestry remain with `age_scheme`.
* `units.agecraft`, `age_intervals`, and `has_overlaps` remain shared generic topics, linked from class references.
* Routine methods and internal vctrs/ivs interoperability methods use `@noRd` while retaining registration tags. Existing method aliases move with their documented contracts.
* There is no separate mixed-age-scheme class or constructor in this revision. Schemes use one coordinate unit; mixed-unit observations require the documented conversion/date-classification workflows. The shared `agecraft_interval_scheme` parent is covered alongside age schemes.
* `agecraft-classes` remains the conceptual entry point. Public exports, signatures, class representations and executable R expressions are unchanged.

## Verification

- Generated help with `devtools::document()` and checked the regenerated diff.
  The two existing private-method export-tag diagnostics in `interval-scheme.R`
  remain; no registrations were added to silence them.
- Compared NAMESPACE byte-for-byte: all 31 exports and 113 S3 registrations are
  unchanged, as are imports and native registration.
- Parsed every R source file before and after with `keep.source = FALSE`:
  all expression trees are identical, including function signatures.
- Parsed all generated Rd files: all 83 baseline help aliases are retained,
  there are no duplicate aliases, and every public export has help coverage.
  Generated topics decrease from 35 to 27.
- `devtools::test()` completed with 7,398 passing assertions, no failures or
  warnings, and one skip because optional mudnester is not installed.
- `devtools::check(document = FALSE, manual = FALSE, cran = FALSE)` ran
  R CMD build and R CMD check, including installed tests, examples and vignette
  rebuilding: zero errors, warnings or notes. The final help-layout check
  also passed with zero errors, warnings or notes, using `args = "--no-tests"`
  after comment-only section placement edits.
  `_R_CHECK_FORCE_SUGGESTS_=false` permits the absent optional
  suggestion. PDF manual generation was disabled.
- `pkgdown::build_site()` built the complete site, including all articles and
  Quarto background pages. `pkgdown::build_reference(lazy = FALSE)` then
  regenerated the final reference after editorial review. Build output and
  caches were directed to `/tmp/agecraft-doc-refactor`; generated source-tree
  Quarto cache/assets were removed or restored before the final package check.
- Inspected generated HTML for the workflow reference index, the four class
  method/contract topics and the affected articles. Checked local links and
  anchors across all reference pages and the three affected articles: none
  are broken. Browser file-URL policy prevented visual browser inspection;
  the inspection used parsed generated HTML.

Validation logs and site preview are in `/tmp/agecraft-doc-refactor/`:
`tests.log`, `check.log`, `check-clean.log`, `check-layout.log`, `pkgdown.log`,
`reference-final.log`, `site-inspection.log`, and `site-reviewed/reference/index.html`.

## Integration into main — development version 0.1.0.9015

Merge inputs: main `10f5bec` and documentation branch `309d0b6`. Main already
contains mixed-unit duration schemes, elapsed-age optimizations, precomputed
Getting Started content, and the R-devel `validRN` data-frame argument. Retain
those implementations and advance the combined version beyond main's 0.1.0.9014.

Resolve the endpoint-table conflict by combining the consolidated documentation
with main's complete function body and `validRN` argument. Regenerate all help
and NAMESPACE from roxygen; do not merge generated namespace directives by hand.
Mixed-scheme print, format and data-frame methods share `age_scheme_methods`,
which describes original-band columns, saved conversion rules and normalized day
coordinates. Add mixed-scheme navigation to the reference index and class overview.

The incoming branch also includes the earlier `66010c0` registry simplification,
which removes `list_age_schemes()` in favor of `age_schemes()`. The integration
therefore has 33 exports instead of main's 34. Retain main's release API fixture
and remove only that export and its formals; retain every method signature and
class hierarchy. Update combined historical-export assertions and replace the
mixed-registry catalog assertions with equivalent scheme-summary assertions.
Preserve the precomputed Getting Started guide while replacing its obsolete
catalog listing with `names(age_schemes())`.

Verification against main confirms that all R expression trees are identical
except the incoming registry simplification. All 116 S3 registrations are
unchanged, all 33 exports are documented, and existing help aliases are retained
except the intentionally removed `list_age_schemes` alias. The complete
development suite passed 7,678 assertions, zero failures/warnings, and one
optional mudnester skip. The complete pkgdown site built; reference and affected
article links/anchors have no broken local targets. Generated Quarto cache and
website assets were cleaned from the source tree before package check.

Integration logs: `/tmp/agecraft-main-doc-merge-tests.log`,
`/tmp/agecraft-main-doc-merge-check.log`, `/tmp/agecraft-main-doc-merge-site.log`,
`/tmp/agecraft-main-doc-merge-inspect.log`, and
`/tmp/agecraft-main-doc-merge-roxygen.log`.

Full integration package check completed Status: OK with zero errors, warnings
or notes, including 7,678 installed-suite assertions, examples and all vignette
builds/rebuilds. PDF manual generation was disabled; the optional unavailable
mudnester suggestion was permitted with `_R_CHECK_FORCE_SUGGESTS_=false`.
`git diff --check` and the staged conflict/whitespace review passed.
