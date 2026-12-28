#' Mixed-unit age schemes and their duration rules
#'
#' @name agecraft_mixed_scheme
#' @description
#' An `agecraft_mixed_scheme` preserves the original endpoints and units of age
#' groups while storing their classification intervals in elapsed days. It
#' inherits from [agecraft_scheme] and `agecraft_interval_scheme` and keeps its
#' source `bands` and saved `conversion_rules` alongside the day intervals. Use
#' [mixed_age_scheme()] to create one from named cut points or explicit bands.
#' Category labels describe completed ages or explicit right-open ranges; the
#' stored boundaries always determine membership.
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
#' @param bands NULL when using `by`, or a base data frame with exactly
#'   `start`, `end`, `start_unit`,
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
#' @param by A named numeric vector of at least two cut points for contiguous
#'   bands. Names identify time units, not category labels; repeated names are
#'   expected. Values must be nonnegative and nonmissing, with positive Inf
#'   allowed only at the final cut. Cuts must increase strictly after conversion
#'   using the saved rules; numeric values in different units need not increase.
#'   Supply exactly one of `bands` or `by`. Supply the new arguments as
#'   `by =` and `labels =`.
#' @param labels Optional unique, nonmissing, nonblank character labels, one per
#'   consecutive pair of cuts. Only supported with `by`. NULL generates labels
#'   from the original boundary values and units.
#' @param x An object to identify.
#' @return `mixed_age_scheme()` returns an `agecraft_mixed_scheme` subclass of
#'   `agecraft_scheme` and `agecraft_interval_scheme`. `is_mixed_age_scheme()`
#'   returns a logical scalar. The scheme stores `bands` and `conversion_rules`
#'   separately from its normalized `agecraft_interval` definitions.
#' @details
#' Use `by` for contiguous bands and `bands` for gaps, overlaps or independently
#' specified boundaries. No final band is inferred: append Inf for an open end.
#'
#' Automatic labels follow completed-age formatting: `0-6 days`, `1 day`,
#' `28 days-5 months`, and `12 months+`. Finite whole-number upper bounds are
#' reduced by one in their original unit for labels only. Same-unit ranges show
#' the unit once; mixed-unit ranges show both. `[0, Inf)` is labeled `All`.
#' Fractional bounds use explicit right-open notation, such as `[0.5, 2) days`
#' or `[28 days, 2.5 months)`. This notation also replaces completed-age ranges
#' whose upper completed age would be at or below the start under the saved
#' rules. Repeated generated descriptions receive ` #1`, ` #2`, etc. suffixes
#' in input order, ensuring unique labels. Explicit labels are preserved.
#'
#' Labels do not change boundaries: `28 days-5 months` includes every age from
#' 28 days up to, but not including, 6 months. Classification always uses exact
#' left-closed, right-open intervals stored in elapsed days.
#'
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
#' infant <- mixed_age_scheme(
#'   by = c(day = 0, day = 7, day = 28, month = 6, month = 12, year = Inf),
#'   id = "infant", name = "Illustrative infant duration groups"
#' )
#' infant$bands
#' age_group(age(c(7, 28, 200), unit = "day"), by = infant)
#' mixed_age_scheme(by = c(day = 0, month = 6, year = Inf),
#'                  labels = c("Younger", "Older"),
#'                  id = "custom_labels", name = "Illustrative custom labels")
#'
#' # Use explicit bands for independently specified boundaries.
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
mixed_age_scheme <- function(bands = NULL, id, name, conversion_rules = NULL, ..., by = NULL, labels = NULL) {
  if (is.null(bands) == is.null(by)) {
    age_abort("Supply exactly one of bands or by")
  }
  if (is.null(by) && !is.null(labels)) {
    age_abort("labels is only supported with by")
  }
  if (is.null(conversion_rules)) {
    conversion_rules <- mixed_scheme_default_rules()
  }
  if (!is.null(by)) {
    bands <- mixed_scheme_cuts(by, labels, conversion_rules)
  }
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

# Translate cut points once; all subsequent operations use the existing bands.
mixed_scheme_cuts <- function(by, labels, rules) {
  if (
    !is.numeric(by) ||
      is.object(by) ||
      !is.null(dim(by)) ||
      length(by) < 2L ||
      is.null(names(by)) ||
      anyNA(by) ||
      any(by < 0) ||
      any(!is.finite(utils::head(by, -1L)))
  ) {
    age_abort(
      "by must be a named numeric vector of at least two nonnegative, nonmissing cut points; only the final cut may be Inf"
    )
  }
  units <- names(by)
  if (anyNA(units) || any(!nzchar(trimws(units)))) {
    age_abort("by must have a nonblank time unit name for every cut point")
  }
  units <- vapply(units, validate_age_unit, character(1), USE.NAMES = FALSE)
  mixed_scheme_validate_rules(rules)
  values <- as.double(by)
  days <- values * unname(rules$factors[units])
  if (any(is.finite(values) & !is.finite(days))) {
    age_abort("Converted cut points overflow the day coordinate")
  }
  if (is.unsorted(days, strictly = TRUE)) {
    age_abort("by cut points must be strictly increasing after conversion to days")
  }
  if (
    !is.null(labels) &&
      (!is.character(labels) || !is.null(dim(labels)) || length(labels) != length(by) - 1L)
  ) {
    age_abort("labels must be a character vector with one label per interval (length(by) - 1)")
  }
  bands <- data.frame(
    start = utils::head(values, -1L),
    end = utils::tail(values, -1L),
    start_unit = utils::head(units, -1L),
    end_unit = utils::tail(units, -1L)
  )
  bands$label <- if (is.null(labels)) mixed_scheme_labels(bands, rules) else unname(labels)
  bands
}

mixed_scheme_labels <- function(bands, rules) {
  unit_label <- function(value, unit) paste0(unit, if (value == 1) "" else "s")
  endpoint <- function(value, unit) paste(value, unit_label(value, unit))
  labels <- vapply(
    seq_len(nrow(bands)),
    function(i) {
      a <- bands$start[i]
      b <- bands$end[i]
      u <- bands$start_unit[i]
      v <- bands$end_unit[i]
      if (a == 0 && b == Inf) {
        return("All")
      }
      fractional <- a != trunc(a) || (is.finite(b) && b != trunc(b))
      if (u == v) {
        label <- age_interval_to_char(age_interval(a, b, unit = u))
        if (!fractional && b == Inf) {
          return(paste0(endpoint(a, u), "+"))
        }
        single <- !fractional && a == b - 1
        return(paste(label, unit_label(if (single) a else 2, u)))
      }
      # Compare the completed upper age on the saved duration scale as well.
      misleading <- is.finite(b) &&
        (b - 1) * rules$factors[[v]] <= a * rules$factors[[u]]
      if (fractional || misleading) {
        return(paste0("[", endpoint(a, u), ", ", endpoint(b, v), ")"))
      }
      if (b == Inf) {
        return(paste0(endpoint(a, u), "+"))
      }
      paste0(endpoint(a, u), "-", endpoint(b - 1, v))
    },
    character(1)
  )
  # Completed descriptions can coincide across different source units.
  make.unique(labels, sep = " #")
}

mixed_scheme_units <- function() {
  c("second", "minute", "hour", "day", "week", "month", "year")
}

mixed_scheme_default_rules <- function() {
  factors <- vapply(
    mixed_scheme_units(),
    function(unit) {
      age_convert_values(1, unit, "day")
    },
    numeric(1)
  )
  list(
    policy = "fixed_duration",
    unit = "day",
    factors = factors,
    provider = "units",
    provider_version = as.character(utils::packageVersion("units"))
  )
}

mixed_scheme_validate_rules <- function(rules) {
  if (
    !is.list(rules) ||
      is.object(rules) ||
      !identical(names(rules), c("policy", "unit", "factors", "provider", "provider_version")) ||
      !identical(rules$policy, "fixed_duration") ||
      !identical(rules$unit, "day")
  ) {
    age_abort("conversion_rules must specify a fixed_duration policy in day coordinates")
  }
  f <- rules$factors
  if (
    !is.numeric(f) ||
      is.object(f) ||
      !is.null(dim(f)) ||
      !identical(names(f), mixed_scheme_units()) ||
      anyNA(f) ||
      any(!is.finite(f) | f <= 0) ||
      f[["day"]] != 1
  ) {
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
  if (
    !identical(class(bands), "data.frame") ||
      !identical(names(bands), c("start", "end", "start_unit", "end_unit", "label")) ||
      !nrow(bands)
  ) {
    age_abort("bands must be a nonempty data.frame with start, end, start_unit, end_unit and label columns")
  }
  for (field in c("start", "end")) {
    value <- bands[[field]]
    if (
      !is.numeric(value) ||
        is.object(value) ||
        !is.null(dim(value)) ||
        anyNA(value) ||
        any(value < 0) ||
        (field == "start" && any(!is.finite(value)))
    ) {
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
  if (anyDuplicated(bands$label)) {
    age_abort("bands require unique nonblank labels")
  }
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
  if (!identical(bands, x$bands)) {
    age_abort("Stored bands must use normalized units and endpoints")
  }
  expected <- mixed_scheme_intervals(bands, x$conversion_rules)
  if (
    !identical(
      age_scheme_definition(list(intervals = expected, allow_overlap = x$allow_overlap, domain = x$domain)),
      age_scheme_definition(base)
    )
  ) {
    age_abort("Normalized intervals do not agree with bands and conversion_rules")
  }
  age_scheme_assess(base)
}

#' @noRd
#' @exportS3Method NULL
interval_scheme_definition_key.agecraft_mixed_scheme <- function(x, data) {
  list(normalized = age_scheme_definition(data), bands = data$bands, conversion_rules = data$conversion_rules)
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
  if (identical(from, to)) {
    return(as.numeric(values))
  }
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
        mixed_scheme_convert(ivs::iv_end(ages), from, to, rules)
      )
    } else {
      converted <- mixed_scheme_convert(as.numeric(ages), from, to, rules)
    }
    return(list(age = converted, intervals = intervals, haystack = intervals))
  }
  haystack <- ivs::iv(
    mixed_scheme_convert(ivs::iv_start(intervals), to, from, rules),
    mixed_scheme_convert(ivs::iv_end(intervals), to, from, rules)
  )
  list(age = ages, intervals = intervals, haystack = haystack)
}
