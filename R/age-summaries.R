#' @noRd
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

#' @noRd
#' @exportS3Method
format.agecraft_summary_age <- function(x, ..., digits = attr(x, "digits") %||% 3L) {
  rlang::check_dots_empty()
  c(statistics = paste(names(x$statistics), format(x$statistics, digits = digits,
                                                 trim = TRUE), collapse = "; "),
    unit = x$unit, n = as.character(x$n),
    n_nonmissing = as.character(x$n_nonmissing), n_missing = as.character(x$n_missing))
}

#' @noRd
#' @exportS3Method
print.agecraft_summary_age <- function(x, ..., digits = attr(x, "digits") %||% 3L) {
  rlang::check_dots_empty()
  cat("<age summary (", x$unit, ")>\n", sep = "")
  print.default(x$statistics, digits = digits)
  cat("Observations:", x$n, "| Nonmissing:", x$n_nonmissing,
      "| Missing:", x$n_missing, "\n")
  invisible(x)
}

#' @noRd
#' @exportS3Method
summary.agecraft_interval <- function(object, ..., digits = NULL, maxsum = 7L) {
  rlang::check_dots_empty()
  checkmate::assert_int(digits, lower = 1, upper = 22, null.ok = TRUE)
  g <- interval_definitions(object)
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

#' @noRd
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

#' @noRd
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
