#' Age schemes: definitions, coverage, and provenance
#'
#' @name agecraft_scheme
#' @aliases agecraft_interval_scheme
#' @description
#' An `agecraft_scheme` keeps named age intervals together with their purpose,
#' source, and other provenance. It is one reusable definition that you can
#' apply to many observations. Use [age_scheme()] to create a scheme and
#' [categorize_age()] or [classify_age_scheme()] to classify observations.
#'
#' A scheme contains an [agecraft_interval] vector. It can have gaps or
#' overlaps; its coverage is assessed against an inferred or explicit domain.
#' Constructing or validating a scheme checks its structure, not the authority
#' of its source.
#' @section Scheme classes:
#' Objects created with [age_scheme()] inherit from `agecraft_scheme` and
#' `agecraft_interval_scheme`, in that order. Each scheme is a metadata list
#' containing an interval vector. The parent supplies citation, overlap
#' inspection and validated metadata replacement. Age schemes retain
#' age-specific validation, units, display and classification.
#' @section Domain and coverage:
#' Scheme units must be second, minute, hour, day, week, month or year.
#' Completeness is calculated by subtracting the intervals' coverage from the
#' effective domain using [ivs::iv_set_difference()]. With `domain = NULL`,
#' [ivs::iv_span()] supplies that domain. Internal gaps make coverage
#' incomplete;   overlap does not itself make coverage incomplete. An inferred
#' domain cannot   detect missing coverage outside the intervals' outer bounds.
#' Supply an   explicit domain, such as `c(0, Inf)`, when those outside ages
#' are intended   to be covered. `summary(x)$domain` reports the effective
#' bounds and   `summary(x)$domain_inferred` distinguishes inferred from
#' explicit domains.   The stored `domain` remains NULL for automatic
#' inference. `x$complete` is   calculated at construction and after edits and
#' cannot be assigned directly.   To require complete coverage, check
#' `isTRUE(summary(x)$complete)`.
#' @section Construction and edit warnings:
#' `domain = NULL` infers the smallest enclosing span. Internal gaps are
#' reported by summaries but do not trigger an incomplete-coverage warning.
#' Inference cannot detect omitted ages beyond that span. An explicit domain
#' declares intended coverage: uncovered ranges trigger a warning unless
#' `warn_incomplete = FALSE`. Intervals outside an explicit domain still error.
#'
#' Overlapping classifications warn unless `warn_overlap = FALSE`; the
#' `allow_overlap = FALSE` policy still rejects overlaps. Both warnings may
#' occur for one construction. Edits warn when changed bounds overlap or when
#' an explicit domain acquires different uncovered ranges. Descriptive edits,
#' printing, summaries, classification, and routine validation remain quiet.
#' Warning preferences survive validated edits and serialization. Reconstruct
#' with the desired arguments to choose different preferences.
#'
#'   Validation checks the complete stored `agecraft_interval` representation,
#' including   interval fields, bounds, units, category names and the actual
#' `below`, `sep`   and `above` display symbols. Malformed metadata is rejected
#' without repair   or substitution of defaults. Custom scalar-string display
#' symbols remain   valid. Structural validation does not independently verify
#' external sources.   Ordinary replacement validates the completed candidate;
#' invalid edits error   without changing the original. Identical intervals
#' overlap, so the   `allow_overlap = FALSE` policy rejects them.
#' Classifications permit identical intervals with distinct category names:
#' each name represents a separate category, and [classify_age_scheme()]
#' returns   every membership with its original label and category index.
#' Duplicate names   are invalid regardless of overlap permission.
#' @section Overlap, completeness and partitions:
#' Non-overlapping intervals share no age values; overlapping intervals share
#' at least one. Complete intervals cover every age in the effective domain;
#' incomplete intervals leave one or more ages in that domain uncovered.
#' Overlap and completeness are independent. All four combinations are valid
#' representations, using `allow_overlap = TRUE` when overlaps are present.
#'
#' A partition is both complete and non-overlapping relative to a defined age
#' domain. This is a derived property, regardless of the scheme's overlap
#' policy. The existing `allow_overlap = FALSE` policy enforces only
#' non-overlap and can accept gaps. Use `summary(x)` to inspect `complete`,
#' `overlaps`, `gaps` and the effective `domain`; `isTRUE(summary(x)$complete)
#' && !summary(x)$overlaps` checks both properties without storing extra
#' metadata.
#'
#' Analytical operations have their own requirements. [categorize_age()] errors
#' by default on multiple matches and offers explicit single-match policies.
#' [classify_age_scheme()] returns every membership. A valid overlapping scheme
#' does not make its categories suitable for additive population totals.
#' @section Editing local copies:
#' You can copy a scheme with `modified <- original` and edit the copy without
#' changing the original. Use `$<-`, `[[<-`, or batch `[<-` replacement.
#' Substantive changes to bounds, units, ordered category labels, category
#' order, overlap permission or domain create a derivative. Completeness is
#' recalculated automatically. Display symbols, title, purpose, and notes
#' describe the scheme or its presentation; valid changes to these preserve its
#' status. Identical definition assignments do not create derivatives or reset
#' verification.
#'
#' New objects have `derived_from = NULL`. The first substantive edit records
#' the parent's `id`, `version`, `source`, `provenance`, `reference` and
#' `publication_date` there, assigns an `_derived` ID, clears the current
#' version and sets `verified = FALSE`. Subsequent edits retain that first
#' ancestry and do not restore verification, even when reverting the
#' definition. Generated IDs are predictable local names, not globally unique.
#' An explicitly supplied distinct ID or version in a batch is retained.
#' Source, provenance, reference, publication date, ID or version changes
#' create ancestry on first change and clear verification. Inherited source and
#' citation fields record attribution; they do not verify the derivative. A
#' later explicit `verified = TRUE` remains a caller's claim requiring source,
#' reference and version; substantive or asserted-source changes always clear
#' it, even in a batch that also assigns TRUE.
#'
#' `derived_from` is protected from ordinary replacement. Use one exact field
#' name or position for `[[<-`; recursive indices are rejected. Use a list of
#' values for atomic batch edits, for example `x[c("intervals", "domain")] <-
#' list(g, c(0, Inf))`. Each completed assignment must be valid. Make related
#' policy and interval changes in one batch so that you avoid invalid
#' intermediate objects. Optional fields can be cleared with NULL without
#' deleting schema fields.
#'
#' Removing the class, using `unclass()`, or reconstructing the object bypasses
#' ancestry tracking. Validation checks structure and cannot establish
#' historical authenticity.
#' @examples
#' g <- age_interval(c(0, 18, 65), c(18, 65, Inf), unit = "year")
#' names(g) <- c("Children", "Adults", "Older adults")
#' g
#' s <- age_scheme(g, "example", "Example bands")
#' s
#' interval_definitions(s)
#' summary(s)[c("n_groups", "complete", "overlaps")]
#'
#' # Overlaps are intentional in these illustrative definitions.
#' g <- age_interval(c(10, 15, 10), c(20, 25, 25), unit = "year")
#' names(g) <- c("Adolescents", "Youth", "Young people")
#' g
#' overlapping <- age_scheme(g, "overlap_example", "Overlapping age definitions",
#'                           allow_overlap = TRUE, domain = c(10, 25),
#'                           warn_overlap = FALSE)
#' overlapping
#' summary(overlapping)[c("complete", "overlaps")] # Both TRUE.
#' # Widening the domain warns because [0, 10) is uncovered.
#' wider <- overlapping
#' wider$domain <- c(0, 25)
#' summary(wider)[c("complete", "overlaps", "gaps")]
#' @section Display and formatting:
#' `print(x)` validates the scheme, displays identity, definition units, overlap
#' permission, verification and intervals, and invisibly returns its input.
#' Derivatives display their recorded ancestor ID and version.
#' `format(x, ...)` returns one character description containing a title limited
#' to 60 characters, ID, interval count, unit and overlap permission. Line breaks
#' and tabs in titles become spaces. Dots must be empty. Formatting validates
#' without changing metadata or certifying external sources; it is not
#' serialization. Overlap permission is a policy, not a completeness claim.
#' @section Summary and inspection:
#' `summary(x)` returns a list with identity, purpose and recorded provenance,
#' `unit`, `n_groups`, effective `domain`, `domain_inferred`, calculated `complete`,
#' `overlaps`, uncovered-domain `gaps`, ordered `group_labels`, and `derived_from`.
#' `overlaps` is TRUE when
#' at least one age belongs to multiple intervals; touching intervals do not
#' overlap. Completeness and overlap are independent: a partition requires
#' `complete` to be TRUE and `overlaps` FALSE, regardless of overlap permission.
#' The printed summary shows the group labels, coverage, purpose, source and
#' recorded verification status. Full metadata remains accessible through list
#' fields, including references, notes and saved mixed-unit conversion rules.
#' Printing the summary invisibly returns it. Dots supplied to scheme printing,
#' summary and summary printing are currently ignored.
#'
#' `as.data.frame(x, row.names = NULL, optional = FALSE, ...)` validates the scheme
#' and returns one row per category, with `scheme_id`, `group_index`, `label`,
#' numeric `start` and exclusive `end`, and character `unit`. `row.names` follows
#' ordinary data-frame conventions. `optional = TRUE` disables column-name checking;
#' the fixed names are already valid. Dots are currently ignored. The
#' `scheme_metadata` attribute holds remaining scheme fields, including ancestry.
#' Use this table for inspection. It does not automatically reconstruct a scheme,
#' and data-frame operations may discard the attribute. Keep the original scheme.
#'
#' Inspection validates stored interval and scheme metadata without repair.
#' Validation cannot independently verify external provenance.
#' `units(x)` returns symbolic definition units, validating the complete scheme;
#' it changes neither coordinates nor provenance and has no Agecraft replacement
#' operation. Symbol conventions follow [age_interval()].
#' @section Recorded attribution:
#' `utils::toBibtex(x, ...)` validates the scheme and returns a character vector
#' of class `Bibtex` containing one `@Misc` entry. Dots are forwarded to
#' [utils::toBibtex()] for the constructed `bibentry`. The key is the scheme ID
#' and the title is its name. Source and provenance appear in `howpublished`;
#' reference, version, verification claim, purpose, notes and ancestry appear in
#' `note`. An HTTP(S) reference also supplies `url`. A known publication date
#' supplies the year and remains in the note. Unknown source, reference and version
#' are explicitly identified. No author or year is inferred from provenance,
#' version, package release or the current date. Derivatives are identified as
#' adaptations of their recorded ancestor. Export records metadata without
#' verifying or fetching external sources; use `summary(x)` to inspect it.
#' @section Replacement syntax:
#' `x$field <- value` uses an exact field name. `x[[index]] <- value` accepts one
#' exact field name or positive field position, not recursive or multidimensional
#' indices. `x[i] <- values` accepts exact names, numeric positions or logical
#' indices and a list with one replacement per selected field; extra dimensions
#' are rejected. Optional fields can be set to NULL. All forms return a validated
#' updated scheme; invalid assignments leave the original unchanged. The editing
#' and ancestry rules above apply to these operations.
#' @examples
#' s <- get_age_scheme("cdc_ilinet_2025")
#' s
#' format(s)
#' summary(s)
#' as.data.frame(s)
#' utils::toBibtex(s)
#' @seealso [age_scheme()] for construction, validation, and definition access;
#'   [agecraft_interval] for interval behavior; [agecraft_mixed_scheme] for
#'   mixed-unit duration definitions; [get_age_scheme()] for bundled schemes.
NULL

