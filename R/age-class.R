#' Age vectors: values, units, and supported operations
#'
#' @name agecraft_age
#' @description
#' An `agecraft_age` vector stores ages with one shared time unit. It is a numeric S3 vector built on the
#' [vctrs](https://vctrs.r-lib.org/) package framework. Each element is a nonnegative, finite age or a missing value;
#' empty vectors are also supported.
#'
#' Ages keep their fractional values even when the display shows completed units. For example, 2.75 years displays as 2
#' by default, but calculations, comparisons, sorting, and classification use 2.75.
#'
#' @section Create an agecraft_age vector: Use [age()] on plain numeric values and assign a time unit, or calculate
#'   ages from paired Date objects.  The [calculate_age()] function can also be used to calculate ages from paired
#'   Date/POSIXct objects.
#'   Use [as_age()] to convert supported numeric, integer and time-units inputs. Convert numeric character strings
#'   with `as.numeric()` first. It may also be used to change the time units of an agecraft_age vector.  Supported units are seconds,
#'   minutes, hours, days, weeks, months, and years.
#'   Use [is_age()] to check whether an object inherits from `agecraft_age`; this checks its class, not whether its
#'   values and metadata are valid.
#'
#' @section Display and formatting: `format(x, ..., fractional = getOption("agecraft.display.fractional", FALSE))` and
#'   `as.character(x, ..., fractional = ...)` return character labels with the same length, order and names as `x`.
#'   `fractional` must be a single non-missing logical value: FALSE just returns the ages as completed units; whereas
#'   TRUE displays the completed units with the stored fractions. Using the explicit `fractional` argument overrides the
#'   `agecraft.display.fractional` package set option; see [agecraft_options] for its default and session use. You can
#'   still use the usual formatting arguments such as `digits`, `nsmall` and `scientific` which are forwarded to
#'   numeric `format()`. Leading spaces are trimmed by default; supply `trim = FALSE` to retain padding.
#'
#'   Printing an agecraft_age vector shows the unit once in the class header; in a tibble an agecraft_age vector column
#'   headers use abbreviated labels such as `<age-year>`.
#'
#'   Missing ages (NA or NaN) become `NA_character_`; empty input returns `character()`. Labels used on agecraft_age
#'   omit the units and age metadata.
#'
#' @section Numeric coercion: `as.numeric(x)` and `as.double(x)` extract stored fractional values; `as.integer(x)`
#'   truncates them to completed units. These are ordinary numeric vectors without the age class or time unit. Use
#'   [as_age()] for unit conversion and maintain the age class and other attributes like names.
#'
#' @section Unit inspection: `units(x)` returns a `symbolic_units` object after validating the measured-age unit.
#'   Units-package symbol conventions apply (for example, day may display as `d`). This getter changes neither values
#'   nor metadata. There is no Agecraft unit-replacement method; use the [as_age()] function.
#'   When converting between months or years and other units `as_age()` will throw an error
#'   unless the `allow_approx` argument is set to TRUE.
#'
#' @section Calendar ages and unit conversion: [age()] and [calculate_age()] construct ages from dates, using calendar
#'   fractions for years and months and elapsed time for smaller units like weeks, days, hours, minutes and seconds. The
#'   [age_auto_unit()] function and `calculate_age(output = "units")` return completed units; see the [units
#'   package](https://r-quantities.github.io/units/).
#'
#'   Converting fractional years to days is approximate and differs from calculating elapsed days from dates. Calendar
#'   month and year values cannot generally be converted exactly without the original dates: fractional years use
#'   birthday-to-birthday days, whereas fractional months use month-anniversary days. Even multiplying years by twelve
#'   can differ from calculating calendar months. Near category boundaries this can change classification. For exact
#'   calendar classification, consider calculating age from the original dates directly in the scheme's unit.
#'   Because of the differing number of days in years (i.e. leap years) and months (28–31 days), month/year
#'   conversions require the argument `allow_approx = TRUE` in [as_age()]; this also applies to time-units
#'   input, since its calculation basis is not known.
#'
#' @section Arithmetic: Add or subtract plain numeric offsets in the age vector's unit, retaining fractional precision,
#'   names, class and unit. Numeric plus age is also supported; numeric minus age and age minus age are unsupported.
#'   Subtraction that would produce a negative age stops with an error. Offsets must be finite or missing.
#'
#'   Adding two ages treats the right age as an elapsed offset, converts it to the left age's unit and returns that
#'   unit. This asymmetric unit policy applies only to arithmetic, not vctrs common types, concatenation or comparisons.
#'   Exact elapsed-unit conversions are automatic. Calendar conversions still require explicit opt-in: convert the right
#'   operand with `as_age(y, unit = ..., allow_approx = TRUE)` before addition. Operators do not silently opt into
#'   approximation. For example, two years plus six months can be written `age(2, unit = "year") + as_age(age(6, unit =
#'   "month"), "year", allow_approx = TRUE)`.
#'
#'   You can combine vectors of equal length, or use a single value with a vector of any length. Combining a single
#'   value with an empty vector gives an empty result. Missing values propagate. Multiplication, division, sums,
#'   logarithms and exponentials remain unsupported; extract numeric values explicitly for calculations outside this
#'   contract.
#'
#' @section Metadata preservation and interoperability: Names, units and precision survive slicing, sorting, repetition
#'   and binding. Combining or comparing ages requires matching units; convert explicitly with `as_age(x, unit = ...)`
#'   first. Bare numbers are not implicitly combined with ages when concatenating. Use `vctrs::vec_rbind()` or
#'   `dplyr::bind_rows()` for validated row binding. Direct `data.table::rbindlist()` can copy a unit attribute without
#'   checking whether the input units agree; normalize units and use validated binding first. Means, medians, extrema,
#'   absolute values and rounding retain the class and unit. Empty or all-missing extrema with `na.rm = TRUE` error
#'   because their infinite numeric results are not valid ages. Empty means and medians retain missing results.
#' @section Summary and inspection: `summary(x, ..., digits = NULL, quantile.type = 7, maxsum = 7L)` summarizes stored
#'   fractional values regardless of display settings. Dots must be empty. `quantile.type` selects the algorithm passed
#'   as `type` to [stats::quantile()]. `maxsum` is accepted for `summary.data.frame()` compatibility and does not limit
#'   the statistics. `digits` is NULL or an integer from 1 to 22; it controls summary display without rounding stored
#'   statistics.
#'
#'   The result is a list containing `statistics` (Min., 1st Qu., Median, Mean, 3rd Qu., Max.), the normalized character
#'   `unit`, and counts `n`, `n_nonmissing` and `n_missing`. NA and NaN both count as missing. Empty or all-missing
#'   input produces six NA statistics, including the mean, rather than a NaN mean. The summary is an inspection result,
#'   not an age vector.
#'
#'   For a summary result `s`, `format(s, ..., digits = ...)` returns a named character vector with one entry per list
#'   field; the statistics entry contains all six labeled values. `print(s, ..., digits = ...)` invisibly returns `s`.
#'   Both require empty dots. Their default digits use the summary's saved setting, or 3 when none was supplied.
#' @section Factor conversion: Base `as.factor()` and `as.ordered()` use character labels, so their levels can depend on
#'   the fractional-display option. For example, ages 1.2 and 1.8 both display as `"1"` by default and become one factor
#'   level. Use `factor(as.numeric(x))` to distinguish stored numerical values, or [categorize_age()] to assign ages to
#'   interval-defined categories.
#' @section Floating-point precision: Age values are stored as double-precision numbers. Converting between time units
#'   can introduce floating-point rounding, even when the unit relationship is exact (for example, days and seconds).
#'   Repeated conversions need not recover the original stored value.
#'
#'   Classification retains exact half-open `[start, end)` comparisons on the coordinates used for matching, with no
#'   implicit numerical tolerance. Values extremely close to a category boundary may classify differently depending on
#'   whether `convert_units = "age_to_group"` converts observations or `convert_units = "group_to_age"` converts
#'   category boundaries. Use consistent units for ages and definitions when precise boundary classification matters.
#'   `convert_units = "none"` rejects differing units and avoids additional classification-time conversion; it cannot
#'   recover precision lost in earlier conversions. See the age-schemes vignette for an 11-second boundary example
#'   (`vignette("v08-age-schemes", package = "agecraft")`).
#' @seealso [age()] and [as_age()] for construction and conversion; [calculate_age()] for ages from dates;
#'   [categorize_age()] for assigning age groups; [agecraft-classes] for the four class roles.
#' @examples
#' x <- age(c(1.2, 1.8, 2.5, NA), unit = "year")
#' x                         # Completed units are displayed.
#' as.numeric(x)             # Stored fractions are retained.
#' as.character(x, fractional = TRUE, nsmall = 2)
#' summary(x, digits = 4)$statistics
#' units(x)
#'
#' # The first two stored ages fall on different sides of 1.5.
#' intervals <- age_interval(by = c(0, 1.5, 3), unit = "year")
#' intervals
#' age_group(x, by = intervals)
NULL

