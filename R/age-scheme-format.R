#' Format an age scheme as one description
#'
#' Create one concise character description for a reusable scheme, rather than
#' formatting its list fields. Use `print()` for interactive details, `summary()`
#' for coverage and provenance, `as.data.frame()` for group rows, and
#' [utils::toBibtex()] for recorded attribution.
#'
#' @param x An `agecraft_scheme`.
#' @param ... Reserved for future methods; must be empty.
#' @return A character scalar containing a title (at most 60 characters), ID,
#'   category count, unit and overlap permission. Newlines and tabs in titles become
#'   spaces. Overlap permission is a validation policy, not a claim of complete
#'   coverage. Formatting validates without changing identity, provenance or
#'   verification, and does not certify external sources. It is not serialization.
#' @examples
#' format(get_age_scheme("cdc_wonder_population_5yr_county_v2024"))
#' @seealso [age_scheme()], [summary.agecraft_interval()], [age_intervals()]
#' @exportS3Method
format.agecraft_scheme <- function(x, ...) {
  rlang::check_dots_empty()
  x <- interval_scheme_current(x)
  validate_age_scheme(x)
  title <- gsub("[\r\n\t]+", " ", x$name)
  if (nchar(title) > 60L) title <- paste0(substr(title, 1L, 57L), "...")
  paste0(title, " [", x$id, "; ", length(x$intervals), " intervals; ",
         get_unit(x$intervals), "; allow_overlap=", x$allow_overlap, "]")
}
