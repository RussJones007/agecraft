#' Fractional ages with completed-unit display
#'
#' @aliases agecraft_age
#' @description
#' A numeric vctrs vector storing nonnegative fractional ages and one explicit
#' time unit for the entire vector. Display uses completed units, but comparison,
#' sorting and classification use the stored fractional values.
#'
#' @param x A numeric vector for `age()`, or an age, numeric, or time-units vector
#'   for `as_age()`. A `units` input must already carry a supported simple time
#'   unit; compound, squared, inverse, dimensionless and non-time quantities are
#'   rejected, including missing and empty inputs. Missing values are allowed;
#'   negative and infinite ages are not.
#' @param unit A single time unit: second, minute, hour, day, week, month, or year.
#'   Common aliases are normalized. Defaults to year for numeric input and the
#'   existing unit for age or units input.
#' @param allow_approx Allow potentially approximate conversion between month and
#'   year, or between either calendar unit and finer units. Defaults to FALSE.
#'   TRUE permits numerical conversion using the units package, not birthdays.
#' @param ... Reserved for future extensions.
#' @details
#' Plain numeric values acquire their unit through `age(x, unit = ...)` or
#' `as_age(x, unit = ...)` (default year). A `units` object already has a unit:
#' its complete expression must denote one supported simple time unit or alias.
#' For example, `year/day`, `year^2`, `1/day`, dimensionless ratios, meters and
#' kilograms are invalid ages. An explicit target unit or `allow_approx = TRUE`
#' does not make an invalid dimensional expression valid.
#'
#' @section Metadata preservation and interoperability:
#' Names, units and precision survive slicing, sorting, repetition and binding.
#' Combining or comparing ages requires matching units; convert explicitly with
#' `as_age(x, unit = ...)` first. Bare numbers are not implicitly combined with
#' ages when concatenating.
#' Use `vctrs::vec_rbind()` or `dplyr::bind_rows()` for validated row binding.
#' Direct `data.table::rbindlist()` can copy a unit attribute without checking
#' whether the input units agree; normalize units and use validated binding first.
#' Means, medians, extrema, absolute values and rounding retain the class and
#' unit. Empty or all-missing extrema with `na.rm = TRUE`
#' error because their infinite numeric results are not valid ages. Empty means
#' and medians retain missing results.
#' @section Arithmetic:
#' Add or subtract plain numeric offsets in the age vector's unit, retaining
#' fractional precision, names, class and unit. Numeric plus age is also supported;
#' numeric minus age and age minus age are unsupported. Negative results error
#' rather than being clamped to zero. Offsets must be finite or missing.
#'
#' Adding two ages treats the right age as an elapsed offset, converts it to the
#' left age's unit and returns that unit. This asymmetric unit policy applies only
#' to arithmetic, not vctrs common types, concatenation or comparisons. Exact
#' elapsed-unit conversions are automatic. Calendar conversions still require
#' explicit opt-in: convert the right operand with
#' `as_age(y, unit = ..., allow_approx = TRUE)` before addition. Operators do not
#' silently opt into approximation. For example, two years plus six months can be
#' written `age(2, "year") + as_age(age(6, "month"), "year", allow_approx = TRUE)`.
#'
#' Operands use vctrs size rules: equal sizes or scalar recycling, including empty
#' results when a scalar is combined with an empty vector. Missing values propagate.
#' Multiplication, division, sums, logarithms and exponentials remain unsupported;
#' extract numeric values explicitly for calculations outside this contract.
#'
#' [calculate_age()] constructs ages from dates, using calendar fractions for
#' years and months and elapsed time for smaller units. [age_auto_unit()] and
#' calculate_age(output = "units") still return completed units; wrapping those
#' values cannot recover fractional precision. Converting fractional years to
#' days is approximate and differs from calculating elapsed days from dates.
#' Calendar month and year coordinates cannot generally be converted exactly
#' without the original dates: fractional years use birthday-to-birthday days,
#' whereas fractional months use month-anniversary days. Even multiplying years
#' by twelve can differ from calculating calendar months. Near category boundaries
#' this can change classification. For exact calendar classification, calculate
#' age from the original dates directly in the scheme's unit.
#' Month/year conversions require `allow_approx = TRUE`; this also applies to
#' time-units input, since its calculation basis is not known.
#' @section Factor conversion:
#' Base `as.factor()` and `as.ordered()` use character labels, so their levels
#' can depend on the fractional-display option. For example, ages 1.2 and 1.8
#' both display as `"1"` by default and become one factor level. Use
#' `factor(as.numeric(x))` to distinguish stored numerical values, or
#' [categorize_age()] to assign ages to interval-defined categories.
#' @section Floating-point precision:
#' Age values are stored as double-precision numbers. Converting between time
#' units can introduce floating-point rounding, even when the unit relationship
#' is exact (for example, days and seconds). Repeated conversions need not recover
#' the original stored value.
#'
#' Classification retains exact half-open `[start, end)` comparisons on the
#' coordinates used for matching, with no implicit numerical tolerance. Values
#' extremely close to a category boundary may classify differently depending on
#' whether `convert_units = "age_to_group"` converts observations or
#' `convert_units = "group_to_age"` converts category boundaries.
#' Use consistent units for ages and definitions when precise boundary
#' classification matters. `convert_units = "none"` rejects differing units and
#' avoids additional classification-time conversion; it cannot recover precision
#' lost in earlier conversions. See the age-schemes vignette for an 11-second
#' boundary example (`vignette("v08-age-schemes", package = "agecraft")`).
#' @return `age()` and `as_age()` return an age vector. `is_age()` returns a scalar
#'   logical indicating whether `x` inherits from `agecraft_age`.
#' @seealso [calculate_age()] for dates; [categorize_age()] for classification;
#'   [agecraft-classes] for the four class roles.
#' @section Display and formatting:
#' `format(x, ..., fractional = getOption("agecraft.display.fractional", FALSE))`
#' and `as.character(x, ..., fractional = ...)` return character labels with the
#' same length, order and names as `x`. `fractional` must be a single non-missing
#' logical value: FALSE floors ages to completed units; TRUE displays stored
#' fractions. An explicit argument overrides the session option. Invalid option
#' values error when the default is used. Formatting arguments such as `digits`,
#' `nsmall` and `scientific` are forwarded to numeric `format()` with leading
#' spaces trimmed. Printing shows the unit once in the class header; tibble
#' headers use abbreviated labels such as `<age-year>`.
#' Missing ages (NA or NaN) become `NA_character_`; empty input
#' returns `character()`. Labels omit units and age metadata. Display rounding
#' does not change the original ages and is not a lossless storage format.
#' @section Summary and inspection:
#' `summary(x, ..., digits = NULL, quantile.type = 7, maxsum = 7L)` summarizes
#' stored fractional values regardless of display settings. Dots must be empty.
#' `quantile.type` selects the algorithm passed as `type` to [stats::quantile()].
#' `maxsum` is accepted for `summary.data.frame()` compatibility and does not
#' limit the statistics. `digits` is NULL or an integer from 1 to 22; it controls
#' summary display without rounding stored statistics.
#'
#' The result is a list containing `statistics` (Min., 1st Qu., Median, Mean,
#' 3rd Qu., Max.), the normalized character `unit`, and counts `n`,
#' `n_nonmissing` and `n_missing`. NA and NaN both count as missing. Empty or
#' all-missing input produces six NA statistics, including the mean, rather than
#' a NaN mean. The summary is an inspection result, not an age vector.
#'
#' For a summary result `s`, `format(s, ..., digits = ...)` returns a named
#' character vector with one entry per list field; the statistics entry contains
#' all six labeled values. `print(s, ..., digits = ...)` invisibly returns `s`.
#' Both require empty dots. Their default digits use the summary's saved setting,
#' or 3 when none was supplied.
#' @section Numeric coercion:
#' `as.numeric(x)` and `as.double(x)` extract stored fractional values;
#' `as.integer(x)` truncates them to completed units. These are ordinary numeric
#' vectors without the age class or unit. Use [as_age()] for unit conversion.
#' @section Unit inspection:
#' `units(x)` returns a `symbolic_units` object after validating the measured-age
#' unit. Units-package symbol conventions apply (for example, day may display as
#' `d`). This getter changes neither values nor metadata. There is no Agecraft
#' unit-replacement method; use [as_age()] with its approximation safeguards.
#' @examples
#' x <- age(c(1.2, 1.8, 2.5, NA), "year")
#' as.character(x, fractional = TRUE, nsmall = 2)
#' summary(x, digits = 4)$statistics
#' units(x)
#' @export
#' @examples
#' x <- age(c(0.02, 0.5, 2.75, NA), unit = "year")
#' x
#' as.numeric(x)
#' format(x, fractional = TRUE)
#' groups <- age_interval(c(0, 0.077, 1), c(0.077, 1, 3), unit = "year")
#' names(groups) <- c("Neonate", "Infant", "Toddler")
#' categorize_age(x, by = groups)
age <- function(x = double(), unit = "year") {
  if (is.object(x) || !is.null(dim(x)) || !(is.double(x) || is.integer(x))) {
    age_abort("x must be a plain numeric vector; use as_age() for conversion")
  }
  new_age(vctrs::vec_cast(x, double()), unit)
}

