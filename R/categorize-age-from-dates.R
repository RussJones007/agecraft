#' Classify birth dates at reference dates
#'
#' Calculate fractional ages in a grouping definition's unit and assign them
#' to its intervals. Use this when dates are available and only category
#' assignments are needed. [age_group()] also provides this factor-output
#' workflow with a required named `reference_date`. Use this function directly
#' for matched interval output, or [categorize_age()] when ages are already known.
#'
#' @param birth_date A Date or POSIXct vector of birth dates or date-times.
#' @param reference_date Required Date or POSIXct reference dates. Supply one
#'   shared date or dates corresponding to the births. Scalar recycling follows
#'   [calculate_age()]; incompatible lengths error. No cross-product is formed.
#' @param by An `agecraft_scheme` or `agecraft_interval` definition. Numeric cut points
#'   and widths are not accepted; construct intervals explicitly first.
#' @param unit NULL to infer the unit from `by`, or one supported time-unit
#'   string. Unitless intervals require an explicit unit. A supplied unit must
#'   agree with the definition after alias normalization. No unit conversion
#'   or approximation is performed.
#' @param leap_day Yearly anniversary policy for February 29 births:
#'   `"mar1"` (default) or `"feb28"`. Applies to completed and fractional years.
#' @param multiple Policy for ages matching multiple intervals: error (default),
#'   or select the first or last in sorted interval order. See [categorize_age()].
#' @param output `"factor"` (default) for categorical assignments or `"interval"`
#'   for matched interval definitions.
#' @return An `agecraft_group` ordered-factor vector, or an `agecraft_interval` vector
#'   with `output = "interval"`, with one element per recycled date pair.
#'   Missing dates and unmatched ages produce missing assignments. Empty date
#'   pairs produce an empty result with the grouping definition retained for
#'   factor output. Dates and calculated ages are not stored in the result.
#' @details Results follow `calculate_age(..., output = "age")`, then
#'   `age_group(..., convert_units = "none")`. Fractional precision and
#'   exact left-closed, right-open interval boundaries are preserved.
#'
#'   Calendar year/month ages use civil dates in the birth time zone, ignoring
#'   time of day; finer units use elapsed time. A Date birth vector converts
#'   reference dates through `as.Date()` as in [calculate_age()]. POSIXct births
#'   require POSIXct reference dates. No current-date default is used.
#'
#'   Mixed-unit schemes created by [mixed_age_scheme()] use elapsed days and
#'   their saved duration rules, including for month/year source boundaries.
#'   No calendar-month or yearly-anniversary calculation is used for these schemes.
#'
#'   Reversed dates, missing dates, and present unmatched ages warn by default.
#'   `agecraft.end_before_start`, `agecraft.missing_dates`, and
#'   `agecraft.classify.unmatched` control these separate diagnostics; see
#'   [agecraft_options] for their defaults and accepted values. Scheme
#'   construction warnings are not repeated.
#' @seealso [calculate_age()], [categorize_age()], [age_scheme()], [age_interval()]
#' @examples
#' bands <- age_interval(by = c(0, 1, 18, Inf), unit = "year")
#' names(bands) <- c("Infant", "Child", "Adult")
#' bands
#' births <- as.Date(c("2020-02-29", "2000-01-01", NA))
#' reference <- as.Date("2021-02-28")
#' data.frame(birth_date = births, reference_date = reference)
#' # The missing birth date warns and produces a missing assignment.
#' assigned <- categorize_age_from_dates(births, reference, by = bands)
#' assigned
#' # The interval-output option returns the matched bounds per date pair.
#' categorize_age_from_dates(births, reference, by = bands, output = "interval")
#' @export
categorize_age_from_dates <- function(birth_date, reference_date, by,
                                     unit = NULL,
                                     leap_day = c("mar1", "feb28"),
                                     multiple = c("error", "first", "last"),
                                     output = c("factor", "interval")) {
  leap_day <- match.arg(leap_day)
  multiple <- match.arg(multiple)
  output <- match.arg(output)
  if (!(inherits(birth_date, "Date") || inherits(birth_date, "POSIXct")) ||
      !(inherits(reference_date, "Date") || inherits(reference_date, "POSIXct"))) {
    age_abort("birth_date and reference_date must be Date or POSIXct vectors")
  }
  groups <- if (is_age_scheme(by)) interval_definitions(by) else by
  if (!is_age_interval(groups)) {
    age_abort("by must be an age_scheme or age_interval")
  }
  validate_age_interval(groups)
  definition_unit <- get_unit(groups)
  if (is.null(unit)) unit <- definition_unit
  if (!is.character(unit) || length(unit) != 1L || is.na(unit)) {
    age_abort("Supply one supported unit when intervals are unitless")
  }
  unit <- normalize_age_unit(unit)
  if (!unit %in% c("year", "month", "week", "day", "hour", "minute", "second")) {
    age_abort("unit must be a supported simple time unit")
  }
  if (!is.null(definition_unit) && !identical(unit, definition_unit)) {
    age_abort("unit must match the grouping definition; calculate directly in its unit")
  }
  if (unit %in% c("year", "month")) {
    result <- age_try_calendar_classification(birth_date, reference_date, groups,
                                               unit, leap_day, output)
    if (!is.null(result)) return(result)
  }
  ages <- calculate_age(birth_date, reference_date, unit = unit,
                        output = "age", leap_day = leap_day)
  age_classify_internal(ages, by = by, multiple = multiple,
                 convert_units = "none", output = output)
}

