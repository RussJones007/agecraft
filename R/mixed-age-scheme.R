#' Mixed-unit age schemes and their duration rules
#'
#' @name agecraft_mixed_scheme
#' @description
#' An `agecraft_mixed_scheme` preserves the original endpoints and units of age
#' groups while storing their classification intervals in elapsed days. It
#' inherits from [agecraft_scheme] and `agecraft_interval_scheme` and keeps its
#' source `bands` and saved `conversion_rules` alongside the day intervals. Use
#' [mixed_age_scheme()] to create one.
#'
#' @section Fixed-duration conversion and classification:
#' Constructing this class explicitly chooses fixed-duration conversion,
#' including approximate months and years. It does not define a month as 30
#' days unless the supplied rules say so. Default factors come from units;
#' they are saved and reused without consulting a later conversion database.
#' These factors describe elapsed durations, not calendar anniversaries.
#' Converting an age already   calculated in calendar months or years cannot
#' recover elapsed time exactly.
#'
#'   [categorize_age()] and [classify_age_scheme()] use the stored rules
#' without   requiring `allow_approx = TRUE` again. `convert_units = "none"`
#' still   requires day observations; both conversion directions remain
#' supported.   Floating-point boundary effects remain possible. For consistent
#' coordinates,   retain elapsed-day ages and use `convert_units = "none"`.
#' [categorize_age_from_dates()] calculates elapsed days. It retains neither
#' birth dates nor reference dates. Existing ordinary scheme defaults are
#' unchanged.
#' @section Inspection and editing:
#' [interval_definitions()] and [units()] expose normalized day
#' coordinates. Keep the scheme separately: assignments retain normalized
#' intervals, not original bands or the conversion policy. Inspection and
#' export formats are described below.
#'
#' When you replace `bands` or `conversion_rules`, the scheme rebuilds its day
#' intervals, recalculates completeness, and records the change as a
#' derivative. To change the boundaries, edit `bands`. Direct replacement of
#' `intervals` is rejected. Batch replacement can update bands, rules, and
#' domain together in one validated change. Other metadata edits follow
#' [agecraft_scheme]. Serialization preserves factors and source bands;
#' validation checks their agreement with normalized intervals without repair.
#' Reconstructing with `age_scheme(interval_definitions(x), ...)` deliberately drops
#' source units and fixed-duration policy, producing an ordinary day scheme.
#' @section Display and inspection:
#' `print(x)` validates the mixed scheme and shows its original bands and saved
#' fixed-duration policy, invisibly returning `x`. Printing currently ignores
#' dots. `format(x, ...)` uses the ordinary scheme description and appends
#' `[mixed units; fixed_duration]`; dots must be empty.
#'
#' `summary(x)` includes original `bands` and `conversion_rules` alongside the
#' ordinary scheme coverage, provenance and ancestry fields. Coverage and units
#' refer to normalized days. `units(x)` returns symbolic day units after scheme
#' validation; neither operation reconstructs source units from assignments.
#'
#' `as.data.frame(x, row.names = NULL, optional = FALSE, ...)` adds
#' `original_start`, `original_end`, `original_start_unit` and
#' `original_end_unit` to the ordinary scheme table's normalized bounds. Row
#' names and optional column-name checking follow [agecraft_scheme]; dots are
#' currently ignored. The `scheme_metadata` attribute includes original bands
#' and conversion rules, but table operations can discard it. Retain the scheme
#' separately from exported tables and categorical assignments.
#'
#' Citation export and validated metadata replacement follow [agecraft_scheme].
#' Edits to bands or saved rules rebuild normalized intervals and track
#' ancestry; direct replacement of normalized intervals is rejected. These
#' inspection operations do not certify an external source or change saved
#' conversion rules.
#' @seealso [mixed_age_scheme()] for construction; [agecraft_scheme] for inherited
#'   inspection, editing, and attribution; [agecraft_interval] for normalized
#' interval behavior; [categorize_age()] and [classify_age_scheme()] for
#' classification.
#' @examples
#' bands <- data.frame(
#'   start = c(0, 7, 28, 6, 1), end = c(7, 28, 6, 1, Inf),
#'   start_unit = c("day", "day", "day", "month", "year"),
#'   end_unit = c("day", "day", "month", "year", "year"),
#'   label = c("Early neonatal", "Late neonatal", "Young infant",
#'             "Older infant", "One year and older")
#' )
#' bands # Original bounds use several units.
#' s <- mixed_age_scheme(bands, "example_mixed", "Illustrative duration bands",
#'                       domain = c(0, Inf))
#' s
#' s$conversion_rules$factors
#' interval_definitions(s) # Classification uses these normalized day intervals.
#' ages <- age(c(0, 7, 28, 200, 400), unit = "day")
#' ages
#' age_group(ages, by = s)
#' as.data.frame(s)
NULL

