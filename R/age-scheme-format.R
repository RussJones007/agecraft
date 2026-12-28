#' @noRd
#' @exportS3Method
format.agecraft_scheme <- function(x, ...) {
  rlang::check_dots_empty()
  x <- interval_scheme_current(x)
  validate_age_scheme(x)
  title <- gsub("[\r\n\t]+", " ", x$name)
  if (nchar(title) > 60L) {
    title <- paste0(substr(title, 1L, 57L), "...")
  }
  paste0(
    title,
    " [",
    x$id,
    "; ",
    length(x$intervals),
    " intervals; ",
    get_unit(x$intervals),
    "; allow_overlap=",
    x$allow_overlap,
    "]"
  )
}
