#' Choose a documented age scheme
#'
#' Discover fourteen nonoverlapping classifications. Choose a
#' source-specific scheme for its reporting system, or an Agecraft-defined scheme
#' for the stated analytical purpose. Matching numerator and denominator age
#' definitions remains the analyst's responsibility.
#'
#' @param id Exact, case-sensitive identifier from `list_age_schemes()`.
#' @return `list_age_schemes()` returns a data frame with one row per scheme.
#'   It separates `id`, display `name`, and detailed `description`, and includes
#'   source type, organization, jurisdiction, programs, purpose, source title,
#'   reference URL, version, locator, publication date (when established),
#'   effective period, verification date, discovery method, normalization, source
#'   status and notes. `cut_points` and `category_labels` are semicolon-separated
#'   strings. `unit`, `allow_overlap` and `complete` describe the partition.
#'   Unestablished source dates and inapplicable references are `NA`.
#'   `get_age_scheme()` constructs an independent validated `agecraft_scheme`.
#' @details Built-ins use explicit year, month or day coordinates and left-closed,
#'   right-open intervals. Coverage follows the published scope: EPA covers
#'   birth to less than 21 years; the other schemes cover nonnegative ages.
#'   Inspect `unit`, `cut_points` and `normalization` before classification.
#'   The Diaz et al. scheme keeps neonatal day boundaries exact but approximates
#'   later years as 365 days; it does not implement calendar birthdays.
#'   The DRI scheme normalizes infant labels to two six-month periods.
#'   WHO supplies age bands only, without standard-population weights.
#'   Completed-year labels such as 5--9 mean `[5, 10)` years; Under 1 means
#'   `[0, 1)` years. Unknown age is not an interval.
#'
#'   External definitions have `verified = TRUE` following primary-source review
#'   on the recorded date; this verifies the documented bands, stated edition
#'   and recorded normalization,
#'   not their suitability for every analysis or their continued use after that
#'   date. Agecraft-defined schemes have `verified = FALSE` because no external
#'   specification is asserted. Their organization is Agecraft and version is 1.
#'   Publication date, reporting period, release date and verification date are
#'   distinct. Source inconsistencies are recorded explicitly in `notes`.
#'
#'   Scheme `name` is the concise display title; `purpose` is analytical use.
#'   The catalog description and source details are retained as labeled paragraphs
#'   in the scheme's existing `notes` property, including after serialization.
#'   The complete machine-readable catalog is installed at
#'   `system.file("extdata", "age-schemes.csv", package = "agecraft")`.
#'
#'   Classify unit-bearing ages, for example `age(x, unit = "year")`.
#'   For arbitrary regular bands use [age_interval()] and [age_scheme()].
#' @seealso [age_scheme()], [classify_age_scheme()]
#' @examples
#' catalog <- list_age_schemes()
#' catalog[c("id", "name", "source_type")]
#' s <- get_age_scheme("cdc_ilinet_2025")
#' categorize_age(age(c(2, 15, 70), unit = "year"), by = s)
#' s$notes
#'
#' # EPA uses months and ends before age 21.
#' epa <- get_age_scheme("epa_childhood_exposure_2005")
#' categorize_age(age(c(0, 1, 6, 12, 24), unit = "month"), by = epa)
#' epa$domain
#' @name age_scheme_registry
NULL

#' @rdname age_scheme_registry
#' @export
list_age_schemes <- function() {
  info <- age_scheme_registry_info()
  info$allow_overlap <- FALSE
  info$complete <- TRUE
  info
}

#' @rdname age_scheme_registry
#' @export
get_age_scheme <- function(id) {
  info <- age_scheme_registry_info()
  if (!is.character(id) || length(id) != 1L || is.na(id) || !id %in% info$id) {
    age_abort("Unknown scheme id; use list_age_schemes() for available identifiers")
  }
  row <- info[match(id, info$id), , drop = FALSE]
  cuts <- as.double(strsplit(row$cut_points, ";", fixed = TRUE)[[1L]])
  g <- age_interval(by = cuts, unit = row$unit)
  names(g) <- strsplit(row$category_labels, ";", fixed = TRUE)[[1L]]
  fields <- c("description", "source_type", "jurisdiction", "programs",
              "source_locator", "source_publication_date", "effective_period",
              "verification_date", "discovery_method", "normalization",
              "source_status", "notes")
  present <- fields[!vapply(row[fields], function(x) is.na(x) || !nzchar(x), logical(1))]
  notes <- paste(paste0(present, ": ", unlist(row[present], use.names = FALSE)),
                 collapse = "\n\n")
  age_scheme(g, id = id, name = row$name, allow_overlap = FALSE,
             domain = range(cuts), purpose = row$purpose,
             organization = row$organization, source = row$source,
             reference = if (is.na(row$reference)) NULL else row$reference,
             version = row$version, verified = row$verified, notes = notes)
}

age_scheme_registry_info <- function() {
  utils::read.csv(system.file("extdata", "age-schemes.csv", package = "agecraft",
                             mustWork = TRUE), stringsAsFactors = FALSE,
                  na.strings = "", fileEncoding = "UTF-8",
                  colClasses = c(verified = "logical"))
}