#' Create and validate reusable age schemes
#'
#' Use `age_scheme()` to keep named interval definitions with their purpose,
#' source, and provenance. The constructor checks the definitions and metadata;
#' it does not assign observations to age groups. Use [categorize_age()] or
#' [classify_age_scheme()] to apply the scheme.
#'
#' See [agecraft_scheme] for coverage, inspection, editing, citation export,
#' and the meaning of the class and its metadata.
#' @param intervals A nonempty `agecraft_interval` vector with an explicit time unit and
#'   unique, nonblank names for every category. Missing intervals are not allowed.
#' @param id Stable machine identifier, using letters, digits, underscores or
#'   hyphens and starting with a letter.
#' @param name Nonblank human-readable title. Changing the title is descriptive,
#'   not substantive.
#' @param allow_overlap Logical scalar. FALSE (the default) rejects overlapping
#'   intervals; TRUE permits them. This controls validation, independently of
#'   coverage completeness and the `warn_overlap` warning preference.
#' @param domain NULL (the default) to infer the right-open domain from the
#'   smallest interval start and largest interval end, or two numeric bounds
#'   declaring an intended domain in the intervals' unit. All intervals must lie
#'   within an explicit domain. NULL retains automatic inference after edits.
#' @param purpose Optional nonblank character scalar describing the intended use.
#' @param provenance Optional nonblank character scalar identifying the issuer
#'   and geographic context, such as "Tarrant County Public Health, Texas, USA".
#'   Use NULL when unknown.
#' @param source Optional nonblank character scalar giving the bibliographic
#'   citation, including a table, figure or page locator when useful.
#' @param reference Optional nonblank character scalar giving the source URL
#'   or DOI.
#' @param version Optional nonblank character scalar identifying the source
#'   edition or version, not a claim of current authority.
#' @param publication_date Optional publication date as a character scalar in
#'   YYYY, YYYY-MM or YYYY-MM-DD form. Preserve the precision established by
#'   the source; use NULL when unknown.
#' @param notes Optional nonblank character scalar with additional context.
#' @param warn_overlap,warn_incomplete Logical scalars, both TRUE by default.
#'   Warn about overlapping classification intervals, or gaps within an explicit
#'   domain, respectively. Use FALSE to acknowledge an intentional condition.
#'   These preferences are retained on the object for subsequent edits and are
#'   not part of its definition or provenance.
#' @param verified Logical scalar; TRUE requires source, reference and version.
#'   This records the caller's verification claim; the constructor cannot verify
#'   an external source. See [list_age_schemes()] for built-in source verification details.
#' @return `age_scheme()` returns a validated `agecraft_scheme` object containing
#'   the intervals and metadata. It also inherits from `agecraft_interval_scheme`.
#'   `is_age_scheme()` returns a logical scalar checking class membership.
#'   [interval_definitions()] returns its validated `agecraft_interval` definitions.
#' @details
#' Scheme units must be second, minute, hour, day, week, month, or year.
#' `allow_overlap = FALSE` rejects overlaps but permits gaps. Completeness is
#' calculated against the effective domain and is not a construction requirement.
#' With `domain = NULL`, the domain is the smallest enclosing span; omitted ages
#' outside that span cannot be detected. Supply an explicit domain when you need
#' to check coverage of a particular range.
#'
#' Permitted overlaps warn unless `warn_overlap = FALSE`. Gaps warn only when
#' the domain is explicit and `warn_incomplete = TRUE`. These flags control
#' warnings, not validation: intervals outside an explicit domain still fail.
#' Validation checks stored structure and metadata without repair. Setting
#' `verified = TRUE` records your claim and requires source, reference, and
#' version; it does not independently verify an external source.
#' @seealso [agecraft_scheme] for the class and supported operations;
#'   [age_interval()] for definitions; [get_age_scheme()] for bundled schemes;
#'   [mixed_age_scheme()] for mixed-unit duration definitions.
#' @examples
#' intervals <- age_interval(by = c(0, 18, 65, Inf), unit = "year")
#' names(intervals) <- c("Children", "Adults", "Older adults")
#' intervals
#' scheme <- age_scheme(intervals, "example", "Example age groups",
#'                      domain = c(0, Inf), purpose = "Illustrative reporting")
#' scheme
#' is_age_scheme(scheme)
#' interval_definitions(scheme)
#' @export
age_scheme <- function(
  intervals,
  id,
  name,
  allow_overlap = FALSE,
  domain = NULL,
  purpose = NULL,
  provenance = NULL,
  source = NULL,
  reference = NULL,
  version = NULL,
  publication_date = NULL,
  verified = FALSE,
  notes = NULL,
  warn_overlap = TRUE,
  warn_incomplete = TRUE
) {
  age_scheme_check_warning_flag(warn_overlap, "warn_overlap")
  age_scheme_check_warning_flag(warn_incomplete, "warn_incomplete")
  x <- structure(
    list(
      intervals = intervals,
      id = id,
      name = name,
      allow_overlap = allow_overlap,
      domain = domain,
      complete = NA,
      purpose = purpose,
      provenance = provenance,
      source = source,
      reference = reference,
      version = version,
      publication_date = publication_date,
      verified = verified,
      notes = notes,
      derived_from = NULL
    ),
    class = c("agecraft_scheme", "agecraft_interval_scheme")
  )
  coverage <- age_scheme_assess(x)
  x <- unclass(x)
  x$complete <- coverage$covered
  class(x) <- c("agecraft_scheme", "agecraft_interval_scheme")
  if (!warn_overlap) {
    attr(x, "warn_overlap") <- FALSE
  }
  if (!warn_incomplete) {
    attr(x, "warn_incomplete") <- FALSE
  }
  age_scheme_warn(x, coverage)
  x
}

