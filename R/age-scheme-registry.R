#' Choose and share documented age schemes
#'
#' Read a named list of [age_scheme()] objects, inspect a catalog derived from
#' those objects, or retrieve one scheme by its machine identifier.
#'
#' @param id Exact, case-sensitive identifier from `list_age_schemes()`.
#' @return `age_schemes()` returns a named list of validated `agecraft_scheme`
#'   objects. Each list name equals the corresponding object's `id`.
#'   `get_age_scheme()` returns one scheme. `list_age_schemes()` returns a data
#'   frame with one row per scheme, containing identity, purpose, provenance,
#'   citation, reference, version, publication date, attestation, notes, unit,
#'   group count, domain bounds, overlap policy and completeness. Unknown optional
#'   metadata is `NA`. The table is derived from the objects on every call.
#' @details
#' The bundled registry is installed at
#' `system.file("extdata", "age-schemes.rds", package = "agecraft")`.
#' Set `options(agecraft.schemes_file = "/shared/path/age-schemes.rds")` to
#' select a different registry. Set the option to NULL to use the bundled file.
#' The selected file supplies the entire registry. All three functions use the
#' same option, read the file on each call, and validate every scheme and key.
#' Missing, unreadable or invalid configured files error; no fallback is used.
#' An empty named list is permitted and produces a catalog with zero rows.
#'
#' Assign `schemes <- age_schemes()` to use IDE completion on `schemes$`.
#' This local list is a snapshot: call `age_schemes()` again to read an updated
#' file. Local edits follow ordinary R value semantics and do not write to disk.
#' Save a complete named list with `saveRDS(schemes, file)` to share it. When
#' replacing a shared file, write a temporary file in the same directory first
#' and rename it into place when the storage system supports atomic replacement,
#' so readers do not encounter a partially written registry.
#'
#' Each scheme carries its own metadata. `verified` records the creator's
#' attestation, not automatic source validation or suitability for an analysis.
#' Inspect its purpose, units, domain and notes before classifying observations.
#' EPA covers birth to less than 21 years in months. DRI infant bands are two
#' six-month periods. Diaz et al. uses exact neonatal day cuts and an explicit
#' fixed 365-day year approximation thereafter. WHO 2001 supplies age bands
#' without standard-population weights.
#' @seealso [age_scheme()], [classify_age_scheme()]
#' @examples
#' catalog <- list_age_schemes()
#' catalog[c("id", "name", "unit", "verified")]
#' schemes <- age_schemes()
#' epa <- schemes$epa_childhood_exposure_2005
#' categorize_age(age(c(0, 1, 6, 12, 24), unit = "month"), by = epa)
#'
#' # Share a complete registry, then select it for this session.
#' path <- tempfile(fileext = ".rds")
#' saveRDS(schemes, path)
#' previous <- options(agecraft.schemes_file = path)
#' get_age_scheme("epa_childhood_exposure_2005")
#' options(previous)
#' unlink(path)
#' @name age_scheme_registry
NULL

#' @rdname age_scheme_registry
#' @export
age_schemes <- function() {
  path <- getOption("agecraft.schemes_file")
  if (is.null(path)) {
    path <- system.file("extdata", "age-schemes.rds", package = "agecraft",
                        mustWork = TRUE)
  }
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !nzchar(trimws(path))) {
    age_abort("agecraft.schemes_file must be NULL or one nonblank file path")
  }
  path <- path.expand(path)
  if (!file.exists(path) || dir.exists(path) || file.access(path, 4L) != 0L) {
    age_abort("Scheme registry file is missing or unreadable: ", path)
  }
  schemes <- tryCatch(readRDS(path), error = function(e) {
    age_abort("Cannot read scheme registry file: ", path,
              problem = conditionMessage(e))
  })
  age_scheme_validate_registry(schemes)
  schemes
}

#' @rdname age_scheme_registry
#' @export
list_age_schemes <- function() {
  schemes <- age_schemes()
  text_fields <- c("id", "name", "purpose", "provenance", "source", "reference",
                   "version", "publication_date", "notes")
  out <- as.data.frame(stats::setNames(lapply(text_fields, function(field) {
    vapply(schemes, function(x) x[[field]] %||% NA_character_, character(1),
           USE.NAMES = FALSE)
  }), text_fields), stringsAsFactors = FALSE)
  out$verified <- vapply(schemes, `[[`, logical(1), "verified", USE.NAMES = FALSE)
  out$unit <- vapply(schemes, function(x) get_unit(x$intervals), character(1), USE.NAMES = FALSE)
  out$n_groups <- vapply(schemes, function(x) length(x$intervals), integer(1), USE.NAMES = FALSE)
  coverage <- lapply(schemes, function(x) age_scheme_coverage(x$intervals, x$domain))
  out$domain_start <- vapply(coverage, function(x) x$domain[1L], numeric(1), USE.NAMES = FALSE)
  out$domain_end <- vapply(coverage, function(x) x$domain[2L], numeric(1), USE.NAMES = FALSE)
  out$allow_overlap <- vapply(schemes, `[[`, logical(1), "allow_overlap", USE.NAMES = FALSE)
  out$complete <- vapply(coverage, `[[`, logical(1), "covered", USE.NAMES = FALSE)
  out
}

#' @rdname age_scheme_registry
#' @export
get_age_scheme <- function(id) {
  schemes <- age_schemes()
  if (!is.character(id) || length(id) != 1L || is.na(id) || !id %in% names(schemes)) {
    age_abort("Unknown scheme id; use list_age_schemes() for available identifiers")
  }
  schemes[[id]]
}

age_scheme_validate_registry <- function(schemes) {
  keys <- names(schemes)
  if (!is.list(schemes) || is.object(schemes) ||
      (length(schemes) && (is.null(keys) || anyNA(keys) ||
        any(!nzchar(trimws(keys))) || anyDuplicated(keys)))) {
    age_abort("Scheme registry must be a named list with unique nonblank identifiers")
  }
  for (i in seq_along(schemes)) {
    scheme <- schemes[[i]]
    tryCatch(validate_age_scheme(scheme), error = function(e) {
      age_abort("Invalid scheme in registry: ", keys[i], problem = conditionMessage(e))
    })
    if (!identical(keys[i], scheme$id)) {
      age_abort("Scheme registry key must match the object's id: ", keys[i])
    }
  }
  invisible(schemes)
}
