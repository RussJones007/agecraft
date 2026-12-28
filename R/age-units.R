NULL

# One public units-package construction path, without parsing arbitrary labels.
age_unit_symbol <- function(unit) {
  if (is.null(unit)) {
    return(NULL)
  }
  base::units(units::as_units(unit, check_is_valid = FALSE, force_single_symbol = TRUE))
}

#' @noRd
#' @exportS3Method base::units
units.agecraft_age <- function(x) {
  age_unit_symbol(validate_age_unit(get_unit(x)))
}

#' @noRd
#' @exportS3Method base::units
units.agecraft_interval <- function(x) {
  age_unit_symbol(get_unit(interval_definitions(x)))
}

#' @noRd
#' @exportS3Method base::units
units.agecraft_group <- function(x) {
  age_unit_symbol(get_unit(interval_definitions(x)))
}

#' @noRd
#' @exportS3Method base::units
units.agecraft_scheme <- function(x) {
  age_unit_symbol(get_unit(interval_definitions(x)))
}
