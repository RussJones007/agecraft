#' Summarize measured ages
#'
#' Calculate familiar numerical summaries from stored fractional ages, retaining
#' the common unit and observation counts. Completed-age display settings do not
#' affect the statistics.
#'
#' @param object An `agecraft_age` vector.
#' @param ... Reserved for future methods; must be empty.
#' @param digits Optional positive integer controlling summary display only.
#'   Unlike `summary.default()`, explicit digits do not round stored statistics.
#' @param quantile.type Quantile algorithm, passed as `type` to [stats::quantile()].
#' @param maxsum Accepted for compatibility with `summary.data.frame()`;
#'   it does not limit these numerical statistics.
#' @return A list of class `agecraft_summary_age` with `statistics` (a named numeric vector:
#'   Min., 1st Qu., Median, Mean, 3rd Qu., Max.), normalized character `unit`,
#'   and counts `n`, `n_nonmissing`, `n_missing`. NA and NaN both count as missing.
#'   Empty or all-missing input has six NA statistics, including the mean; this
#'   intentionally differs from the NaN mean in `summary.default()`. No invalid
#'   infinite age vector is constructed. Printing invisibly returns the summary.
#'   `format()` returns a named character vector with one entry per list field
#'   for table inspection; its statistics entry contains all six labeled values.
#' @seealso [age()], [units.agecraft], [summary.agecraft_interval()]
#' @examples
#' x <- age(c(1.2, 1.8, 2.5, NA), unit = "year")
#' info <- summary(x)
#' info
#' info$statistics[["Mean"]]
#' @exportS3Method
summary.agecraft_age <- function(object, ..., digits = NULL, quantile.type = 7, maxsum = 7L) {
  rlang::check_dots_empty()
  checkmate::assert_int(digits, lower = 1, upper = 22, null.ok = TRUE)
  unit <- validate_age_unit(get_unit(object))
  values <- as.numeric(object)
  present <- values[!is.na(values)]
  q <- stats::quantile(present, names = FALSE, type = quantile.type)
  statistics <- c(q[1:3], if (length(present)) mean(present) else NA_real_, q[4:5])
  names(statistics) <- c("Min.", "1st Qu.", "Median", "Mean", "3rd Qu.", "Max.")
  out <- list(statistics = statistics, unit = unit, n = length(values),
              n_nonmissing = length(present), n_missing = sum(is.na(values)))
  structure(out, class = "agecraft_summary_age", digits = digits)
}

#' @rdname summary.agecraft_age
#' @exportS3Method
format.agecraft_summary_age <- function(x, ..., digits = attr(x, "digits") %||% 3L) {
  rlang::check_dots_empty()
  c(statistics = paste(names(x$statistics), format(x$statistics, digits = digits,
                                                 trim = TRUE), collapse = "; "),
    unit = x$unit, n = as.character(x$n),
    n_nonmissing = as.character(x$n_nonmissing), n_missing = as.character(x$n_missing))
}

#' @rdname summary.agecraft_age
#' @param x An `agecraft_summary_age` object returned by `summary()` on measured ages.
#' @exportS3Method
print.agecraft_summary_age <- function(x, ..., digits = attr(x, "digits") %||% 3L) {
  rlang::check_dots_empty()
  cat("<age summary (", x$unit, ")>\n", sep = "")
  print.default(x$statistics, digits = digits)
  cat("Observations:", x$n, "| Nonmissing:", x$n_nonmissing,
      "| Missing:", x$n_missing, "\n")
  invisible(x)
}

