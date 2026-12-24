NULL

#' @noRd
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

#' @noRd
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

#' @noRd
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

#' @noRd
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