#' Create, calculate, and convert age vectors
#' @name age
#' @order 1
#'
#' @description
#' Use `age()` to assign a unit to plain numeric ages or calculate ages from dates and date-times and creates a class
#' `agecraft_age` object.  Use `calculate_age()` for date calculations with a choice of output formats. Use `as_age()`
#' to convert existing ages to another unit, or to create ages from numeric values or supported `units` vectors. Use
#' `is_age()` to check whether an object is an Agecraft age vector.
#'
#' Ages retain fractional values but display completed units by default. See [agecraft_age] for display, arithmetic,
#' summaries, and other supported operations. All ages in a vector share one time unit. Missing values are allowed;
#' negative and infinite ages are not.
#'
#' @param x For `age()`, a plain numeric vector of ages, or a Date, POSIXct or POSIXlt vector of starting dates. For
#'   `as_age()`, an existing Agecraft age vector, a numeric vector, or a `units` vector carrying a supported time unit.
#'   Missing values are allowed. Units must describe a single time unit, such as days or years. Compound units such as
#'   `year/day`, squared or inverse units, dimensionless quantities, and non-time units are rejected, even when the
#'   input is empty or contains only missing values.
#' @param start A Date or POSIXct vector of starting dates, such as birth dates.
#' @param output For `calculate_age()`, `"age"` (default) returns fractional ages, `"numeric"` returns completed ages as
#'   doubles, and `"units"` returns completed ages with units. Completed output discards fractional values.
#' @param leap_day The yearly anniversary of a February 29 birth in non-leap years: `"mar1"` (default) for March 1 or
#'   `"feb28"` for February 28. Applies to completed and fractional years. For `age()`, pass this in `...`.
#' @param unit The time unit for the result: `"second"`, `"minute"`, `"hour"`, `"day"`, `"week"`, `"month"`, or
#'   `"year"`. Common aliases are accepted and converted to these names. Numeric input defaults to years.
#'   `calculate_age()` accepts the listed names and defaults to years. Age and `units` input to `as_age()` retain their
#'   existing unit unless you supply another.
#' @param allow_approx Whether to permit approximate unit conversion. Defaults to `FALSE`. Set to `TRUE` when converting
#'   between months and years, or between either calendar unit and smaller units such as days. These conversions use
#'   numerical conversion factors from the units package; they do not calculate calendar age from dates.
#' @param end Reference dates for date input. For `age()`, defaults to today for Date input and the current instant for
#'   POSIXct/POSIXlt input. For `calculate_age()`, defaults to [lubridate::now()]. Date input converts `end` with
#'   `as.Date()`; POSIXct input requires POSIXct end times. `age()` also accepts POSIXlt pairs and converts them to
#'   POSIXct. Supply `end` only for date or date-time input. Numeric ages require a named `unit` argument.
#' @param ... For date methods, `leap_day = "mar1"` (default) or `"feb28"` selects the anniversary of February 29 in
#'   non-leap years. Other arguments must be absent. For `as_age()`, reserved for future extensions.
#'
#' @return `age()` and `as_age()` return an `agecraft_age` vector with one time unit and fractional age values.
#'   `calculate_age()` returns the same class by default, completed ages as a double vector with `output = "numeric"`,
#'   or a completed-age `units` vector with `output = "units"`. Date calculations return one element per recycled date
#'   pair. `is_age()` returns `TRUE` if `x` inherits from `agecraft_age`, and `FALSE` otherwise.
#' @details `age()` constructs an age from plain numbers or calculates it from dates. It rejects existing age and
#' `units` objects: use `as_age()` to retain or convert their units. `as_age()` also accepts plain numeric ages, but
#' does not interpret dates or parse character values.
#'
#' For exact calendar ages, keep the birth and reference dates and use
#' `age(birth_date, end = reference_date, unit = ...)` or [calculate_age()] in the unit you need. Numerical unit
#' conversion cannot generally recover calendar months or years from an existing age.
#' `allow_approx = TRUE` permits conversion; it does not make it exact or allow unsupported input units.
#'
#' @section Choosing a function:
#' Use `age(x, unit = ...)` for numeric ages or `age(x, end = ..., unit = ...)` for dates when you want an age vector.
#' Use `calculate_age(start, end, ...)` for date calculations when you also need the choice of completed numeric or
#' `units` output. With the same dates, unit, and leap-day rule, `age()` and `calculate_age(output = "age")` give the
#' same ages.
#'
#' Use `as_age()` to retain or convert existing age or `units` values;
#' use `is_age()` to identify the age-vector class.
#' @section Date calculation rules:
#' Dates use equal lengths or scalar recycling. Missing pairs return missing
#' ages; empty recyclable inputs return zero-length vectors. Reversed and
#' missing date pairs warn by default. `agecraft.end_before_start` and
#' `agecraft.missing_dates` can independently require an error instead;
#' see [agecraft_options].
#'
#' Fractional years are completed birthdays plus the fraction of civil
#' (calendar) days between the previous and next birthdays. Fractional months
#' use calendar month anniversaries, rolling back to the final day of shorter
#' months. Both anniversaries are anchored to the original start date.
#' For POSIXct inputs, calendar calculations use the start time zone and ignore
#' time of day. Smaller units measure elapsed time, so a daylight-saving day
#' may be 23 or 25 hours. Days use 24 hours and weeks use seven such days.
#' @section Deprecated compatibility function:
#' `calc_age(start, end, unit)` remains exported and emits a deprecation
#' message once per session. Replace it with
#' `calculate_age(start, end, unit, output = "units")` to retain completed-age
#' units output. The default `calculate_age()` output retains fractional ages.
#' @aliases calc_age
#' @seealso [agecraft_age] for the age-vector class and supported operations;
#'   [categorize_age()] for age groups;
#'   [categorize_age_from_dates()] for direct date classification;
#'   [agecraft_options] for date-validation and display defaults.
#' @export
#' @examples
#' x <- age(c(1.2, 1.8, 2.5, NA), unit = "year")
#' x
#' as.numeric(x) # Printing completed units does not discard these fractions.
#' is_age(x)
#'
#' # Calculate directly from dates in the desired unit.
#' birth <- as.Date("2000-02-29")
#' reference <- as.Date("2024-03-01")
#' data.frame(birth_date = birth, reference_date = reference)
#' from_dates <- age(birth, end = reference, unit = "year")
#' from_dates
#' as.numeric(from_dates)
#'
#' # Choose completed-age output directly from the same dates.
#' calculate_age(birth, reference, unit = "year", output = "numeric")
#' calculate_age(birth, reference, unit = "year", output = "units")
#'
#' # Convert elapsed-time units.
#' days <- age(c(7, 14), unit = "day")
#' days
#' as_age(days, unit = "week")
#'
#' # Calendar-unit conversion requires explicit consent.
#' as_age(x, unit = "month", allow_approx = TRUE)
age <- function(x = double(), end = Sys.Date(), unit = "year", ...) {
  UseMethod("age", x)
}

