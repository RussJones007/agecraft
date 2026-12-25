# Age_calculation.r
#
# Functions for calculating and categorizing  ages.

# ==== Function calculate_age ======
#' Calculate ages and classify age values
#'
#' @description
#' `calculate_age()` measures age between birth and reference dates, retaining
#' fractional precision and an explicit unit by default. `categorize_age()`
#' assigns existing age values to ordered categories or matched intervals.
#' Date vectors use equal lengths or scalar recycling. Reversed date pairs
#' produce missing ages and warn by default.
#'
#' @details
#'   `getOption("agecraft.end_before_start", "warn")` controls reversed date
#'   pairs. With `"warn"`, each affected result is `NA` and one warning reports
#'   the number of entries, for example "Produced NA for 3 entries where `end`
#'   occurs before `start`." Set `options(agecraft.end_before_start = "error")`
#'   to stop instead. Existing missing pairs do not contribute to the warning.
#'   This applies to every output format and to the legacy `calc_age()` wrapper.
#'   Invalid date types, incompatible lengths and unsupported arguments still
#'   error. The option must be exactly `"warn"` or `"error"`.
#'
#'   For `categorize_age()`, `getOption("agecraft.classify.unmatched", "warn")`
#'   controls present observations with no matching category: `"allow"` returns
#'   missing assignments silently, `"warn"` also issues one warning with their
#'   count, and `"error"` stops. Missing input ages are excluded from this count.
#'   Interval observations need full containment. This policy also applies to
#'   [classify_age_scheme()]. Multiple-match resolution is
#'   still controlled separately by `multiple`.
#'   Warnings are enabled by default and distinguish observations outside the
#'   effective domain from unclassified observations within it. Explicit scheme
#'   domains are respected; other definitions use their enclosing span. Numeric
#'   ages within the domain are in gaps. Interval observations can instead span
#'   adjacent categories without fitting a single category. Empty definitions
#'   have no effective domain. The same rules apply to [categorize_age_from_dates()].
#'   For compatibility, plain numeric negative or infinite inputs to
#'   `categorize_age()` are unmatched rather than rejected as invalid ages.
#'   Construct an [age()] vector to validate values first. The newer
#'   [classify_age_scheme()] interface rejects present negative/nonfinite inputs.
#'
#'   By default the result is an [age()] vector retaining fractional precision
#'   while displaying completed whole units. Use `as.numeric()` to extract its
#'   fractional values or `as.integer()` for completed units. Explicit conversion
#'   with [as_age()] guards approximate conversions involving months and years.
#'   Request output = "units" for the previous completed-unit return format, or
#'   output = "numeric" for completed ages as plain numbers.
#'
#'   Fractional years are completed birthdays plus the fraction of civil (i.e. calendar) days
#'   between the previous and next birthdays. Fractional months use calendar
#'   month anniversaries, rolling back to the final day of shorter months.
#'   Both anniversaries are anchored to the original start date.
#'   For POSIXct inputs, calendar calculations use the start time zone and ignore
#'   time of day; smaller units measure elapsed time, so a daylight-saving day
#'   may be 23 or 25 hours. Days use 24 hours and weeks use seven such days.
#'   Missing pairs return NA; empty recyclable inputs return zero-length vectors.
#'   calc_age() retains its legacy completed-unit units output.
#'
#' @param start A Date or POSIXct vector, such as birth dates.
#' @param end A Date or POSIXct end time, defaulting to [lubridate::now()].
#'   When start is Date, end is converted using as.Date(); when start is POSIXct,
#'   end must also be POSIXct.
#' @param unit  A character string of the age unit to use like: year (default), month, week, day, hour, minute, or
#'   second.
#' @param leap_day A character string specifying the yearly anniversary of a
#'   February 29 birth in non-leap years. Use `"mar1"` (the default) for March 1
#'   or `"feb28"` for February 28. Applies to completed and fractional years.
#'
#' @return For calculate_age(), an age vector by default. With output = "units",
#'   a completed-age units vector; with output = "numeric", completed ages as doubles.
#' @seealso [categorize_age_from_dates()] for direct date classification;
#'   [age()] for numeric age values; [age_scheme()] for reusable definitions;
#'   [age_schemes()] for documented reporting classifications.
#' @export
#' @examples
#'  # create 10 random birth dates
#'  begin <- as.Date("1990-01-01")
#'  last  <- as.Date("1998-12-31")
#'
#'  set.seed(123)
#'  birth_days <- seq(begin, last, by = "week") |>
#'       sample(size = 10, replace = FALSE)
#'  birth_days
#'
#'  # Age in years as of Christmas 2025
#'  age_vec  <- calculate_age(start = birth_days, end = as.Date("2025-12-25"))
#'  age_vec
#'
#'  # Weeks between July 4th 1959 and 1969
#'  age_2 <- calculate_age(start = as.Date("1959-07-04"), end = as.Date("1969-07-04"), unit = "week")
#'  age_2
#'
#'
#'  age_2 <- as_age(age_2, "year", allow_approx = TRUE)
#'  age_2
#'
calculate_age <- function(start,
                          end = lubridate::now(),
                          unit = c("year", "day", "hour", "minute", "month", "second", "week"),
                          output = c("age", "units", "numeric"),
                          leap_day = c("mar1", "feb28")) {
  unit <- match.arg(unit)
  output <- match.arg(output)
  leap_day <- match.arg(leap_day)
  if (lubridate::is.Date(start)) end <- as.Date(end)
  checkmate::assert_true(
    (lubridate::is.Date(start) && lubridate::is.Date(end)) ||
      (lubridate::is.POSIXct(start) && lubridate::is.POSIXct(end)),
    .var.name = "Date or POSIXct pair (is.Date / is.POSIXct)"
  )
  dates <- vctrs::vec_recycle_common(start = start, end = end)
  start <- dates$start
  end <- dates$end
  end <- age_end_before_start(start, end)
  if (unit %in% c("year", "month")) {
    # Calendar ages use local civil dates in the starting time zone.
    civil_start <- as_civil_date(start)
    civil_end <- as_civil_date(end, tz = lubridate::tz(start))
    yearly <- unit == "year"
    fractional <- output == "age"
    res <- calendar_age_cpp(civil_start, civil_end, yearly, fractional, leap_day == "mar1")
    if (is.null(res)) {
      res <- calendar_age_r(civil_start, civil_end, yearly, fractional, leap_day)
    }
  } else {
    # Preserve difftime's seconds arithmetic (including fractional Date
    # rounding), while avoiding temporary POSIXct and difftime vectors.
    if (identical(class(start), "Date") && identical(class(end), "Date")) {
      seconds <- as.numeric(end) * 86400 - as.numeric(start) * 86400
    } else if (identical(class(start), c("POSIXct", "POSIXt")) &&
               identical(class(end), c("POSIXct", "POSIXt"))) {
      seconds <- as.numeric(end) - as.numeric(start)
    } else {
      # Retain dispatch for date/time subclasses.
      seconds <- as.numeric(difftime(end, start, units = "secs"))
    }
    res <- seconds / switch(unit, second = 1, minute = 60, hour = 3600,
                            day = 86400, week = 604800)
  }
  if (output == "age") return(age(as.numeric(res), unit = unit))
  completed <- floor(as.numeric(res))
  if (output == "numeric") return(completed)
  units::set_units(completed, unit, mode = "standard")
}

