#' Organize age interval definitions and provenance
#'
#' A scheme contains an existing [age_interval()] vector and scheme-level metadata like
#' its purpose, organization that created it, reference URL or citation, version and notes.
#' It documents age definitions and their provenance; constructing a scheme does
#' not assign observations to statistical groups. Intervals are left-closed and
#' right-open `[start, end)`. Schemes can contain overlaps, gaps, or both.
#'
#' Use [age_intervals()] as the common definition accessor and [units()] for
#' definition units. The class-specific accessor remains supported without
#' deprecation warnings.
#'
#' @param intervals A nonempty `agecraft_interval` vector with an explicit time unit and
#'   unique, nonblank names for every category. Missing intervals are not allowed.
#' @param id Stable machine identifier, using letters, digits, underscores or
#'   hyphens and starting with a letter.
#' @param name Nonblank human-readable title. For `$<-`, the exact field name
#'   to replace; changing the title field `name` is descriptive, not substantive.
#' @param allow_overlap Logical scalar. FALSE (the default) rejects overlapping
#'   intervals; TRUE permits them. This controls validation, independently of
#'   coverage completeness and the `warn_overlap` warning preference.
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
#'   an external source. See [list_age_schemes()] for built-in source verification details.
#' @return `age_scheme()` returns a validated S3 scheme. `is_age_scheme()` returns
#'   a logical scalar. `validate_age_scheme()` invisibly returns the valid object
#'   or errors. `scheme_intervals()` returns its `agecraft_interval` vector. Replacement
#'   methods return the validated updated scheme.
#' @aliases agecraft_scheme agecraft_interval_scheme
#' @section Scheme classes:
#' Newly constructed objects inherit from `agecraft_scheme` and
#' `agecraft_interval_scheme`, in that order. A scheme is one metadata list
#' containing interval definitions, rather than an interval vector. The parent
#' supplies citation, overlap inspection and validated metadata replacement.
#' Age schemes retain age-specific validation, units, display and classification.
#' Older serialized schemes without the parent remain supported. Inspection
#' leaves their classes unchanged; edits retain the input class. Reconstructing
#' with `age_scheme()` creates the current class vector.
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
#' `allow_overlap = FALSE` policy still rejects overlaps. Both warnings may occur
#' for one construction. Edits warn when changed bounds overlap or when an
#' explicit domain acquires different uncovered ranges. Descriptive edits,
#' printing, summaries, classification, and routine validation remain quiet.
#' Warning preferences survive validated edits and serialization. Reconstruct
#' with the desired arguments to choose different preferences.
#'
#'   Validation checks the complete stored `agecraft_interval` representation, including
#'   interval fields, bounds, units, category names and the actual `below`, `sep`
#'   and `above` display symbols. Malformed metadata is rejected without repair
#'   or substitution of defaults. Custom scalar-string display symbols remain
#'   valid. Structural validation does not independently verify external sources.
#'   Ordinary replacement validates the completed candidate; invalid edits error
#'   without changing the original. Identical intervals overlap, so the
#'   `allow_overlap = FALSE` policy rejects them.
#'   Classifications permit identical intervals with distinct category names:
#'   each name represents a separate category, and [classify_age_scheme()] returns
#'   every membership with its original label and category index. Duplicate names
#'   are invalid regardless of overlap permission.
#' @section Overlap, completeness and partitions:
#' Non-overlapping intervals share no age values; overlapping intervals share at
#' least one. Complete intervals cover every age in the effective domain;
#' incomplete intervals leave one or more ages in that domain uncovered.
#' Overlap and completeness are independent. All four combinations are valid
#' representations, using `allow_overlap = TRUE` when overlaps are present.
#'
#' A partition is both complete and non-overlapping relative to a defined age
#' domain. This is a derived property, regardless of the scheme's overlap policy.
#' The existing `allow_overlap = FALSE` policy enforces only non-overlap and can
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
#' to bounds, units, ordered category labels, category order, overlap permission or domain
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
#' Older serialized schemes with `type = "partition"` or
#' `type = "classification"` remain readable: inspection interprets these as
#' `allow_overlap = FALSE` or TRUE without changing the saved object. A validated
#' edit writes `allow_overlap` in place of `type`. New constructor calls and
#' named replacements require `allow_overlap`; there is no `type` argument alias.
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
#' age_intervals(s)
#' summary(s)
#' # Illustrative overlapping definitions, without an external authority claim.
#' g <- age_interval(c(10, 15, 10), c(20, 25, 25), unit = "year")
#' names(g) <- c("Adolescents", "Youth", "Young people")
#' overlapping <- age_scheme(g, "overlap_example", "Overlapping age definitions",
#'                           allow_overlap = TRUE, domain = c(10, 25))
#' summary(overlapping) # Complete over [10, 25), with overlaps.
#' # The same intervals are incomplete over the wider domain [0, 25).
#' wider <- overlapping
#' wider$domain <- c(0, 25)
#' summary(wider)
#' @export
age_scheme <- function(intervals, id, name, allow_overlap = FALSE,
                       domain = NULL, purpose = NULL,
                       organization = NULL, source = NULL, reference = NULL,
                       version = NULL, verified = FALSE, notes = NULL,
                       warn_overlap = TRUE, warn_incomplete = TRUE) {
  age_scheme_check_warning_flag(warn_overlap, "warn_overlap")
  age_scheme_check_warning_flag(warn_incomplete, "warn_incomplete")
  x <- structure(list(intervals = intervals, id = id, name = name, allow_overlap = allow_overlap,
                      domain = domain, complete = NA, purpose = purpose,
                      organization = organization, source = source,
                      reference = reference, version = version,
                      verified = verified, notes = notes, derived_from = NULL), class = c("agecraft_scheme", "agecraft_interval_scheme"))
  coverage <- age_scheme_assess(x)
  x <- unclass(x)
  x$complete <- coverage$covered
  class(x) <- c("agecraft_scheme", "agecraft_interval_scheme")
  if (!warn_overlap) attr(x, "warn_overlap") <- FALSE
  if (!warn_incomplete) attr(x, "warn_incomplete") <- FALSE
  age_scheme_warn(x, coverage)
  x
}