#' @noRd
#' @exportS3Method
age.numeric <- function(x = double(), end = Sys.Date(), unit = "year", ...) {
  rlang::check_dots_empty()
  if (!missing(end)) {
    age_abort('Numeric ages do not accept end; supply the unit by name: age(x, unit = "year")')
  }
  if (is.object(x) || !is.null(dim(x))) {
    age_abort("x must be a plain numeric vector; use as_age() for conversion")
  }
  new_age(vctrs::vec_cast(x, double()), unit)
}

#' @noRd
#' @exportS3Method
age.default <- function(x = double(), end = Sys.Date(), unit = "year", ...) {
  age_abort(paste0(
    "age() requires plain numeric ages, Date, POSIXct or POSIXlt input; ",
    "use as_age() to convert existing ages or supported time-unit vectors."
  ))
}

#' @noRd
#' @exportS3Method
age.Date <- function(x = double(), end = Sys.Date(), unit = "year", ..., leap_day = c("mar1", "feb28")) {
  rlang::check_dots_empty()
  calculate_age(x, end, unit = validate_age_unit(unit), output = "age", leap_day = leap_day)
}

#' @noRd
#' @exportS3Method
age.POSIXct <- function(x = double(), end = Sys.Date(), unit = "year", ..., leap_day = c("mar1", "feb28")) {
  rlang::check_dots_empty()
  if (missing(end)) {
    end <- Sys.time()
  }
  calculate_age(x, end, unit = validate_age_unit(unit), output = "age", leap_day = leap_day)
}

