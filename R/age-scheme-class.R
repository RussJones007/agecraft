#' Organize age interval definitions and provenance
#'
#' A scheme contains an existing [age_interval()] vector and scheme-level metadata like
#' its purpose, organization that created it, reference URL or citation, version and notes.
#' It documents age definitions and their provenance; constructing a scheme does
#' not assign observations to statistical groups. Intervals are left-closed and
#' right-open `[start, end)`. Schemes can contain overlaps, gaps, or both.
#'
#' @param intervals A nonempty `age_interval` vector with an explicit time unit and
#'   unique, nonblank names for every category. Missing intervals are not allowed.
#' @param id Stable machine identifier, using letters, digits, underscores or
#'   hyphens and starting with a letter.
#' @param name Nonblank human-readable title. For `$<-`, the exact field name
#'   to replace; changing the title field `name` is descriptive, not substantive.
#' @param type Validation policy: `"partition"` (the default) rejects overlap;
#'   `"classification"` permits it. Neither policy requires complete coverage.
#'   The policy name `"partition"` alone does not establish a mathematical
#'   partition; see the Overlap, completeness and partitions section.
#' @param domain NULL (the default) to infer the right-open domain from the
#'   smallest interval start and largest interval end, or two numeric bounds
#'   declaring an intended domain in the intervals' unit. All intervals must lie
#'   within an explicit domain. NULL retains automatic inference after edits.
#' @param purpose Optional nonblank character scalar describing the intended use.
#' @param organization Optional nonblank character scalar naming the organization
#'   responsible for issuing the original classification, such as an agency,
#'   research institution or local health department. Use NULL when unknown.
#' @param source Optional nonblank character scalar identifying the document,
#'   dataset or specification from which the interval definitions were obtained.
#'   This identifies the resource, whereas `organization` identifies its issuer.
#' @param reference Optional nonblank character scalar giving the source URL or
#'   citation.
#' @param version Optional nonblank character scalar identifying the source
#'   edition or version, not a claim of current authority.
#' @param notes Optional nonblank character scalar with additional context.
#' @param warn_overlap,warn_incomplete Logical scalars, both TRUE by default.
#'   Warn about overlapping classification intervals, or gaps within an explicit
#'   domain, respectively. Use FALSE to acknowledge an intentional condition.
#'   These preferences are retained on the object for subsequent edits and are
#'   not part of its definition or provenance. Older objects use TRUE defaults.
#' @param verified Logical scalar; TRUE requires source, reference and version.
#'   This records the caller's verification claim; the constructor cannot verify
#'   an external source. Legacy built-ins are unverified.
#' @return `age_scheme()` returns a validated S3 scheme. `is_age_scheme()` returns
#'   a logical scalar. `validate_age_scheme()` invisibly returns the valid object
#'   or errors. `scheme_intervals()` returns its `age_interval` vector. Replacement
#'   methods return the validated updated scheme.
#' @details Scheme units must be second, minute, hour, day, week, month or year.
#'   Completeness is calculated by subtracting the intervals' coverage from the
#'   effective domain using [ivs::iv_set_difference()]. With `domain = NULL`,
#'   [ivs::iv_span()] supplies that domain. Internal gaps make coverage incomplete;
#'   overlap does not itself make coverage incomplete. An inferred domain cannot
#'   detect missing coverage outside the intervals' outer bounds. Supply an
#'   explicit domain, such as `c(0, Inf)`, when those outside ages are intended
#'   to be covered. `summary(x)$domain` reports the effective bounds and
#'   `summary(x)$domain_inferred` distinguishes inferred from explicit domains.
#'   The stored `domain` remains NULL for automatic inference. `x$complete` is
#'   calculated at construction and after edits and cannot be assigned directly.
#'   To require complete coverage, check `isTRUE(summary(x)$complete)`.
#' @section Construction and edit warnings:
#' `domain = NULL` infers the smallest enclosing span. Internal gaps are reported
#' by summaries but do not trigger an incomplete-coverage warning. Inference
#' cannot detect omitted ages beyond that span. An explicit domain declares
#' intended coverage: uncovered ranges trigger a warning unless
#' `warn_incomplete = FALSE`. Intervals outside an explicit domain still error.
#'
#' Overlapping classifications warn unless `warn_overlap = FALSE`; the
#' `type = "partition"` policy still rejects overlaps. Both warnings may occur
#' for one construction. Edits warn when changed bounds overlap or when an
#' explicit domain acquires different uncovered ranges. Descriptive edits,
#' printing, summaries, classification, and routine validation remain quiet.
#' Warning preferences survive validated edits and serialization. Reconstruct
#' with the desired arguments to choose different preferences.
#'
#'   Validation checks the complete stored `age_interval` representation, including
#'   interval fields, bounds, units, category names and the actual `below`, `sep`
#'   and `above` display symbols. Malformed metadata is rejected without repair
#'   or substitution of defaults. Custom scalar-string display symbols remain
#'   valid. Structural validation does not independently verify external sources.
#'   Ordinary replacement validates the completed candidate; invalid edits error
#'   without changing the original. Identical intervals overlap, so the
#'   `type = "partition"` policy rejects them.
#'   Classifications permit identical intervals with distinct category names:
#'   each name represents a separate category, and [classify_age_scheme()] returns
#'   every membership with its original label and category index. Duplicate names
#'   are invalid in either scheme type.
#' @section Overlap, completeness and partitions:
#' Non-overlapping intervals share no age values; overlapping intervals share at
#' least one. Complete intervals cover every age in the effective domain;
#' incomplete intervals leave one or more ages in that domain uncovered.
#' Overlap and completeness are independent. All four combinations are valid
#' representations, using `type = "classification"` when overlaps are present.
#'
#' A partition is both complete and non-overlapping relative to a defined age
#' domain. This is a derived property, regardless of the scheme's `type` policy.
#' The existing `type = "partition"` policy enforces only non-overlap and can
#' accept gaps. Use `summary(x)` to inspect `complete`, `overlaps`, `gaps` and
#' the effective `domain`; `isTRUE(summary(x)$complete) &&
#' !summary(x)$overlaps` checks both properties without storing extra metadata.
#'
#' Analytical operations have their own requirements. [categorize_age()] errors
#' by default on multiple matches and offers explicit single-match policies.
#' [classify_age_scheme()] returns every membership. A valid overlapping scheme
#' does not make its categories suitable for additive population totals.
#' @section Editing local copies:
#' Schemes are independent R value objects. Copy with `modified <- original`,
#' then edit using `$<-`, `[[<-` or batch `[<-` replacement. Substantive changes
#' to bounds, units, ordered category labels, category order, type or domain
#' create a derivative. Completeness is recalculated automatically. Display
#' symbols, title, purpose and notes
#' are descriptive/cosmetic; valid changes to these preserve status. Identical
#' definition assignments do not create derivatives or reset verification.
#'
#' New objects have `derived_from = NULL`. The first substantive edit records
#' the parent's `id`, `version`, `source`, `organization` and `reference` there,
#' assigns an `_derived` ID, clears the current version and sets `verified = FALSE`.
#' Subsequent edits retain that first ancestry and do not restore verification,
#' even when reverting the definition. Generated IDs are predictable local names,
#' not globally unique. An explicitly supplied distinct ID or version in a batch
#' is retained. Source, organization, reference, ID or version changes also create
#' ancestry on first change and clear verification. Inherited source/citation
#' fields remain attribution, not verification of the derivative. A later explicit
#' `verified = TRUE` remains a caller's claim requiring source, reference and version;
#' substantive or asserted-source changes always clear it, even in a batch that
#' also assigns TRUE.
#'
#' `derived_from` is protected from ordinary replacement. Use one exact field name
#' or position for `[[<-`; recursive indices are rejected. Use a list of values
#' for atomic batch edits, for example `x[c("intervals", "domain")] <- list(g, c(0, Inf))`.
#' Each completed assignment must be valid; batch related policy/interval changes
#' rather than relying on an invalid intermediate object. Optional fields can be
#' cleared with NULL without deleting schema fields.
#'
#' Older serialized schemes without `derived_from` remain readable and valid.
#' Legacy unknown completeness is calculated in summaries and normalized on
#' subsequent edits; inspection does not modify the original object.
#' Their first tracked edit records their then-current metadata, not an invented
#' historical lineage. Deliberate class removal, `unclass()` or reconstruction
#' bypasses tracking. No definition snapshots or change histories are stored;
#' validation checks structure and ancestry shape, not historical authenticity.
#' @seealso [categorize_age()], [classify_age_scheme()], [get_age_scheme()]
#' @examples
#' g <- age_interval(c(0, 18, 65), c(18, 65, Inf), unit = "year")
#' names(g) <- c("Children", "Adults", "Older adults")
#' s <- age_scheme(g, "example", "Example bands")
#' s
#' scheme_intervals(s)
#' summary(s)
#' # Illustrative overlapping definitions, without an external authority claim.
#' g <- age_interval(c(10, 15, 10), c(20, 25, 25), unit = "year")
#' names(g) <- c("Adolescents", "Youth", "Young people")
#' overlapping <- age_scheme(g, "overlap_example", "Overlapping age definitions",
#'                           type = "classification", domain = c(10, 25))
#' summary(overlapping) # Complete over [10, 25), with overlaps.
#' # The same intervals are incomplete over the wider domain [0, 25).
#' wider <- overlapping
#' wider$domain <- c(0, 25)
#' summary(wider)
#' @export
age_scheme <- function(intervals, id, name, type = c("partition", "classification"),
                       domain = NULL, purpose = NULL,
                       organization = NULL, source = NULL, reference = NULL,
                       version = NULL, verified = FALSE, notes = NULL,
                       warn_overlap = TRUE, warn_incomplete = TRUE) {
  age_scheme_check_warning_flag(warn_overlap, "warn_overlap")
  age_scheme_check_warning_flag(warn_incomplete, "warn_incomplete")
  type <- match.arg(type)
  x <- structure(list(intervals = intervals, id = id, name = name, type = type,
                      domain = domain, complete = NA, purpose = purpose,
                      organization = organization, source = source,
                      reference = reference, version = version,
                      verified = verified, notes = notes, derived_from = NULL), class = "age_scheme")
  coverage <- age_scheme_assess(x)
  x <- unclass(x)
  x$complete <- coverage$covered
  class(x) <- "age_scheme"
  if (!warn_overlap) attr(x, "warn_overlap") <- FALSE
  if (!warn_incomplete) attr(x, "warn_incomplete") <- FALSE
  age_scheme_warn(x, coverage)
  x
}