# Preserve the R calculation for Date values outside the native kernel's domain.
calendar_age_r <- function(start, end, yearly, fractional, leap_day) {
  completed <- if (yearly) calc_year(start, end, leap_day) else calc_month(start, end)
  if (!fractional) return(completed)

  # Anchor both anniversaries to the original birth date.
  roll_to_first <- yearly && leap_day == "mar1"
  lower_period <- if (yearly) lubridate::period(year = completed) else lubridate::period(month = completed)
  upper_period <- if (yearly) lubridate::period(year = completed + 1) else lubridate::period(month = completed + 1)
  lower <- lubridate::add_with_rollback(start, lower_period, roll_to_first = roll_to_first)
  upper <- lubridate::add_with_rollback(start, upper_period, roll_to_first = roll_to_first)
  completed + as.numeric(end - lower) / as.numeric(upper - lower)
}

as_civil_date <- function(x, tz = lubridate::tz(x)) {
  if (lubridate::is.Date(x)) x else as.Date(x, tz = tz)
}

# Completed calendar months; short months use their final day as anniversary.
calc_month <- function(start, end) {
  delta <- (lubridate::year(end) - lubridate::year(start)) * 12 +
    lubridate::month(end) - lubridate::month(start)
  anniversary <- lubridate::add_with_rollback(start, lubridate::period(month = delta))
  delta - as.integer(end < anniversary)
}


