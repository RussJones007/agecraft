NULL

#' @noRd
#' @export
print.agecraft_scheme <- function(x, ...) {
  original <- x
  x <- interval_scheme_current(x)
  validate_age_scheme(x)
  cat("<age_scheme:", x$id, ">", x$name, "\n")
  cat(
    "Allow overlap:",
    x$allow_overlap,
    "| Unit:",
    get_unit(x$intervals),
    "| Groups:",
    length(x$intervals),
    "| Verified:",
    x$verified,
    "\n"
  )
  if (!is.null(x$derived_from)) {
    cat("Derived from:", x$derived_from$id, "| Source version:", x$derived_from$version %||% "unknown", "\n")
  }
  print(x$intervals)
  invisible(original)
}

#' @noRd
#' @export
summary.agecraft_scheme <- function(object, ...) {
  object <- interval_scheme_current(object)
  coverage <- age_scheme_assess(object)
  out <- c(
    object[setdiff(names(object), "intervals")],
    list(
      unit = get_unit(object$intervals),
      n_groups = length(object$intervals),
      group_labels = names(object$intervals),
      overlaps = coverage$overlaps,
      gaps = coverage$gaps
    )
  )
  out$domain <- coverage$domain
  out$complete <- coverage$covered
  out$domain_inferred <- coverage$domain_inferred
  class(out) <- "agecraft_summary_scheme"
  out
}

#' @noRd
#' @export
print.agecraft_summary_scheme <- function(x, ...) {
  cat(x$name, "\n", sep = "")
  unit <- paste0(x$unit, "s")
  cat(
    x$n_groups,
    if (x$n_groups == 1L) {
      " age group, measured in "
    } else {
      " age groups, measured in "
    },
    unit,
    "\n\n",
    sep = ""
  )
  if (length(x$group_labels)) {
    labels <- strwrap(paste(x$group_labels, collapse = " | "), width = max(20L, getOption("width") - 2L))
    cat("  ", paste(labels, collapse = "\n  "), "\n\n", sep = "")
  }
  domain <- paste0("[", x$domain[1], ", ", x$domain[2], ")")
  if (isTRUE(x$complete) && identical(x$domain, c(0, Inf))) {
    cat("Covers all ages from birth onward")
  } else {
    cat(
      if (isTRUE(x$complete)) {
        "Covers the age domain "
      } else {
        "Partially covers the age domain "
      },
      domain,
      " ",
      unit,
      sep = ""
    )
  }
  cat(
    if (isTRUE(x$complete)) {
      if (isTRUE(x$overlaps)) {
        ", with no gaps; groups overlap.\n"
      } else {
        ", with no gaps or overlaps.\n"
      }
    } else {
      if (isTRUE(x$overlaps)) {
        "; groups overlap.\n"
      } else {
        ", with no overlaps.\n"
      }
    }
  )
  if (isTRUE(x$domain_inferred)) {
    cat("The domain is inferred from the group boundaries.\n")
  }
  if (length(x$gaps)) {
    gaps <- paste0("[", ivs::iv_start(x$gaps), ", ", ivs::iv_end(x$gaps), ")")
    cat("Uncovered ages:", paste(gaps, collapse = ", "), unit, "\n")
  }
  cat("\n")
  if (!is.null(x$purpose)) {
    cat("Purpose: ", x$purpose, "\n", sep = "")
  }
  source <- x$provenance %||% x$source %||% "Unknown"
  if (!is.null(x$version)) {
    source <- paste(source, x$version, sep = ", ")
  }
  cat("Source: ", source, "\n", sep = "")
  cat(
    "Source verification: ",
    if (isTRUE(x$verified)) {
      "Verified"
    } else {
      "Not verified"
    },
    "\n",
    sep = ""
  )
  if (!is.null(x$conversion_rules)) {
    cat("Conversion policy:", x$conversion_rules$policy, "(coverage measured in days)\n")
  }
  if (!is.null(x$derived_from)) {
    cat(
      "Derived from: ",
      x$derived_from$id,
      if (!is.null(x$derived_from$version)) paste0(", ", x$derived_from$version),
      "\n",
      sep = ""
    )
  }
  invisible(x)
}

#' @noRd
#' @export
as.data.frame.agecraft_scheme <- function(x, row.names = NULL, optional = FALSE, ...) {
  x <- interval_scheme_current(x)
  validate_age_scheme(x)
  g <- x$intervals
  out <- data.frame(
    scheme_id = x$id,
    group_index = seq_along(g),
    label = names(g),
    start = ivs::iv_start(g),
    end = ivs::iv_end(g),
    unit = get_unit(g),
    row.names = row.names,
    check.names = !optional,
    stringsAsFactors = FALSE
  )
  attr(out, "scheme_metadata") <- x[setdiff(names(x), "intervals")]
  out
}