#' @noRd
#' @exportS3Method
age.POSIXlt <- function(x = double(), end = Sys.Date(), unit = "year", ..., leap_day = c("mar1", "feb28")) {
  rlang::check_dots_empty()
  if (missing(end)) {
    end <- Sys.time()
  }
  if (inherits(end, "POSIXlt")) {
    end <- as.POSIXct(end)
  }
  age.POSIXct(as.POSIXct(x), end, unit = unit, leap_day = leap_day)
}

# Internal construction also validates results restored by vctrs.
new_age <- function(x = double(), unit = "year") {
  x <- vctrs::vec_data(x)
  unit <- validate_age_unit(unit)
  if (any(!is.na(x) & (!is.finite(x) | x < 0))) {
    age_abort(
      "Ages must be nonnegative and finite, or missing",
      class = "agecraft_error_invalid_age",
      arg = "x",
      problem = age_problem_values(which(!is.na(x) & (!is.finite(x) | x < 0)), x),
      remedy = "Correct these values or use NA for unknown ages."
    )
  }
  vctrs::new_vctr(x, unit = unit, class = "agecraft_age", inherit_base_type = TRUE)
}

#' @rdname age
#' @export
is_age <- function(x) inherits(x, "agecraft_age")

#' @rdname age
#' @export
as_age <- function(x, unit = NULL, allow_approx = FALSE, ...) {
  if (!is.logical(allow_approx) || length(allow_approx) != 1L || is.na(allow_approx)) {
    age_abort("allow_approx must be TRUE or FALSE")
  }
  UseMethod("as_age")
}