#' Calculate completed ages with the legacy units output
#'
#' A compatibility wrapper for `calculate_age(output = "units")`. It emits a
#' deprecation message once per session; use [calculate_age()] for new work.
#'
#' @inheritParams calculate_age
#' @return A `units` vector of completed ages, with the size obtained by scalar
#'   recycling `start` and `end`. Missing pairs return missing ages.
#' @details Years and months use calendar anniversaries; February 29 birthdays
#'   advance on March 1 in non-leap years. Reversed pairs follow
#'   `getOption("agecraft.end_before_start", "warn")`: warn and return missing
#'   values, or stop with `"error"`. Invalid types or incompatible sizes error.
#'   Fractions discarded by this interface cannot be recovered by coercion.
#' @seealso [calculate_age()] for fractional ages and alternate leap-day policy;
#'   [age_auto_unit()] for automatic completed-age reporting units.
#' @examples
#' calc_age(as.Date("2000-01-01"), as.Date("2025-07-01"))
#' @export
calc_age <- function(start,
                     end = lubridate::now(),
                     unit = c("year", "day", "hour", "minute", "month", "second", "week")){
  ret <- calculate_age(start = start, end = end, unit = unit, output = "units")
  show_message_once("calc_age_deprecated",
                    paste("The calc_age() function is deprecated and will eventually be removed. \n",
                          "Use the updated function calculate_age().  This message is shown once during the session.")
  )
  ret
}


# internal function that calculates years between two dates, Used in calculate_age
# Revised and based on code by Roman Shevtsiv at
# https://stackoverflow.com/questions/15569333/get-date-difference-in-years-floating-point
# updated that code to remove the error with vector use in an if function
# Ignores NA in either start or end
# Assumption is that start and end are the same length and is enforced by the calling function
#' @param start, end, leap_day
#' @noRd
calc_year <- function(start, end, leap_day = "mar1"){
  #  return vector set to NA the same length as start and end
  ret <- integer(length(start))
  ret[] <- NA_real_

  # remove NA from being calculated
  na_lgl <- (is.na(start) | is.na(end))
  start  <- start[!na_lgl]
  end    <- end[!na_lgl]

  end_year <- lubridate::year(end)
  start_month <- lubridate::month(start)
  start_day <- lubridate::day(start)
  months_delta <- lubridate::month(end) - start_month
  days_delta <- lubridate::day(end) - start_day
  year_delta <- end_year - lubridate::year(start)

  before_birthday <- months_delta < 0 | (months_delta == 0 & days_delta < 0)
  if (leap_day == "feb28") {
    on_early_anniversary <- start_month == 2 & start_day == 29 &
      months_delta == 0 & days_delta == -1 & !lubridate::leap_year(end_year)
    before_birthday[on_early_anniversary] <- FALSE
  }
  year_delta[before_birthday] <- year_delta[before_birthday] - 1

  # assign non-NA values and return
  ret[!na_lgl] <- year_delta
  return(ret)
}


# ==== Function age.cat =======
#' Deprecated age categorization with legacy argument names
#'
#' Use [categorize_age()] instead. The legacy wrapper emits a deprecation message.
#' @param .ages Numeric ages, optionally carrying units.
#' @param .lower,.upper Limits for generating regular groups (defaults 0 and 80).
#' @param .by Group width or numeric cut points.
#' @param .sep Separator used in labels.
#' @param .above.char Suffix for the open-ended upper group.
#' @return An `agecraft_group` ordered-factor subclass with level-aligned
#'   `agecraft_interval` definitions available through [group_intervals()].
#' @seealso [categorize_age()] for the current interface and matching policies.
#' @examples
#' age.cat(c(0, 4.9, 5, NA), .by = c(0, 5, Inf))
#' @export age.cat
#' @usage age.cat(.ages, .lower = 0, .upper = 80, .by = 10,
#'   .sep = "-", .above.char = " +")
age.cat <- function(.ages, .lower = 0, .upper = 80, .by = 10,
                    .sep = "-", .above.char = " +") {
  # This legacy public name is not an age() constructor method.
  if (exists(".Generic", inherits = FALSE) && identical(.Generic, "age")) {
    age_abort("age() requires plain numeric ages or dates; use as_age() for conversion")
  }
  show_message_once("age_dot_cat_deprecated",
                    paste("The age.cat() function is deprecated and will eventually be removed. \n",
                          "Use categorize_age() instead. This message is shown once during the session.")
  )
  categorize_age(ages = .ages, lower = .lower, upper = .upper, by = .by,
                 sep = .sep, above.char = .above.char)
}

