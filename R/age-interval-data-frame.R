#' Inspect age interval endpoints as a data frame
#'
#' Extract the paired numeric boundaries of an [age_interval()] vector together
#' with its coordinate unit and any assigned category names.
#'
#' @param x An `agecraft_interval` vector.
#' @param row.names Optional row names, following [as.data.frame()].
#' @param optional Logical; if TRUE, do not check or repair column names.
#'   The four fixed column names are already syntactically valid.
#' @param ... Reserved for future extensions; must be empty.
#' @param stringsAsFactors Accepted for calls from [data.frame()]. Unit and
#'   label columns are always character vectors, regardless of this argument.
#' @param validRN Accepted for calls from [data.frame()]. Row names are always
#'   validated by the data-frame constructor.
#' @return A data frame with one row per interval, in the original order, and
#'   columns `start`, `end`, `unit` and `label`. Starts are inclusive and ends
#'   exclusive. Boundaries retain their numeric precision and `Inf`; missing
#'   intervals have missing start and end values. The common unit is repeated
#'   on each row, or `NA_character_` when unspecified. Assigned names are copied
#'   exactly to `label`, including blank or missing names; unnamed intervals
#'   receive `NA_character_`. Empty input produces zero rows with the same
#'   column types: double, double, character and character.
#' @details Gaps, overlaps, duplicates and interval order are preserved. No
#'   sorting, merging, unit conversion or completed-age formatting occurs.
#'   Display symbols and arbitrary attributes are not included in the table.
#'   This is an endpoint inspection format; it does not retain the interval
#'   class. Use the paired-bound constructor to recreate intervals.
#'
#'   `data.frame()` also uses this method and expands interval arguments into
#'   endpoint columns. To retain an interval vector as one column, first create
#'   the data frame and then assign the vector with `$<-` or `[[<-`.
#' @seealso [age_interval()], [age_intervals()], [as.data.frame.agecraft_scheme()]
#' @examples
#' x <- age_interval(c(5, 0, NA_real_), c(Inf, 1, NA_real_), unit = "year")
#' names(x) <- c("Older", "Infant", NA_character_)
#' bounds <- as.data.frame(x)
#' bounds
#' restored <- age_interval(bounds$start, bounds$end, unit = "year")
#' names(restored) <- bounds$label
#' restored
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
