#' Check whether age intervals overlap
#'
#' @description
#' Determine whether any two present intervals share an age value. Use this
#' before treating categories as mutually exclusive. This check does not establish
#' complete coverage of an age domain.
#'
#' @param x An `agecraft_interval` vector or an `agecraft_scheme`.
#' @param ... Reserved for methods. The supplied methods require empty dots.
#' @return A single nonmissing logical value. Empty vectors, single intervals,
#'   and vectors containing only missing intervals return FALSE.
#' @details Intervals are left-closed and right-open: adjacent intervals such as
#'   `[0, 5)` and `[5, 10)` do not overlap. Duplicate and nested intervals do.
#'   Missing intervals are ignored. Names and display symbols do not affect
#'   the result. Input order is preserved, and no unit conversion is performed.
#'
#'   The scheme method validates the scheme and delegates to its interval vector.
#'   An overlapping classification remains valid; a partition policy rejects
#'   overlaps during scheme validation.
#' @seealso [age_interval()], [age_scheme()], [classify_age_scheme()]
#' @examples
#' adjacent <- age_interval(by = c(0, 5, 10))
#' adjacent
#' has_overlaps(adjacent) # Touching boundaries do not overlap.
#' overlapping <- age_interval(c(0, 3), c(5, 10))
#' overlapping
#' has_overlaps(overlapping)
#' scheme <- get_age_scheme("cdc_wonder_population_5yr_county_v2024")
#' scheme
#' has_overlaps(scheme)
#' @export
has_overlaps <- function(x, ...) {
  UseMethod("has_overlaps")
}

#' @noRd
#' @export
has_overlaps.agecraft_interval <- function(x, ...) {
  rlang::check_dots_empty()
  validate_age_interval(x)
  age_interval_has_overlaps(x)
}

#' @noRd
#' @export
has_overlaps.agecraft_scheme <- function(x, ...) {
  rlang::check_dots_empty()
  has_overlaps.agecraft_interval_scheme(x, ...)
}

# Shared kernel for already validated intervals, including scheme assessment.
age_interval_has_overlaps <- function(x) {
  starts <- ivs::iv_start(x)
  ends <- ivs::iv_end(x)
  present <- !is.na(starts)
  starts <- starts[present]
  ends <- ends[present]
  n <- length(starts)
  if (n < 2L) {
    return(FALSE)
  }
  index <- order(starts)
  any(starts[index][-1L] < cummax(ends[index])[-n])
}

#' @noRd
#' @export
has_overlaps.agecraft_interval_scheme <- function(x, ...) {
  rlang::check_dots_empty()
  interval_scheme_assess(x)$overlaps
}
