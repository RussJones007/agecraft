#' Inspect the units of ages and interval definitions
#'
#' Use the existing R [units()] generic to inspect measured-age units or
#' category-definition units without extracting object attributes.
#'
#' @param x An `agecraft_age`, `agecraft_interval`, `agecraft_group`, or `agecraft_scheme` object.
#' @return A `symbolic_units` object from the units package, or `NULL` for
#'   unspecified interval units. For groups and schemes, this describes the
#'   interval coordinates, not the original observations' units. No values,
#'   coordinates or metadata are changed.
#' @details Supported time-unit aliases are normalized by the constructors.
#'   The getter follows units-package name-to-symbol conventions (for example,
#'   day may display as `d`). Nonstandard interval unit strings remain permitted:
#'   they are represented as single symbols without validating or registering
#'   them with udunits. A compound-looking string is not parsed into an expression;
#'   the units package's special `"1"` convention yields specified dimensionless
#'   units, distinct from `NULL`. A returned symbol does not certify that a unit
#'   is suitable for age calculations or convertible by udunits.
#'
#'   Interval definitions are validated without repair. Schemes retain their full
#'   validation behavior. Measured-age getters validate the unit string.
#'   There are no agecraft unit-replacement methods. Convert measured ages with
#'   [as_age()], retaining its calendar-approximation safeguards.
#' @name units.agecraft
#' @seealso [age_intervals()], [age()], [age_interval()]
#' @examples
#' x <- age(c(2, 7), unit = "day")
#' units(x)
#' bands <- age_interval(breaks = c(0, 1, Inf), unit = "week")
#' assigned <- categorize_age(x, by = bands)
#' units(assigned) # Definition weeks, rather than observation days
#' units(age_interval(0, 5)) # Unspecified
NULL

# One public units-package construction path, without parsing arbitrary labels.
age_unit_symbol <- function(unit) {
  if (is.null(unit)) return(NULL)
  base::units(units::as_units(unit, check_is_valid = FALSE, force_single_symbol = TRUE))
}

#' @rdname units.agecraft
#' @exportS3Method base::units
units.agecraft_age <- function(x) {
  age_unit_symbol(validate_age_unit(get_unit(x)))
}

#' @rdname units.agecraft
#' @exportS3Method base::units
units.agecraft_interval <- function(x) {
  age_unit_symbol(get_unit(age_intervals(x)))
}

#' @rdname units.agecraft
#' @exportS3Method base::units
units.agecraft_group <- function(x) {
  age_unit_symbol(get_unit(age_intervals(x)))
}

#' @rdname units.agecraft
#' @exportS3Method base::units
units.agecraft_scheme <- function(x) {
  age_unit_symbol(get_unit(age_intervals(x)))
}
