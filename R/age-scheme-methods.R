#' Inspect, format and cite age schemes
#'
#' @aliases format.agecraft_scheme toBibtex.agecraft_scheme toBibtex.agecraft_interval_scheme
#' @description
#' Inspect identity, interval coverage and recorded provenance through standard
#' R generics. Formatting returns one description; citation export records the
#' scheme and its ancestry without verifying external sources.
#'
#' @param x,object An `agecraft_scheme`, or for printing a summary, the result of
#'   `summary()` on a scheme. Inspection first validates the complete stored
#'   interval representation, including display metadata; malformed objects error
#'   without repair. This does not independently verify external provenance.
#' @param ... For `format()`, must be empty. For `toBibtex()`, forwarded to
#'   [utils::toBibtex()] on the constructed `bibentry`. Other inspection
#'   methods currently ignore these arguments.
#' @return `print()` invisibly returns its input. `summary()` returns a list
#'   of class `agecraft_summary_scheme`, with a readable print method,
#'   containing identity, unit, group count, calculated completeness, observed
#'   coverage, overlap flag, uncovered domain intervals, and provenance.
#'   `as.data.frame()` returns one row per group, with labels, numeric bounds,
#'   unit, and scheme identifier. Its `scheme_metadata` attribute contains the
#'   remaining scheme fields. This is an inspection format, not an automatic
#'   round-trip constructor; data-frame operations may discard the attribute.
#'   `domain` contains the effective bounds and `domain_inferred` indicates
#'   whether they were inferred from the interval span. `complete` is the
#'   calculated logical indicating no gaps within that domain.
#'   Derivatives print their ancestor ID/version; summaries and data-frame metadata
#'   include `derived_from`. See [age_scheme()] for editing and ancestry rules.
#' @details `overlaps` is TRUE when at least one age belongs to multiple
#'   intervals. Touching right-open intervals do not overlap. `gaps` contains
#'   uncovered intervals within the effective domain. Completeness and overlap
#'   are independent: a partition requires `complete` to be TRUE and `overlaps`
#'   to be FALSE, regardless of the stored `allow_overlap` policy. See
#'   [age_scheme()] for explicit and inferred domain rules.
#' @param row.names Optional row names for the data frame.
#' @param optional Logical; if TRUE, do not check or repair column names,
#'   following the [as.data.frame()] convention. The fixed column names are
#'   already syntactically valid.
#' @section Mixed-unit schemes:
#' For an `agecraft_mixed_scheme`, `print()` shows original bands and the
#' saved fixed-duration policy. `format()` appends that policy to the ordinary
#' scheme description. `as.data.frame()` adds `original_start`, `original_end`,
#' `original_start_unit` and `original_end_unit` columns alongside normalized
#' day bounds; its `scheme_metadata` retains the conversion rules. Summary
#' includes original bands and rules with normalized coverage and provenance.
#' Retain the scheme separately from assignments and exported tables.
#' See [mixed_age_scheme()] for conversion, validation and editing rules.
#' @name age_scheme_methods
#' @examples
#' g <- age_interval(c(0, 10), c(5, 20), unit = "year")
#' names(g) <- c("Young", "Older")
#' s <- age_scheme(g, "partial", "Partial coverage")
#' summary(s)
#' as.data.frame(s)
NULL

#' @rdname age_scheme_methods
#' @export
print.agecraft_scheme <- function(x, ...) {
  original <- x
  x <- interval_scheme_current(x)
  validate_age_scheme(x)
  cat("<age_scheme:", x$id, ">", x$name, "\n")
  cat("Allow overlap:", x$allow_overlap, "| Unit:", get_unit(x$intervals), "| Groups:",
      length(x$intervals), "| Verified:", x$verified, "\n")
  if (!is.null(x$derived_from)) {
    cat("Derived from:", x$derived_from$id, "| Source version:",
        x$derived_from$version %||% "unknown", "\n")
  }
  print(x$intervals)
  invisible(original)
}

#' @rdname age_scheme_methods
#' @export
summary.agecraft_scheme <- function(object, ...) {
  object <- interval_scheme_current(object)
  coverage <- age_scheme_assess(object)
  out <- c(object[setdiff(names(object), "intervals")],
    list(unit = get_unit(object$intervals), n_groups = length(object$intervals),
         overlaps = coverage$overlaps, gaps = coverage$gaps))
  out$domain <- coverage$domain
  out$complete <- coverage$covered
  out$domain_inferred <- coverage$domain_inferred
  class(out) <- "agecraft_summary_scheme"
  out
}

#' @rdname age_scheme_methods
#' @export
print.agecraft_summary_scheme <- function(x, ...) {
  cat("<age_scheme summary:", x$id, ">", x$name, "\n")
  fields <- c("allow_overlap", "unit", "n_groups", "domain", "domain_inferred", "complete",
              "overlaps", "purpose", "provenance", "source", "reference",
              "version", "publication_date", "verified", "notes")
  for (field in fields) {
    value <- x[[field]]
    text <- if (is.null(value) || anyNA(value)) "unknown" else
      paste(value, collapse = ", ")
    cat(field, ": ", text, "\n", sep = "")
  }
  if (!is.null(x$conversion_rules)) {
    cat("Conversion policy:", x$conversion_rules$policy, "\n")
    print(x$conversion_rules$factors)
  }
  cat("Uncovered domain intervals:\n")
  if (is.null(x$gaps)) cat("unknown\n") else print(x$gaps)
  if (!is.null(x$derived_from)) {
    cat("Derived from:\n")
    print(x$derived_from)
  }
  invisible(x)
}

#' @rdname age_scheme_methods
#' @export
as.data.frame.agecraft_scheme <- function(x, row.names = NULL, optional = FALSE, ...) {
  x <- interval_scheme_current(x)
  validate_age_scheme(x)
  g <- x$intervals
  out <- data.frame(scheme_id = x$id, group_index = seq_along(g),
                    label = names(g), start = ivs::iv_start(g),
                    end = ivs::iv_end(g), unit = get_unit(g),
                    row.names = row.names, check.names = !optional,
                    stringsAsFactors = FALSE)
  attr(out, "scheme_metadata") <- x[setdiff(names(x), "intervals")]
  out
}