#' @rdname age_scheme
#' @param x An object to identify.
#' @export
is_age_scheme <- function(x) inherits(x, "agecraft_scheme")

# Validate an existing scheme without repairing or changing it.
validate_age_scheme <- function(x) {
  age_scheme_assess(x)
  invisible(x)
}

# Validate before returning the coverage assessment for internal consumers.
age_scheme_assess <- function(x) {
  if (is_mixed_age_scheme(x)) {
    return(mixed_scheme_assess(x))
  }
  x <- interval_scheme_current(x)
  interval_scheme_assess_impl(
    x,
    is_age_scheme,
    age_scheme_validate_intervals,
    age_scheme_validate_domain,
    age_interval_has_overlaps,
    function(g) attr(g, "group_names", exact = TRUE)
  )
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
  if (
    !is.character(unit) ||
      length(unit) != 1L ||
      is.na(unit) ||
      !unit %in% c("second", "minute", "hour", "day", "week", "month", "year")
  ) {
    age_abort("intervals require an explicit supported time unit")
  }
  if (anyNA(ivs::iv_start(g)) || anyNA(ivs::iv_end(g))) {
    age_abort("intervals cannot contain missing intervals")
  }
  invisible(g)
}

age_scheme_validate_domain <- function(g, d) {
  if (
    !is.numeric(d) ||
      is.object(d) ||
      length(d) != 2L ||
      anyNA(d) ||
      !is.finite(d[1]) ||
      d[1] < 0 ||
      d[2] <= d[1]
  ) {
    age_abort("domain must be two numeric bounds with 0 <= start < end")
  }
  if (any(ivs::iv_start(g) < d[1] | ivs::iv_end(g) > d[2])) {
    age_abort("intervals must lie within domain")
  }
  invisible(d)
}
