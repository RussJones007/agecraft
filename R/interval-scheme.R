# Private extension boundary: concrete schemes validate their own coordinates.
# No default method: a parent tag alone cannot establish a coordinate domain.
interval_scheme_assess <- function(x) UseMethod("interval_scheme_assess")
#' @noRd
#' @exportS3Method NULL
interval_scheme_assess.agecraft_scheme <- function(x) age_scheme_assess(x)

interval_scheme_assess_impl <- function(
  x,
  predicate,
  validate_intervals,
  validate_domain,
  overlaps,
  category_labels = names
) {
  for (flag in c("warn_overlap", "warn_incomplete")) {
    preference <- attr(x, flag, exact = TRUE)
    if (!is.null(preference)) age_scheme_check_warning_flag(preference, flag)
  }
  required <- c(
    "intervals",
    "id",
    "name",
    "allow_overlap",
    "domain",
    "complete",
    "purpose",
    "provenance",
    "source",
    "reference",
    "version",
    "publication_date",
    "verified",
    "notes"
  )
  if (
    !predicate(x) ||
      !is.list(x) ||
      !(identical(names(x), required) ||
        identical(names(x), c(required, "derived_from")))
  ) {
    age_abort("x must be an age_scheme with all required fields")
  }
  ancestry <- x$derived_from
  if (!is.null(ancestry)) {
    if (
      !is.list(ancestry) ||
        is.object(ancestry) ||
        !identical(
          names(ancestry),
          c("id", "version", "source", "provenance", "reference", "publication_date")
        )
    ) {
      age_abort("derived_from must contain id, version, source, provenance, reference and publication_date")
    }
    for (field in names(ancestry)) {
      value <- ancestry[[field]]
      if (field != "id" && is.null(value)) {
        next
      }
      if (!is.character(value) || length(value) != 1L || is.na(value) || !nzchar(trimws(value))) {
        age_abort("derived_from ", field, " must be a nonblank character scalar or optional NULL")
      }
    }
    age_scheme_validate_publication_date(ancestry$publication_date)
    if (!grepl("^[A-Za-z][A-Za-z0-9_-]*$", ancestry$id) || identical(x$id, ancestry$id)) {
      age_abort("a derivative requires a valid ancestor id distinct from its current id")
    }
  }
  for (field in c("id", "name", "purpose", "provenance", "source", "reference", "version", "notes")) {
    value <- x[[field]]
    optional <- !field %in% c("id", "name")
    if (optional && is.null(value)) {
      next
    }
    if (!is.character(value) || length(value) != 1L || is.na(value) || !nzchar(trimws(value))) {
      age_abort(field, " must be a nonblank character scalar")
    }
  }
  age_scheme_validate_publication_date(x$publication_date)
  if (!grepl("^[A-Za-z][A-Za-z0-9_-]*$", x$id)) {
    age_abort("id must start with a letter and contain letters, digits, _ or -")
  }
  if (!is.logical(x$allow_overlap) || length(x$allow_overlap) != 1L || is.na(x$allow_overlap)) {
    age_abort("allow_overlap must be TRUE or FALSE")
  }
  if (!is.logical(x$complete) || length(x$complete) != 1L) {
    age_abort("complete must be TRUE, FALSE or NA")
  }
  if (!is.logical(x$verified) || length(x$verified) != 1L || is.na(x$verified)) {
    age_abort("verified must be TRUE or FALSE")
  }
  if (x$verified && any(vapply(x[c("source", "reference", "version")], is.null, logical(1)))) {
    age_abort("verified schemes require source, reference and version")
  }
  g <- x$intervals
  validate_intervals(g)
  labels <- category_labels(g)
  if (
    is.null(labels) ||
      length(labels) != length(g) ||
      anyNA(labels) ||
      any(!nzchar(trimws(labels))) ||
      anyDuplicated(labels)
  ) {
    age_abort("intervals require unique nonblank names")
  }
  if (!is.null(x$domain)) {
    validate_domain(g, x$domain)
  }
  coverage <- interval_scheme_coverage(g, x$domain, overlaps)
  if (!x$allow_overlap && coverage$overlaps) {
    age_abort("intervals must not overlap when allow_overlap is FALSE")
  }
  if (!is.na(x$complete) && x$complete != coverage$covered) {
    age_abort("complete does not agree with domain coverage")
  }
  coverage
}

# Compare keys only after explicit dispatch on the original coordinate class.
# Specialized keys must retain types; no shared numeric conversion is permitted.
interval_scheme_definition <- function(x, data = x) {
  list(coordinate_class = class(x)[1L], definition = interval_scheme_definition_key(x, data))
}
interval_scheme_definition_key <- function(x, data) {
  UseMethod("interval_scheme_definition_key")
}
#' @noRd
#' @exportS3Method NULL
interval_scheme_definition_key.agecraft_scheme <- function(x, data) {
  age_scheme_definition(data)
}

# Read earlier development schemas without mutating saved objects. New public
# calls have no type alias; a real edit writes the current field names.
interval_scheme_current <- function(x) {
  if (!is.list(x) || !"type" %in% names(x) || "allow_overlap" %in% names(x)) {
    return(x)
  }
  fields <- unclass(x)
  policy <- fields[["type"]]
  if (
    !is.character(policy) ||
      length(policy) != 1L ||
      is.na(policy) ||
      !policy %in% c("partition", "classification")
  ) {
    age_abort("Legacy scheme type must be partition or classification; reconstruct the scheme")
  }
  names(fields)[names(fields) == "type"] <- "allow_overlap"
  fields[["allow_overlap"]] <- policy == "classification"
  attr(fields, "class") <- attr(x, "class", exact = TRUE)
  fields
}

# Dates remain character scalars so partial publication dates retain their precision.
age_scheme_validate_publication_date <- function(x) {
  if (is.null(x)) {
    return(invisible(x))
  }
  if (!is.character(x) || length(x) != 1L || is.na(x) || !grepl("^[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?$", x)) {
    age_abort("publication_date must be NULL or a date in YYYY, YYYY-MM or YYYY-MM-DD form")
  }
  full <- switch(as.character(nchar(x)), `4` = paste0(x, "-01-01"), `7` = paste0(x, "-01"), `10` = x)
  parsed <- suppressWarnings(as.Date(full, format = "%Y-%m-%d"))
  if (is.na(parsed) || format(parsed, "%Y-%m-%d") != full) {
    age_abort("publication_date must identify a valid calendar date")
  }
  invisible(x)
}