#' @noRd
#' @exportS3Method
as_age.default <- function(x, unit = NULL, allow_approx = FALSE, ...) {
  age_abort(
    "Cannot convert this object to age; supply numeric ages or time units. Use age(x, end = reference_date) to calculate ages from dates."
  )
}

#' @noRd
#' @exportS3Method
as_age.numeric <- function(x, unit = NULL, allow_approx = FALSE, ...) {
  age(x, unit = unit %||% "year")
}

#' @noRd
#' @exportS3Method
as_age.agecraft_age <- function(x, unit = NULL, allow_approx = FALSE, ...) {
  if (is.null(unit)) {
    return(x)
  }
  target <- attr(new_age(unit = unit), "unit")
  source <- attr(x, "unit")
  if (identical(source, target)) {
    return(x)
  }
  if (!is.logical(allow_approx) || length(allow_approx) != 1L || is.na(allow_approx)) {
    age_abort("allow_approx must be TRUE or FALSE")
  }
  if (age_conversion_is_approximate(source, target) && !allow_approx) {
    age_abort(
      paste(
        "Age unit conversion is approximate. Calendar month and year coordinates",
        "cannot generally be converted exactly without the original dates.",
        "Set allow_approx = TRUE to use numerical unit conversion."
      ),
      class = "agecraft_error_unit_conversion",
      remedy = "For exact calendar ages, calculate from the original dates in the target unit."
    )
  }
  values <- age_convert_values(as.numeric(x), source, target)
  names(values) <- names(x)
  new_age(values, target)
}

