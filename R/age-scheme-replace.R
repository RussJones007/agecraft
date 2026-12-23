# Ephemeral comparison key: labels and order are definition content, while display
# symbols and unrelated attributes are cosmetic. No snapshot is stored.
age_scheme_definition <- function(x) {
  x <- interval_scheme_current(x)
  g <- x$intervals
  validate_age_interval(g)
  list(start = unname(ivs::iv_start(g)), end = unname(ivs::iv_end(g)),
       unit = get_unit(g), labels = unname(names(g)), allow_overlap = unname(x$allow_overlap),
       domain = if (is.null(x$domain)) NULL else as.double(x$domain))
}

# All public replacement forms commit one fully validated candidate. Raw list
# writes avoid recursive dispatch and preserve NULL-valued schema fields.
age_scheme_update <- function(x, fields, values) {
  interval_scheme_update(x, fields, values)
}

interval_scheme_update <- function(x, fields, values) {
  previous_coverage <- interval_scheme_assess(x)
  if ("complete" %in% fields) {
    age_abort("complete is calculated from intervals and domain and cannot be assigned")
  }
  before <- unclass(interval_scheme_current(x))
  editable <- setdiff(names(before), c("derived_from", "complete"))
  if (anyNA(fields) || any(!fields %in% editable) || anyDuplicated(fields)) {
    age_abort("Replace known scheme fields exactly once; derived_from is protected")
  }
  candidate <- before
  candidate[fields] <- values
  if (is_mixed_age_scheme(x)) {
    if ("intervals" %in% fields) {
      age_abort("Replace bands rather than normalized mixed-scheme intervals")
    }
    candidate$bands <- mixed_scheme_bands(candidate$bands)
    candidate$intervals <- mixed_scheme_intervals(candidate$bands, candidate$conversion_rules)
  }
  if (identical(candidate, before)) return(x)
  if (!"derived_from" %in% names(candidate)) candidate["derived_from"] <- list(NULL)
  substantive <- !identical(interval_scheme_definition(x, before),
                             interval_scheme_definition(x, candidate))
  identity_fields <- c("id", "version", "source", "provenance", "reference", "publication_date")
  source_changed <- !identical(before[identity_fields], candidate[identity_fields])
  if (substantive || source_changed) {
    if (is.null(candidate$derived_from)) {
      candidate["derived_from"] <- list(before[identity_fields])
      if (!"id" %in% fields || identical(candidate$id, before$id)) {
        candidate$id <- paste0(before$id, "_derived")
      }
    }
    candidate$verified <- FALSE
    # The ancestor's edition does not describe a changed definition. An explicit
    # replacement version is a caller-supplied local/source claim, not inferred.
    if (!"version" %in% fields) candidate["version"] <- list(NULL)
  }
  candidate$complete <- NA
  class(candidate) <- class(x)
  coverage <- interval_scheme_assess(candidate)
  candidate <- unclass(candidate)
  candidate$complete <- coverage$covered
  class(candidate) <- class(x)
  age_scheme_warn(candidate, coverage, previous = x,
                  previous_coverage = previous_coverage)
  candidate
}

#' @rdname age_scheme
#' @param value Replacement value; use a list of values for batch `[` replacement.
#' @export
`$<-.agecraft_scheme` <- function(x, name, value) {
  `$<-.agecraft_interval_scheme`(x, name, value)
}

#' @rdname age_scheme
#' @export
`$<-.agecraft_interval_scheme` <- function(x, name, value) {
  interval_scheme_update(x, name, list(value))
}

#' @rdname age_scheme
#' @param ... For `[[<-`, one exact field name or positive field position.
#'   Recursive indices and multidimensional replacement are not supported.
#' @export
`[[<-.agecraft_scheme` <- function(x, ..., value) {
  `[[<-.agecraft_interval_scheme`(x, ..., value = value)
}

#' @rdname age_scheme
#' @export
`[[<-.agecraft_interval_scheme` <- function(x, ..., value) {
  indices <- list(...)
  if (length(indices) != 1L || length(indices[[1]]) != 1L || is.list(indices[[1]])) {
    age_abort("Use one exact scheme field; recursive [[<- indices are not supported")
  }
  index <- indices[[1]]
  if (is.numeric(index)) {
    if (is.na(index) || !is.finite(index) || index != trunc(index) || index < 1 || index > length(x)) {
      age_abort("Invalid scheme field position")
    }
    index <- names(interval_scheme_current(x))[index]
  }
  if (!is.character(index)) age_abort("Use an exact field name or position")
  interval_scheme_update(x, index, list(value))
}

#' @rdname age_scheme
#' @param i Fields to replace, using exact names, numeric positions or logical indices.
#' @export
`[<-.agecraft_scheme` <- function(x, i, ..., value) {
  `[<-.agecraft_interval_scheme`(x, i, ..., value = value)
}

#' @rdname age_scheme
#' @export
`[<-.agecraft_interval_scheme` <- function(x, i, ..., value) {
  if (length(list(...))) age_abort("Scheme replacement has one field dimension")
  positions <- stats::setNames(seq_along(x), names(interval_scheme_current(x)))
  if (!missing(i)) {
    if (!(is.character(i) || is.numeric(i) || is.logical(i)) ||
        (is.numeric(i) && any(!is.finite(i) | i != trunc(i)))) {
      age_abort("Invalid scheme field indices")
    }
    positions <- positions[i]
  }
  if (anyNA(positions)) age_abort("Unknown or missing scheme field indices")
  fields <- names(interval_scheme_current(x))[unname(positions)]
  if (is_age_interval(value) || inherits(value, "agecraft_interval_scheme") || is_age_scheme(value)) {
    age_abort("Use a list of replacement values, such as list(new_groups)")
  }
  values <- if (is.null(value)) rep(list(NULL), length(fields)) else as.list(value)
  if (length(values) != length(fields)) {
    age_abort("Supply one replacement value per selected scheme field")
  }
  interval_scheme_update(x, fields, values)
}