#' @rdname age_scheme
#' @param x An object to identify, validate, or inspect.
#' @export
is_age_scheme <- function(x) inherits(x, "age_scheme")

#' @rdname age_scheme
#' @export
scheme_intervals <- function(x) {
  validate_age_scheme(x)
  x$intervals
}

#' @rdname age_scheme
#' @export
validate_age_scheme <- function(x) {
  age_scheme_assess(x)
  invisible(x)
}

# Validate before returning the coverage assessment for internal consumers.
age_scheme_assess <- function(x) {
  for (flag in c("warn_overlap", "warn_incomplete")) {
    preference <- attr(x, flag, exact = TRUE)
    if (!is.null(preference)) age_scheme_check_warning_flag(preference, flag)
  }
  required <- c("intervals", "id", "name", "type", "domain", "complete", "purpose",
                "organization", "source", "reference", "version", "verified", "notes")
  if (!is_age_scheme(x) || !is.list(x) || !(identical(names(x), required) ||
        identical(names(x), c(required, "derived_from")))) {
    stop("x must be an age_scheme with all required fields", call. = FALSE)
  }
  ancestry <- x$derived_from
  if (!is.null(ancestry)) {
    if (!is.list(ancestry) || is.object(ancestry) ||
        !identical(names(ancestry), c("id", "version", "source", "organization", "reference"))) {
      stop("derived_from must contain id, version, source, organization and reference", call. = FALSE)
    }
    for (field in names(ancestry)) {
      value <- ancestry[[field]]
      if (field != "id" && is.null(value)) next
      if (!is.character(value) || length(value) != 1L || is.na(value) ||
          !nzchar(trimws(value))) {
        stop("derived_from ", field, " must be a nonblank character scalar or optional NULL",
             call. = FALSE)
      }
    }
    if (!grepl("^[A-Za-z][A-Za-z0-9_-]*$", ancestry$id) || identical(x$id, ancestry$id)) {
      stop("a derivative requires a valid ancestor id distinct from its current id", call. = FALSE)
    }
  }
  for (field in c("id", "name", "type", "purpose", "organization", "source",
                  "reference", "version", "notes")) {
    value <- x[[field]]
    optional <- !field %in% c("id", "name", "type")
    if (optional && is.null(value)) next
    if (!is.character(value) || length(value) != 1L || is.na(value) ||
        !nzchar(trimws(value))) {
      stop(field, " must be a nonblank character scalar", call. = FALSE)
    }
  }
  if (!grepl("^[A-Za-z][A-Za-z0-9_-]*$", x$id)) {
    stop("id must start with a letter and contain letters, digits, _ or -", call. = FALSE)
  }
  if (!x$type %in% c("partition", "classification")) {
    stop("type must be partition or classification", call. = FALSE)
  }
  if (!is.logical(x$complete) || length(x$complete) != 1L) {
    stop("complete must be TRUE, FALSE or NA", call. = FALSE)
  }
  if (!is.logical(x$verified) || length(x$verified) != 1L || is.na(x$verified)) {
    stop("verified must be TRUE or FALSE", call. = FALSE)
  }
  if (x$verified && any(vapply(x[c("source", "reference", "version")],
                               is.null, logical(1)))) {
    stop("verified schemes require source, reference and version", call. = FALSE)
  }
  g <- x$intervals
  if (!is_age_interval(g)) {
    stop("intervals must be a nonempty age_interval vector", call. = FALSE)
  }
  validate_age_interval(g)
  if (!length(g)) {
    stop("intervals must be a nonempty age_interval vector", call. = FALSE)
  }
  unit <- get_unit(g)
  if (!is.character(unit) || length(unit) != 1L || is.na(unit) ||
      !unit %in% c("second", "minute", "hour", "day", "week", "month", "year")) {
    stop("intervals require an explicit supported time unit", call. = FALSE)
  }
  if (anyNA(ivs::iv_start(g)) || anyNA(ivs::iv_end(g))) {
    stop("intervals cannot contain missing intervals", call. = FALSE)
  }
  labels <- attr(g, "group_names", exact = TRUE)
  if (is.null(labels) || length(labels) != length(g) || anyNA(labels) ||
      any(!nzchar(trimws(labels))) || anyDuplicated(labels)) {
    stop("intervals require unique nonblank names", call. = FALSE)
  }
  if (!is.null(x$domain)) {
    d <- x$domain
    if (!is.numeric(d) || is.object(d) || length(d) != 2L || anyNA(d) ||
        !is.finite(d[1]) || d[1] < 0 || d[2] <= d[1]) {
      stop("domain must be two numeric bounds with 0 <= start < end", call. = FALSE)
    }
    if (any(ivs::iv_start(g) < d[1] | ivs::iv_end(g) > d[2])) {
      stop("intervals must lie within domain", call. = FALSE)
    }
  }
  coverage <- age_scheme_coverage(g, x$domain)
  if (x$type == "partition" && coverage$overlaps) {
    stop("partition intervals must not overlap", call. = FALSE)
  }
  if (!is.na(x$complete) && x$complete != coverage$covered) {
    stop("complete does not agree with domain coverage", call. = FALSE)
  }
  coverage
}