#' @param ages A numeric, `agecraft_age`, `units`, or interval vector. `units` observations
#'   must already have a supported simple time unit or alias: second, minute,
#'   hour, day, week, month or year. Compound, squared, inverse, dimensionless
#'   and non-time quantities are rejected before conversion or matching, including
#'   missing and empty inputs. Plain numeric ages can match unitless definitions;
#'   use `age(x, unit = ...)` to give known numeric ages an explicit unit before
#'   matching unit-bearing groups or schemes.
#' @param multiple How to resolve multiple matches: "error", "first", or "last",
#'   in sorted interval order.
#' @param convert_units Which side to convert: "age_to_group", "group_to_age",
#'   or "none". Numeric cuts inherit the input age unit. Near boundaries,
#'   floating-point rounding can make the two conversion directions classify
#'   differently. See the Floating-point precision section in [age()] for
#'   consistent-unit guidance and the limits of `"none"`.
#' @details A [mixed_age_scheme()] explicitly selects fixed-duration conversions.
#'   Its stored rules apply without additional approximation consent;
#'   `convert_units = "none"` still requires matching day coordinates.
#' @param allow_approx Allow potentially approximate numerical conversion between
#'   month and year, or between either calendar unit and smaller units. Defaults
#'   to FALSE. Calendar month and year coordinates cannot generally be converted
#'   exactly without the original dates. TRUE permits unit-factor conversion in
#'   either conversion direction; near category boundaries this may differ from
#'   calculating age directly in the target unit. For exact calendar classification,
#'   calculate age from the original dates in the grouping definition's unit.
#' @param output For calculate_age(): "age" (default) retains fractions in an age
#'   vector; "numeric" returns completed ages as plain doubles; "units" returns
#'   completed ages with units, preserving the previous format.
#'   For categorize_age(): "factor" (default) returns an `agecraft_group` ordered factor; "interval" returns
#'   the matched age_interval per observation, in the original group units.
#'   Unitless definitions inherit the observation unit in either output format;
#'   explicitly unit-bearing definitions retain their original coordinates even
#'   when matching converts boundaries to observation units. Both
#'   preserve input order, repeats and missing/unmatched observations. Interval
#'   inputs match only when completely contained in a group. Named groups use
#'   their nonblank names as factor labels; other groups use interval labels.
#' @param lower is the lowest age (default is 0) to include
#' @param upper The upper limit for generating regular bands (default 80).
#'   The last cut point at or below this limit starts the open-ended band.
#' @param by may be a single number for the span of ages in each age group (e.g. '5' creates five year age groups) or a
#'   vector of cut points that defines each age group. It also accepts an age_interval
#'   vector or a validated age_scheme; scheme units require unit-bearing ages. When a single number is given, the upper age group will always
#'   be inclusive of all ages above.  When giving a vector or cut points like 'c(5, 15, 35, 65)' the upper age group will
#'   not be inclusive of ages above unless 'Inf' is added e.g., 'c(5, 15, 35, 65, Inf)'.
#' @param sep is the separation character used in the age group label (default is "-") but may be 'through', 'thru', or
#' 'to'.
#' @param above.char is the character used for the upper summary group.  It can be '>', '+', 'plus' and 'above'
#' @rdname calculate_age
#' @return For `categorize_age()`, an [age_group()] ordered factor by default,
#'   retaining defining intervals through [group_intervals()]. Its `units`
#'   attribute records the original observation unit, normalized to a supported
#'   unit name, when present. It does not specify the category boundaries' units
#'   or necessarily the internal comparison unit. Factor integer codes identify
#'   categories, not numerical ages. This attribute is not a complete or durable
#'   provenance record; ordinary factor operations may discard it. Retain the
#'   grouping definition or use `group_intervals()` for boundaries and units, or request
#'   `output = "interval"` to return matched `agecraft_interval` intervals in that
#'   definition's units. Comparisons use group units with `"age_to_group"` and
#'   observation units with `"group_to_age"`; the factor attribute always describes
#'   the original observations. See the age-schemes vignette for a day/hour example.
#' @examples
#'
#' #age_vec <- c(25, 23, 20, 1, 0, 7, 10, 50, 50, 52, 54, 56,34)
#'
#' #default 10 year age groups
#' grp10 <- categorize_age(ages = age_vec)
#' grp10
#' data.frame(age = age_vec, grp10)
#'
#' # special age groups with a different age separator
#' categorize_age(ages = age_vec,  sep = " to ", by = c(0, 1, 5, 18, 65, Inf))
#'
#' @export
categorize_age <- function(ages, lower = 0, upper = 80, by = 10,
                           sep = "-", above.char = " +",
                           multiple = c("error", "first", "last"),
                           convert_units = c("age_to_group", "group_to_age", "none"),
                           allow_approx = FALSE, output = c("factor", "interval")) {
  output <- match.arg(output)
  multiple <- match.arg(multiple)
  convert_units <- match.arg(convert_units)
  if (inherits(ages, "Date") || inherits(ages, "POSIXt") ||
      !(is.numeric(ages) || inherits(ages, "ivs_iv"))) {
    age_abort("ages must be numeric or an interval vector")
  }
  if (!is.logical(allow_approx) || length(allow_approx) != 1L || is.na(allow_approx)) {
    age_abort("allow_approx must be TRUE or FALSE")
  }
  scheme <- if (is_age_scheme(by)) by else NULL
  if (!is.null(scheme)) by <- scheme_intervals(scheme)
  if (is_age_interval(by)) {
    groups <- sort(by)
  } else {
    if (!is.numeric(by) || !length(by) || anyNA(by)) {
      age_abort("by must be a positive width, numeric cut points, or an age_interval")
    }
    groups <- age_interval(by = by, lower = lower, upper = upper,
                        unit = age_observation_unit(ages),
                        below = paste0(lower, "-"), sep = sep, above = above.char)
  }
  rules <- if (is_mixed_age_scheme(scheme)) scheme$conversion_rules else NULL
  aligned <- age_align_units(ages, groups, convert_units, allow_approx,
                             conversion_rules = rules)
  haystack <- aligned$haystack %||% groups
  domain <- age_classification_domain(scheme, ages, convert_units)
  idx <- age_disjoint_indices(aligned$age, haystack)
  if (is.null(idx)) {
    locations <- age_interval_locations(aligned$age, haystack, domain)
    idx <- age_match_indices(locations, length(ages), multiple)
  }
  if (output == "interval") return(aligned$intervals[idx])
  labels <- age_interval_labels(groups)
  # Resolve duplicate labels at definition size, retaining legacy factor
  # collapsing and missing-level behavior without observation-sized strings.
  prototype <- factor(seq_along(groups), levels = seq_along(groups),
                      labels = labels, ordered = TRUE)
  definitions <- aligned$intervals[match(levels(prototype), labels)]
  validated <- age_group(character(), definitions)
  codes <- as.integer(prototype)
  if (!identical(codes, seq_along(groups))) idx <- codes[idx]
  ret <- new_age_group(idx, definitions, levels(validated))
  names(ret) <- names(ages)
  unit <- age_observation_unit(ages)
  if (!is.null(unit)) attr(ret, "units") <- unit
  ret
}


