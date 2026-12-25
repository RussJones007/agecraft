#' Choose and share documented age schemes
#'
#' Read a named list of [age_scheme()] objects or retrieve one scheme by its
#' machine identifier.
#'
#' @param id Exact, case-sensitive identifier from `names(list_age_schemes())`.
#' @return `list_age_schemes()` returns a named list of validated `agecraft_scheme`
#'   objects. Each list name equals the corresponding object's `id`.
#'   `get_age_scheme()` returns one scheme.
#' @details
#' Both functions use the registry selected by `agecraft.schemes_file`,
#' defaulting to the bundle. Each call reads and validates the complete selected
#' registry without fallback. See [agecraft_options] for the setting and its
#' effect on classification definitions.
#'
#' Assign `schemes <- list_age_schemes()` to use IDE completion on `schemes$`.
#' This local list is a snapshot: call `list_age_schemes()` again to read an updated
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
#' schemes <- list_age_schemes()
#' names(schemes) # Inspect the available identifiers without printing every scheme.
#' epa <- schemes$epa_childhood_exposure_2005
#' epa
#' interval_definitions(epa)
#' ages <- age(c(0, 1, 6, 12, 24), unit = "month")
#' ages
#' age_group(ages, by = epa)
#'
#' # Share a registry; restore the option and remove the temporary file on exit.
#' read_shared_scheme <- function(schemes, id) {
#'   path <- tempfile(fileext = ".rds")
#'   on.exit(unlink(path), add = TRUE)
#'   saveRDS(schemes, path)
#'   previous <- options(agecraft.schemes_file = path)
#'   on.exit(options(previous), add = TRUE)
#'   get_age_scheme(id)
#' }
#' read_shared_scheme(schemes, "epa_childhood_exposure_2005")
#' @name age_scheme_registry
NULL

#' @rdname age_scheme_registry
#' @export
list_age_schemes <- function() {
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
get_age_scheme <- function(id) {
  schemes <- list_age_schemes()
  if (!is.character(id) || length(id) != 1L || is.na(id) || !id %in% names(schemes)) {
    age_abort("Unknown scheme id; use names(list_age_schemes()) for available identifiers")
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