#' @noRd
#' @exportS3Method
as_age.units <- function(x, unit = NULL, allow_approx = FALSE, ...) {
  source <- age_units_unit(x)
  out <- new_age(stats::setNames(as.numeric(x), names(x)), source)
  as_age(out, unit = unit, allow_approx = allow_approx)
}

#' @noRd
#' @exportS3Method
format.agecraft_age <- function(x, ..., fractional = get_option("agecraft.display.fractional", FALSE)) {
  if (!is.logical(fractional) || length(fractional) != 1L || is.na(fractional)) {
    age_abort("fractional must be TRUE or FALSE")
  }

  values <- vctrs::vec_data(x)
  if (!fractional) {
    values <- floor(values)
  }
  format_args <- list(...)
  if (!"trim" %in% names(format_args)) {
    format_args$trim <- TRUE
  }
  out <- do.call(format, c(list(values), format_args))
  out[is.na(values)] <- NA_character_
  names(out) <- names(x)
  out
}

#' @noRd
#' @exportS3Method
as.character.agecraft_age <- function(x, ..., fractional = get_option("agecraft.display.fractional", FALSE)) {
  format(x, ..., fractional = fractional)
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype_abbr
vec_ptype_abbr.agecraft_age <- function(x, ...) paste0("age-", attr(x, "unit"))

#' @noRd
#' @exportS3Method vctrs::vec_ptype_full
vec_ptype_full.agecraft_age <- function(x, ...) paste0("age (", attr(x, "unit"), ")")

#' @noRd
#' @exportS3Method vctrs::vec_restore
vec_restore.agecraft_age <- function(x, to, ...) new_age(x, attr(to, "unit"))

age_common_unit <- function(x, y) {
  if (!identical(attr(x, "unit"), attr(y, "unit"))) {
    age_abort(
      "Ages have incompatible units; convert explicitly with as_age()",
      class = "agecraft_error_unit_conversion",
      problem = paste0("Left unit: ", attr(x, "unit"), "; right unit: ", attr(y, "unit"), ".")
    )
  }
  attr(x, "unit")
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_age.agecraft_age <- function(x, y, ...) new_age(unit = age_common_unit(x, y))

#' @noRd
#' @exportS3Method vctrs::vec_cast
vec_cast.agecraft_age.agecraft_age <- function(x, to, ...) {
  new_age(vctrs::vec_data(x), age_common_unit(x, to))
}

#' @noRd
#' @exportS3Method vctrs::vec_cast
vec_cast.double.agecraft_age <- function(x, to, ...) vctrs::vec_data(x)

#' @noRd
#' @exportS3Method
as.double.agecraft_age <- function(x, ...) as.double(vctrs::vec_data(x))

# Only operations whose results are still ages retain the class.
#' @noRd
#' @exportS3Method vctrs::vec_math
vec_math.agecraft_age <- function(.fn, .x, ...) {
  predicates <- c("is.nan", "is.finite", "is.infinite", "any", "all", "anyNA")
  summaries <- c("mean", "min", "max", "range", "abs", "signif", "round", "floor", "ceiling", "trunc")
  if (!.fn %in% c(predicates, summaries)) {
    age_abort("This mathematical operation is not defined for ages; use as.numeric() explicitly")
  }
  out <- vctrs::vec_math_base(.fn, .x, ...)
  if (.fn %in% predicates) out else new_age(out, attr(.x, "unit"))
}

#' @noRd
#' @exportS3Method
as.integer.agecraft_age <- function(x, ...) as.integer(vctrs::vec_data(x))