#' Calculate age with an automatically selected unit
#'
#' By default, returns days through day 30. Thereafter uses completed calendar years when
#' available, then completed calendar months, otherwise days. A leap birthday
#' reaches its next year on March 1 in a non-leap year. Short-month anniversaries
#' for month calculations fall on the last day of the month.
#'
#' @param birth,event Date or POSIXct vectors, with scalar recycling. Date-times
#'   are converted to civil dates in their own time zones.
#' @param allowed_units Units eligible for selection, including "day". The default
#'   preserves days through day 30, then completed years/months. Opt into weeks
#'   with c("day", "week", "month", "year"): choose completed years, then
#'   calendar months, then weeks (floor(days / 7)), otherwise days. Input order
#'   does not change this priority. Hours are not supported.
#' @details Surveillance systems often store a value and unit together, so 6
#'   days, 6 months and 6 years remain distinguishable. Values are whole numbers;
#'   unit labels are vector names, not a single common units attribute.
#'
#'   `getOption("agecraft.end_before_start", "warn")` controls events before
#'   births. The default `"warn"` returns `NA` with a blank unit name for those
#'   entries and issues one warning per call with their count. Set
#'   `options(agecraft.end_before_start = "error")` to stop instead. Existing
#'   missing dates do not trigger warnings. Invalid option values error.
#' @examples
#' birth <- as.Date("2024-01-01")
#' event <- birth + c(6, 7, 28, 31, 366, NA)
#' age_auto_unit(birth, event, allowed_units = c("day", "week", "month", "year"))
#' if (requireNamespace("tibble", quietly = TRUE)) {
#'   tibble::enframe(age_auto_unit(birth, event), name = "age_unit", value = "age")
#' }
#' @return A numeric vector named "Day", "Week" (when enabled), "Month", or "Year" per observation.
#'   Missing pairs return NA with a blank name; empty inputs return an empty vector.
#' @seealso [calculate_age()]
#' @export
age_auto_unit <- function(birth, event, allowed_units = c("day", "month", "year")) {
  if (!is.character(allowed_units) || !length(allowed_units) || anyNA(allowed_units) ||
      any(!allowed_units %in% c("day", "week", "month", "year")) ||
      !"day" %in% allowed_units) {
    age_abort("allowed_units must contain day and optionally week, month, year")
  }
  if (!(inherits(birth, "Date") || inherits(birth, "POSIXct")) ||
      !(inherits(event, "Date") || inherits(event, "POSIXct"))) {
    age_abort("birth and event must be Date or POSIXct vectors")
  }
  dates <- vctrs::vec_recycle_common(birth = as_civil_date(birth), event = as_civil_date(event))
  dates$event <- age_end_before_start(dates$birth, dates$event)
  days <- as.numeric(calculate_age(dates$birth, dates$event, "day", output = "numeric"))
  years <- as.numeric(calculate_age(dates$birth, dates$event, "year", output = "numeric"))
  months <- as.numeric(calculate_age(dates$birth, dates$event, "month", output = "numeric"))
  legacy_days <- !"week" %in% allowed_units
  eligible <- !is.na(days) & (!legacy_days | days > 30)
  use_year <- eligible & "year" %in% allowed_units & years >= 1
  use_month <- eligible & "month" %in% allowed_units & !use_year & months >= 1
  use_week <- !is.na(days) & "week" %in% allowed_units & !use_year & !use_month & days >= 7
  ages <- days
  labels <- rep("Day", length(days))
  ages[use_week] <- floor(days[use_week] / 7)
  labels[use_week] <- "Week"
  ages[use_month] <- months[use_month]
  labels[use_month] <- "Month"
  ages[use_year] <- years[use_year]
  labels[use_year] <- "Year"
  labels[is.na(days)] <- ""
  names(ages) <- labels
  ages
}


#' @inheritParams categorize_age
#' @title Classify ages into ordered groups (deprecated)
#' @description Classify ages using [categorize_age()] with its default
#'   matching controls and factor output.
#' @return An `agecraft_group` ordered-factor subclass with level-aligned
#'   `agecraft_interval` definitions available through [group_intervals()].
#'   Use [categorize_age()] for additional matching controls or interval output.
#' @details This compatibility wrapper warns once per session. Use [categorize_age()].
#' @seealso [categorize_age()] for matching controls and interval output.
#' @examples
#' age_cat(c(0, 4.9, 5, NA), by = c(0, 5, Inf))
#' @export
age_cat <- function(ages, lower = 0, upper = 80, by = 10,
                    sep = "-", above.char = " +") {
  warn_deprecated_once("age_cat_deprecated",
                        "The age_cat() function is deprecated; use categorize_age() instead.")
  categorize_age(ages = ages, lower = lower, upper = upper, by = by,
                 sep = sep, above.char = above.char)
}
