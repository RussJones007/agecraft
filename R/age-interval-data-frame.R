#' @noRd
#' @export
as.data.frame.agecraft_interval <- function(x, row.names = NULL, optional = FALSE, ...,
                                               stringsAsFactors = FALSE, validRN = TRUE) {
  rlang::check_dots_empty()
  validate_age_interval(x)
  n <- length(x)
  labels <- names(x)
  if (is.null(labels)) labels <- rep(NA_character_, n)
  unit <- get_unit(x)
  data.frame(start = ivs::iv_start(x), end = ivs::iv_end(x),
             unit = rep(unit %||% NA_character_, n), label = labels,
             row.names = row.names, check.names = !optional,
             stringsAsFactors = FALSE)
}