#' @rdname age_scheme
#' @param x An object to identify, validate, or inspect.
#' @export
is_age_scheme <- function(x) inherits(x, "agecraft_scheme")

#' @rdname age_scheme
#' @export
scheme_intervals <- function(x) {
  age_intervals.agecraft_scheme(x)
}

#' @rdname age_scheme
#' @export
validate_age_scheme <- function(x) {
  age_scheme_assess(x)
  invisible(x)
}

# Validate before returning the coverage assessment for internal consumers.
age_scheme_assess <- function(x) {
  if (is_mixed_age_scheme(x)) return(mixed_scheme_assess(x))
  x <- interval_scheme_current(x)
  interval_scheme_assess_impl(x, is_age_scheme, age_scheme_validate_intervals,
                              age_scheme_validate_domain, age_interval_has_overlaps,
                              function(g) attr(g, "group_names", exact = TRUE))
}

# Coordinate-specific checks retain their original ordering and diagnostics.
age_scheme_validate_intervals <- function(g) {
  if (!is_age_interval(g)) {
    age_abort("intervals must be a nonempty age_interval vector")
  }
  validate_age_interval(g)
  if (!length(g)) {
    age_abort("intervals must be a nonempty age_interval vector")
  }
  unit <- get_unit(g)
  if (!is.character(unit) || length(unit) != 1L || is.na(unit) ||
      !unit %in% c("second", "minute", "hour", "day", "week", "month", "year")) {
    age_abort("intervals require an explicit supported time unit")
  }
  if (anyNA(ivs::iv_start(g)) || anyNA(ivs::iv_end(g))) {
    age_abort("intervals cannot contain missing intervals")
  }
  invisible(g)
}

age_scheme_validate_domain <- function(g, d) {
    if (!is.numeric(d) || is.object(d) || length(d) != 2L || anyNA(d) ||
        !is.finite(d[1]) || d[1] < 0 || d[2] <= d[1]) {
      age_abort("domain must be two numeric bounds with 0 <= start < end")
    }
    if (any(ivs::iv_start(g) < d[1] | ivs::iv_end(g) > d[2])) {
      age_abort("intervals must lie within domain")
    }
  invisible(d)
}
