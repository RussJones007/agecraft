#' Classify birth dates at reference dates
#'
#' Calculate fractional ages in a grouping definition's unit and assign them
#' to its intervals. Use this when dates are available and only category
#' assignments are needed. Use [categorize_age()] when ages are already known.
#'
#' @param birth_date A Date or POSIXct vector of birth dates or date-times.
#' @param reference_date Required Date or POSIXct reference dates. Supply one
#'   shared date or dates corresponding to the births. Scalar recycling follows
#'   [calculate_age()]; incompatible lengths error. No cross-product is formed.
#' @param by An `age_scheme` or `age_interval` definition. Numeric cut points
#'   and widths are not accepted; construct intervals explicitly first.
#' @param unit NULL to infer the unit from `by`, or one supported time-unit
#'   string. Unitless intervals require an explicit unit. A supplied unit must
#'   agree with the definition after alias normalization. No unit conversion
#'   or approximation is performed.
#' @param leap_day Yearly anniversary policy for February 29 births:
#'   `"mar1"` (default) or `"feb28"`. Passed to [calculate_age()].
#' @param multiple Policy for ages matching multiple intervals: error (default),
#'   or select the first or last in sorted interval order. See [categorize_age()].
#' @param output `"factor"` (default) for categorical assignments or `"interval"`
#'   for matched interval definitions.
#' @return An `age_group` ordered-factor vector, or an `age_interval` vector
#'   with `output = "interval"`, with one element per recycled date pair.
#'   Missing dates and unmatched ages produce missing assignments. Empty date
#'   pairs produce an empty result with the grouping definition retained for
#'   factor output. Dates and calculated ages are not stored in the result.
#' @details Delegates to `calculate_age(..., output = "age")`, then
#'   `categorize_age(..., convert_units = "none")`. Fractional precision and
#'   exact left-closed, right-open interval boundaries are preserved.
#'
#'   Calendar year/month ages use civil dates in the birth time zone, ignoring
#'   time of day; finer units use elapsed time. A Date birth vector converts
#'   reference dates through `as.Date()` as in [calculate_age()]. POSIXct births
#'   require POSIXct reference dates. No current-date default is used.
#'
#'   Existing `agecraft.end_before_start` and `agecraft.classify.unmatched`
#'   options control reversed dates and unmatched ages. Missing date pairs do
#'   not themselves warn. Scheme construction warnings are not repeated.
#'   Unmatched ages warn by default, separating outside-domain ages from ages
#'   in coverage gaps. Set `agecraft.classify.unmatched = "allow"` to opt out
#'   or `"error"` to require successful classification of all present ages.
#' @seealso [calculate_age()], [categorize_age()], [age_scheme()], [age_interval()]
#' @examples
#' groups <- age_interval(breaks = c(0, 1, 18, Inf), unit = "year")
#' names(groups) <- c("Infant", "Child", "Adult")
#' births <- as.Date(c("2020-02-29", "2000-01-01", NA))
#' categorize_age_from_dates(births, as.Date("2021-02-28"), by = groups)
#' categorize_age_from_dates(
#'   births, as.Date(c("2021-03-01", "2020-01-01", "2020-01-01")),
#'   by = groups, output = "interval"
#' )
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
    stop("birth_date and reference_date must be Date or POSIXct vectors", call. = FALSE)
  }
  groups <- if (is_age_scheme(by)) scheme_intervals(by) else by
  if (!is_age_interval(groups)) {
    stop("by must be an age_scheme or age_interval", call. = FALSE)
  }
  validate_age_interval(groups)
  definition_unit <- get_unit(groups)
  if (is.null(unit)) unit <- definition_unit
  if (!is.character(unit) || length(unit) != 1L || is.na(unit)) {
    stop("Supply one supported unit when intervals are unitless", call. = FALSE)
  }
  unit <- normalize_age_unit(unit)
  if (!unit %in% c("year", "month", "week", "day", "hour", "minute", "second")) {
    stop("unit must be a supported simple time unit", call. = FALSE)
  }
  if (!is.null(definition_unit) && !identical(unit, definition_unit)) {
    stop("unit must match the grouping definition; calculate directly in its unit", call. = FALSE)
  }
  ages <- calculate_age(birth_date, reference_date, unit = unit,
                        output = "age", leap_day = leap_day)
  categorize_age(ages, by = by, multiple = multiple,
                 convert_units = "none", output = output)
}
