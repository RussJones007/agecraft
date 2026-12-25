#' Retrieve age interval definitions
#'
#' @description
#' Inspect existing interval definitions without parsing labels or reclassifying
#' observations. Use the same accessor for interval vectors, assigned age groups,
#' and reusable schemes.
#'
#' @param x An `agecraft_interval`, `agecraft_group`, or `agecraft_scheme` object.
#' @param ... Reserved for methods. The supplied methods require empty dots.
#' @return An `agecraft_interval` vector. For intervals, the validated input is returned
#'   unchanged. For groups, one definition per level is returned, including unused
#'   levels, rather than one interval per observation. For schemes, the validated
#'   contained definitions are returned. Names, boundaries, units and display
#'   metadata are retained. Keep the original scheme for its full provenance.
#' @details All supplied methods validate their input without repair. Numeric,
#'   character, ordinary factor and measured-age inputs are rejected; construct
#'   definitions with [age_interval()] or [as_age_interval()] instead.
#'   [group_intervals()] and [scheme_intervals()] remain class-specific
#'   compatibility accessors with their existing validation behavior.
#' @seealso [agecraft_interval], [agecraft_group], and [agecraft_scheme] for
#'   definition units and supported operations;
#'   [agecraft-classes] for the class relationships.
#' @examples
#' bands <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
#' names(bands) <- c("Young", "School age", "Adult")
#' assigned <- categorize_age(age(c(2, 30)), by = bands)
#' interval_definitions(assigned) # Includes the unused School age category
#' scheme <- age_scheme(bands, "example", "Example bands")
#' interval_definitions(scheme)
#' @export
interval_definitions <- function(x, ...) UseMethod("interval_definitions")

#' @noRd
#' @exportS3Method
interval_definitions.default <- function(x, ...) {
  rlang::check_dots_empty()
  age_abort("x must be an age_interval, age_group or age_scheme",
            remedy = "Use age_interval() or as_age_interval() to construct definitions.")
}

#' @noRd
#' @exportS3Method
interval_definitions.agecraft_interval <- function(x, ...) {
  rlang::check_dots_empty()
  validate_age_interval(x)
  x
}

#' @noRd
#' @exportS3Method
interval_definitions.agecraft_group <- function(x, ...) {
  rlang::check_dots_empty()
  validate_age_group(x)
  attr(x, "intervals", exact = TRUE)
}

#' @noRd
#' @exportS3Method
interval_definitions.agecraft_scheme <- function(x, ...) {
  rlang::check_dots_empty()
  validate_age_scheme(x)
  x$intervals
}
