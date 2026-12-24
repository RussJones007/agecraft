#' @noRd
#' @importFrom utils toBibtex
#' @export
toBibtex.agecraft_scheme <- function(object, ...) {
  toBibtex.agecraft_interval_scheme(object, ...)
}

#' @noRd
#' @export
toBibtex.agecraft_interval_scheme <- function(object, ...) {
  interval_scheme_assess(object)
  known <- function(x) x %||% "unknown"
  note <- c(paste0("Scheme ID: ", object$id),
            paste0("Source: ", known(object$source)),
            paste0("Reference: ", known(object$reference)),
            paste0("Version: ", known(object$version)),
            paste0("Source verification claimed: ", object$verified))
  for (field in c("publication_date", "purpose", "notes")) {
    if (!is.null(object[[field]])) {
      note <- c(note, paste0(field, ": ", object[[field]]))
    }
  }
  if (!is.null(object$derived_from)) {
    ancestor <- object$derived_from
    note <- c(note, paste0("Adapted from scheme: ", ancestor$id))
    for (field in c("version", "source", "provenance", "reference", "publication_date")) {
      note <- c(note, paste0("Ancestor ", field, ": ", known(ancestor[[field]])))
    }
  }
  published <- c(object$provenance, object$source)
  reference <- object$reference
  url <- if (!is.null(reference) && grepl("^https?://", reference)) reference
  entry <- utils::bibentry(
    bibtype = "Misc", key = object$id, title = object$name,
    howpublished = if (length(published)) paste(published, collapse = ": "),
    year = if (!is.null(object$publication_date)) substr(object$publication_date, 1, 4),
    url = url, note = paste(note, collapse = "; ")
  )
  utils::toBibtex(entry, ...)
}