# Internal construction also validates results restored by vctrs.
new_age <- function(x = double(), unit = "year") {
  x <- vctrs::vec_data(x)
  unit <- validate_age_unit(unit)
  if (any(!is.na(x) & (!is.finite(x) | x < 0))) {
    age_abort("Ages must be nonnegative and finite, or missing",
              class = "agecraft_error_invalid_age", arg = "x",
              problem = age_problem_values(which(!is.na(x) & (!is.finite(x) | x < 0)), x),
              remedy = "Correct these values or use NA for unknown ages.")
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
  age_abort("Cannot convert this object to age; supply numeric ages or time units")
}

#' @noRd
#' @exportS3Method
as_age.numeric <- function(x, unit = NULL, allow_approx = FALSE, ...) {
  age(x, unit = unit %||% "year")
}

#' @noRd
#' @exportS3Method
as_age.agecraft_age <- function(x, unit = NULL, allow_approx = FALSE, ...) {
  if (is.null(unit)) return(x)
  target <- attr(new_age(unit = unit), "unit")
  source <- attr(x, "unit")
  if (identical(source, target)) return(x)
  if (!is.logical(allow_approx) || length(allow_approx) != 1L || is.na(allow_approx)) {
    age_abort("allow_approx must be TRUE or FALSE")
  }
  if (age_conversion_is_approximate(source, target) && !allow_approx) {
    age_abort(paste("Age unit conversion is approximate. Calendar month and year coordinates",
               "cannot generally be converted exactly without the original dates.",
               "Set allow_approx = TRUE to use numerical unit conversion."),
              class = "agecraft_error_unit_conversion",
              remedy = "For exact calendar ages, calculate from the original dates in the target unit.")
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
  if (!fractional) values <- floor(values)
  out <- format(values, trim = TRUE, ...)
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
    age_abort("Ages have incompatible units; convert explicitly with as_age()",
              class = "agecraft_error_unit_conversion",
              problem = paste0("Left unit: ", attr(x, "unit"), "; right unit: ", attr(y, "unit"), "."))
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
  summaries <- c("mean", "min", "max", "range", "abs", "signif", "round",
                 "floor", "ceiling", "trunc")
  if (!.fn %in% c(predicates, summaries)) {
    age_abort("This mathematical operation is not defined for ages; use as.numeric() explicitly")
  }
  out <- vctrs::vec_math_base(.fn, .x, ...)
  if (.fn %in% predicates) out else new_age(out, attr(.x, "unit"))
}

#' @noRd
#' @exportS3Method
as.integer.agecraft_age <- function(x, ...) as.integer(vctrs::vec_data(x))