#' Create age schemes with mixed endpoint units
#'
#' Use `mixed_age_scheme()` to define age groups whose endpoints use different
#' time units. The result keeps the original definitions and stores classification
#' intervals on a common elapsed-day scale. This is useful for duration-based neonatal,
#' infant, and adult groups when you will not retain birth dates.
#'
#' See [agecraft_mixed_scheme] for saved conversion rules, classification,
#' inspection, and editing.
#' @param bands A base data frame with exactly `start`, `end`, `start_unit`,
#'   `end_unit` and `label` columns, in that order. Each row defines a left-closed,
#'   right-open band. Endpoints are nonnegative numbers; only ends may be Inf.
#'   Units are supported simple time units or aliases. Labels must be unique
#'   and nonblank. Different endpoint units are permitted within a band.
#' @param id,name Scheme identifier and title, as in [age_scheme()].
#' @param conversion_rules NULL to capture fixed-duration conversion factors
#'   from the installed units package, or a previously saved conversion-rules
#'   list. The list has `policy = "fixed_duration"`, `unit = "day"`, a named
#'   positive numeric `factors` vector in second-through-year order giving days
#'   per unit (day must equal one), and nonblank `provider` and
#'   `provider_version` strings. Explicit alternative factors are supported;
#'   they define a single consistent scale, not pair-specific conversion rules.
#' @param ... Scheme metadata and validation arguments passed to [age_scheme()],
#'   including `allow_overlap`, `domain`, provenance and warning preferences.
#'   Domain bounds are always in normalized days.
#' @param x An object to identify.
#' @return `mixed_age_scheme()` returns an `agecraft_mixed_scheme` subclass of
#'   `agecraft_scheme` and `agecraft_interval_scheme`. `is_mixed_age_scheme()`
#'   returns a logical scalar. The scheme stores `bands` and `conversion_rules`
#'   separately from its normalized `agecraft_interval` definitions.
#' @details
#' Constructing this class chooses fixed-duration conversion, including
#' approximate durations for months and years. Default conversion factors come
#' from the installed units package and are saved with the scheme. A month is
#' not assumed to be 30 days unless the supplied rules specify that factor.
#' A calendar age already expressed in months or years cannot generally be
#' converted back to exact elapsed days.
#'
#' [categorize_age()] and [classify_age_scheme()] reuse the saved rules without
#' requiring `allow_approx = TRUE` again. `convert_units = "none"` requires day
#' observations. [categorize_age_from_dates()] calculates elapsed days and does
#' not retain the dates. Ordinary schemes keep their existing conversion defaults.
#' @seealso [agecraft_mixed_scheme] for the class and supported operations;
#'   [age_scheme()] for metadata arguments and ordinary schemes.
#' @examples
#' bands <- data.frame(
#'   start = c(0, 7, 28, 6, 1), end = c(7, 28, 6, 1, Inf),
#'   start_unit = c("day", "day", "day", "month", "year"),
#'   end_unit = c("day", "day", "month", "year", "year"),
#'   label = c("Early neonatal", "Late neonatal", "Young infant",
#'             "Older infant", "One year and older")
#' )
#' bands # Original bounds use several units.
#' s <- mixed_age_scheme(bands, "example_mixed", "Illustrative duration bands",
#'                       domain = c(0, Inf))
#' s
#' s$conversion_rules$factors
#' interval_definitions(s) # Classification uses these normalized day intervals.
#' ages <- age(c(0, 7, 28, 200, 400), unit = "day")
#' ages
#' age_group(ages, by = s)
#' as.data.frame(s)
#' @export
mixed_age_scheme <- function(bands, id, name, conversion_rules = NULL, ...) {
  if (is.null(conversion_rules)) conversion_rules <- mixed_scheme_default_rules()
  bands <- mixed_scheme_bands(bands)
  intervals <- mixed_scheme_intervals(bands, conversion_rules)
  x <- age_scheme(intervals, id, name, ...)
  fields <- unclass(x)
  fields$bands <- bands
  fields$conversion_rules <- conversion_rules
  class(fields) <- c("agecraft_mixed_scheme", class(x))
  fields
}