# Return NULL to use the staged public path for unsupported cases/diagnostics.
# Definitions have already passed the public boundary's structural validation.
age_try_calendar_classification <- function(start, end, groups, unit, leap_day, output) {
  if (!length(groups) || anyNA(groups) || age_interval_has_overlaps(groups)) return(NULL)
  groups <- sort(groups)
  starts <- ivs::iv_start(groups)
  ends <- ivs::iv_end(groups)
  allow_unmatched <- identical(getOption("agecraft.classify.unmatched", "warn"), "allow")
  # Potential diagnostics use the reference path before allocating date masks.
  # Under warn/error, only complete coverage of all nonnegative ages is fused.
  if (!allow_unmatched &&
      (starts[1L] != 0 || is.finite(ends[length(ends)]) ||
       any(starts[-1L] != ends[-length(ends)]))) return(NULL)
  if (lubridate::is.Date(start)) end <- as.Date(end)
  if (!((lubridate::is.Date(start) && lubridate::is.Date(end)) ||
        (lubridate::is.POSIXct(start) && lubridate::is.POSIXct(end)))) return(NULL)
  if (!is.null(dim(start)) || !is.null(dim(end))) return(NULL)
  if (length(start) != length(end) && length(start) != 1L && length(end) != 1L) return(NULL)
  dates <- vctrs::vec_recycle_common(start = start, end = end)
  start <- dates$start
  end <- dates$end
  # Reversed pairs use calculate_age(); successful fused results diagnose below.
  get_option("agecraft.end_before_start", "warn", c("warn", "error"))
  get_option("agecraft.missing_dates", "warn", c("warn", "error"))
  if (any(!is.na(start) & !is.na(end) & end < start)) return(NULL)
  if (is.null(get_unit(groups))) attr(groups, "unit") <- unit
  result <- calendar_classify_cpp(as_civil_date(start),
    as_civil_date(end, tz = lubridate::tz(start)), unit == "year", leap_day == "mar1",
    starts, ends, allow_unmatched = allow_unmatched)
  if (is.null(result)) return(NULL)
  policy <- get_option("agecraft.classify.unmatched", "warn", c("allow", "warn", "error"))
  # The staged path preserves existing domain/gap counts, sample indices, and calls.
  if (result$unmatched && policy != "allow") return(NULL)
  # Only diagnose a successful fused result; fallback diagnoses its own input.
  if (anyNA(start) || anyNA(end)) age_end_before_start(start, end)
  if (output == "interval") return(groups[result$indices])
  labels <- age_interval_labels(groups)
  new_age_group(result$indices, groups, labels, units = unit)
}