#' Summarize age interval coverage
#'
#' Inspect interval counts, boundary extrema, overlap and gaps within the enclosing
#' span. This describes interval definitions or observations, not a distribution
#' of measured ages or completeness against an external population domain.
#'
#' @param object An `agecraft_interval` vector.
#' @param ... Reserved for future methods; must be empty.
#' @param digits Optional positive integer controlling formatting only.
#' @param maxsum Accepted for compatibility with `summary.data.frame()`;
#'   interval counts and coverage are not limited by it.
#' @return A list of class `agecraft_summary_interval`, with `n_intervals`,
#'   `n_nonmissing`, `n_missing`, `Min` (minimum present start), `Max` (maximum
#'   present end), `Unique_n` (distinct records, including one missing record if
#'   present), `unit` (character or NULL), `overlaps`, `has_gaps`, `open_ended`,
#'   and `gaps` (bare ivs intervals in the same coordinates).
#'   Empty/all-missing inputs have NA extrema, empty gaps and FALSE flags.
#'   Missing records do not affect the enclosing span or coverage flags.
#'   Printing invisibly returns the summary. `format()` returns one named
#'   character entry per list field, reporting the number of gap intervals
#'   without expanding all their boundaries.
#' @details This class-specific method replaces the inherited three-element
#'   numeric summary with an accessible list. The names Min, Max and Unique_n
#'   remain available, but numeric indexing/coercion of the old result may need
#'   adaptation. Bare `ivs_iv` summaries use dependency/base methods. Use
#'   `summary(scheme)` to assess completeness against a declared domain.
#' @seealso [age_intervals()], [has_overlaps()], [age_scheme()]
#' @examples
#' x <- age_interval(c(5, 15), c(10, 20), unit = "year")
#' info <- summary(x)
#' info
#' info$gaps # Internal gap [10, 15); no claim about ages outside [5, 20)
#' @exportS3Method
summary.agecraft_interval <- function(object, ..., digits = NULL, maxsum = 7L) {
  rlang::check_dots_empty()
  checkmate::assert_int(digits, lower = 1, upper = 22, null.ok = TRUE)
  g <- age_intervals(object)
  starts <- ivs::iv_start(g)
  ends <- ivs::iv_end(g)
  present <- !is.na(starts)
  coverage <- if (any(present)) age_scheme_coverage(g[present], NULL) else
    list(overlaps = FALSE, gaps = ivs::iv(double(), double()))
  structure(list(n_intervals = length(g), n_nonmissing = sum(present),
                 n_missing = sum(!present),
                 Min = if (any(present)) min(starts[present]) else NA_real_,
                 Max = if (any(present)) max(ends[present]) else NA_real_,
                 Unique_n = length(unique(g)), unit = get_unit(g),
                 overlaps = coverage$overlaps, has_gaps = length(coverage$gaps) > 0L,
                 open_ended = any(ends[present] == Inf), gaps = coverage$gaps),
            class = "agecraft_summary_interval", digits = digits)
}

#' @rdname summary.agecraft_interval
#' @exportS3Method
format.agecraft_summary_interval <- function(x, ..., digits = attr(x, "digits") %||% 3L) {
  rlang::check_dots_empty()
  # Keep one formatted entry per list field for summary.data.frame(). Never
  # expand every internal gap just to describe a large interval column.
  values <- unclass(x)
  values$unit <- x$unit %||% "unspecified"
  values$gaps <- paste(length(x$gaps), "interval(s)")
  vapply(values, function(value) paste(format(value, digits = digits, trim = TRUE),
                                       collapse = ", "), character(1))
}

#' @rdname summary.agecraft_interval
#' @param x An `agecraft_summary_interval` object returned by `summary()` on intervals.
#' @exportS3Method
print.agecraft_summary_interval <- function(x, ...) {
  rlang::check_dots_empty()
  cat("<age_interval summary (", x$unit %||% "unspecified", ")>\n", sep = "")
  cat("Intervals:", x$n_intervals, "| Nonmissing:", x$n_nonmissing,
      "| Missing:", x$n_missing, "| Distinct:", x$Unique_n, "\n")
  cat("Min:", x$Min, "| Max:", x$Max, "\n")
  cat("Overlaps:", x$overlaps, "| Internal gaps:", x$has_gaps,
      "| Open-ended:", x$open_ended, "\n")
  invisible(x)
}