#' @rdname mixed_age_scheme
#' @export
is_mixed_age_scheme <- function(x) inherits(x, "agecraft_mixed_scheme")

mixed_scheme_units <- function() {
  c("second", "minute", "hour", "day", "week", "month", "year")
}

mixed_scheme_default_rules <- function() {
  factors <- vapply(mixed_scheme_units(), function(unit) {
    age_convert_values(1, unit, "day")
  }, numeric(1))
  list(policy = "fixed_duration", unit = "day", factors = factors,
       provider = "units", provider_version = as.character(utils::packageVersion("units")))
}

mixed_scheme_validate_rules <- function(rules) {
  if (!is.list(rules) || is.object(rules) ||
      !identical(names(rules), c("policy", "unit", "factors", "provider", "provider_version")) ||
      !identical(rules$policy, "fixed_duration") || !identical(rules$unit, "day")) {
    age_abort("conversion_rules must specify a fixed_duration policy in day coordinates")
  }
  f <- rules$factors
  if (!is.numeric(f) || is.object(f) || !is.null(dim(f)) ||
      !identical(names(f), mixed_scheme_units()) || anyNA(f) ||
      any(!is.finite(f) | f <= 0) || f[["day"]] != 1) {
    age_abort("conversion_rules factors must be positive days per supported unit, with day = 1")
  }
  for (field in c("provider", "provider_version")) {
    value <- rules[[field]]
    if (!is.character(value) || length(value) != 1L || is.na(value) || !nzchar(trimws(value))) {
      age_abort("conversion_rules ", field, " must be a nonblank string")
    }
  }
  invisible(rules)
}

mixed_scheme_bands <- function(bands) {
  if (!identical(class(bands), "data.frame") ||
      !identical(names(bands), c("start", "end", "start_unit", "end_unit", "label")) ||
      !nrow(bands)) {
    age_abort("bands must be a nonempty data.frame with start, end, start_unit, end_unit and label columns")
  }
  for (field in c("start", "end")) {
    value <- bands[[field]]
    if (!is.numeric(value) || is.object(value) || !is.null(dim(value)) ||
        anyNA(value) || any(value < 0) ||
        (field == "start" && any(!is.finite(value)))) {
      age_abort("bands ", field, " must contain nonnegative numeric endpoints without missing values")
    }
    bands[[field]] <- as.double(value)
  }
  for (field in c("start_unit", "end_unit", "label")) {
    value <- bands[[field]]
    if (!is.character(value) || !is.null(dim(value)) || anyNA(value) || any(!nzchar(trimws(value)))) {
      age_abort("bands ", field, " must contain nonblank strings")
    }
    if (field != "label") bands[[field]] <- vapply(value, validate_age_unit, character(1), USE.NAMES = FALSE)
  }
  if (anyDuplicated(bands$label)) age_abort("bands require unique nonblank labels")
  rownames(bands) <- NULL
  bands
}

mixed_scheme_intervals <- function(bands, rules) {
  mixed_scheme_validate_rules(rules)
  start <- unname(rules$factors[bands$start_unit]) * bands$start
  end <- unname(rules$factors[bands$end_unit]) * bands$end
  if (any(!is.finite(start)) || any(is.finite(bands$end) & !is.finite(end))) {
    age_abort("Converted band endpoints overflow the day coordinate")
  }
  g <- age_interval(start, end, unit = "day")
  names(g) <- bands$label
  g
}

# Keep the ordinary scheme schema and validator unchanged for all other classes.
mixed_scheme_base <- function(x) {
  fields <- unclass(x)
  fields[c("bands", "conversion_rules")] <- NULL
  class(fields) <- c("agecraft_scheme", "agecraft_interval_scheme")
  fields
}

mixed_scheme_assess <- function(x) {
  base <- mixed_scheme_base(x)
  if (!identical(names(x), c(names(base), "bands", "conversion_rules"))) {
    age_abort("Mixed schemes require bands and conversion_rules metadata")
  }
  bands <- mixed_scheme_bands(x$bands)
  if (!identical(bands, x$bands)) age_abort("Stored bands must use normalized units and endpoints")
  expected <- mixed_scheme_intervals(bands, x$conversion_rules)
  if (!identical(age_scheme_definition(list(intervals = expected, allow_overlap = x$allow_overlap,
                                           domain = x$domain)), age_scheme_definition(base))) {
    age_abort("Normalized intervals do not agree with bands and conversion_rules")
  }
  age_scheme_assess(base)
}

#' @noRd
#' @exportS3Method NULL
interval_scheme_definition_key.agecraft_mixed_scheme <- function(x, data) {
  list(normalized = age_scheme_definition(data), bands = data$bands,
       conversion_rules = data$conversion_rules)
}

#' @noRd
#' @export
print.agecraft_mixed_scheme <- function(x, ...) {
  validate_age_scheme(x)
  cat("<mixed_age_scheme:", x$id, ">", x$name, "\n")
  cat("Policy: fixed_duration | Coordinate: day | Groups:", nrow(x$bands), "\n")
  print(x$bands, row.names = FALSE)
  invisible(x)
}

#' @noRd
#' @export
format.agecraft_mixed_scheme <- function(x, ...) {
  paste0(format.agecraft_scheme(x, ...), " [mixed units; fixed_duration]")
}

#' @noRd
#' @export
as.data.frame.agecraft_mixed_scheme <- function(x, row.names = NULL, optional = FALSE, ...) {
  out <- as.data.frame.agecraft_scheme(x, row.names = row.names, optional = optional, ...)
  for (field in c("start", "end", "start_unit", "end_unit")) {
    out[[paste0("original_", field)]] <- x$bands[[field]]
  }
  out
}

# Frozen factors define one coordinate; ratios also govern observation conversion.
mixed_scheme_convert <- function(values, from, to, rules) {
  if (identical(from, to)) return(as.numeric(values))
  scale <- unname(rules$factors[[from]] / rules$factors[[to]])
  result <- scale * as.numeric(values)
  if (any(is.finite(values) & !is.finite(result))) {
    age_abort("Age conversion overflows the fixed-duration coordinate")
  }
  result
}

mixed_scheme_align <- function(ages, intervals, from, to, direction, rules) {
  if (direction == "age_to_group") {
    if (inherits(ages, "ivs_iv")) {
      converted <- ivs::iv(
        mixed_scheme_convert(ivs::iv_start(ages), from, to, rules),
        mixed_scheme_convert(ivs::iv_end(ages), from, to, rules))
    } else {
      converted <- mixed_scheme_convert(as.numeric(ages), from, to, rules)
    }
    return(list(age = converted, intervals = intervals, haystack = intervals))
  }
  haystack <- ivs::iv(
    mixed_scheme_convert(ivs::iv_start(intervals), to, from, rules),
    mixed_scheme_convert(ivs::iv_end(intervals), to, from, rules))
  list(age = ages, intervals = intervals, haystack = haystack)
}
