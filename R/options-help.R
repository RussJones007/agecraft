#' Package options for Agecraft
#'
#' @description
#' Set session defaults for displaying ages, reporting data problems, and choosing
#' a scheme registry. Use [base::options()] to change settings and
#' [base::getOption()] to inspect them. Open this reference with
#' `?agecraft_options`.
#'
#' @section Scope and defaults:
#' Options apply to the current R session and are read when the relevant
#' operation runs. The defaults below apply when an option is unset or NULL;
#' the package does not need to add these defaults to `options()`.
#' Invalid settings error when consulted. Removing a setting with
#' `options(agecraft.display.fractional = NULL)`, for example, restores its
#' package default.
#'
#' Display settings do not change stored age values or interval membership.
#' Diagnostic settings control whether a workflow continues or stops; they do
#' not select a different age-calculation formula. The scheme-registry option
#' can change classification results because it selects the definitions used.
#' Units, leap-day rules, approximation consent, and multiple-match resolution
#' remain explicit function arguments.
#'
#' @section Display:
#' **`agecraft.display.fractional`** defaults to `FALSE` and accepts `TRUE` or
#' `FALSE`. FALSE displays completed whole units; TRUE displays stored fractional
#' values. It supplies the default for `fractional` in `format()` and
#' `as.character()` on age vectors, and affects printing through formatting.
#' An explicit `fractional` argument overrides the option, including when the
#' option is invalid. Formatting may round displayed fractions; it does not
#' change the stored numbers. Use `as.numeric()` to extract those numbers.
#'
#' @section Validation and diagnostics:
#' **`agecraft.end_before_start`** defaults to `"warn"` and accepts `"warn"` or
#' `"error"`. It controls date pairs whose end precedes their start. With
#' `"warn"`, affected ages become `NA` and one warning reports their count;
#' `"error"` stops. It applies to date-based [age()] construction,
#' [age_group()] date classification, [calculate_age()], the legacy `calc_age()`
#' wrapper, [age_auto_unit()], and
#' [categorize_age_from_dates()]. Automatic-unit results use blank unit names
#' for missing ages.
#'
#' **`agecraft.missing_dates`** defaults to `"warn"` and accepts `"warn"` or
#' `"error"`. It controls pairs with either or both dates missing in the same
#' date workflows. With `"warn"`, affected results are missing and a warning
#' reports their count; `"error"` stops before returning a result. Each missing
#' pair counts once after scalar recycling, even when both dates are missing.
#' When missing and reversed pairs occur together, one warning reports the two
#' counts on separate lines. The policies are independent; a configured error
#' takes precedence over warnings. Empty date inputs remain quiet. This option
#' does not apply to missing numeric age observations.
#'
#' **`agecraft.classify.unmatched`** defaults to `"warn"` and accepts `"allow"`,
#' `"warn"`, or `"error"`. It controls nonmissing observations with no matching
#' category in [categorize_age()], [age_group()] classification,
#' [categorize_age_from_dates()], and [classify_age_scheme()]. For ordinary
#' classification, `"allow"` returns missing assignments silently; `"warn"`
#' also warns; `"error"` stops. The all-membership interface instead retains
#' rows with status `"unmatched"` under `"allow"` and `"warn"`.
#' Counts are per observation, not per membership row, and distinguish
#' outside-domain observations, unmatched observations within the domain, and
#' definitions without an effective domain. Explicit scheme domains take
#' precedence; otherwise the domain is the enclosing span of present intervals.
#' Within-domain numeric failures are gaps; interval observations can span
#' categories without fitting entirely within one category. Missing input ages are excluded from these
#' counts; missing input dates still follow `agecraft.missing_dates`.
#' Multiple-match handling remains a separate policy.
#'
#' **`agecraft.compare.ambiguous`** defaults to `"allow"` and accepts `"allow"`,
#' `"warn"`, or `"error"`. It supplies the default `ambiguous` argument in
#' [compare_age_intervals()]. It concerns multiple memberships and unresolved
#' ordering: `"allow"` returns the comparison silently, `"warn"` also warns,
#' and `"error"` stops. It does not control crosswalk overlaps or unmatched age
#' classification. An explicit `ambiguous` argument overrides the option,
#' including when the option is invalid.
#'
#' @section Scheme registry selection:
#' **`agecraft.schemes_file`** defaults to `NULL`, selecting the bundled RDS
#' registry, located with
#' `system.file("extdata", "age-schemes.rds", package = "agecraft")`.
#' Alternatively, supply one nonblank path to a readable RDS file
#' containing a named list of valid scheme objects, with each key equal to the
#' corresponding scheme ID. [list_age_schemes()] and [get_age_scheme()] read
#' and validate the selected file on every call. It supplies the entire
#' registry, rather than additions to the bundled definitions. Missing,
#' unreadable, or invalid files error without falling back to the bundle;
#' an empty registry is permitted. Local lists already read from a registry
#' remain snapshots when the option or file changes. See [age_scheme_registry]
#' for sharing registry files. Selecting different definitions can change
#' analytical results, so record the schemes used with an analysis.
#'
#' @section Changing and restoring settings:
#' `options()` returns the previous settings invisibly. Within a function,
#' save that value and restore it with `on.exit(options(previous), add = TRUE)`
#' so changes do not leak into later work, including when an error occurs.
#' Setting several options at once does not connect their policies.
#' For reproducible workflows, set relevant policies explicitly and retain the
#' classification definitions. Prefer explicit `fractional` and `ambiguous`
#' arguments when a choice belongs to one call.
#' @seealso [calculate_age()], [categorize_age()], [age_auto_unit()],
#'   [categorize_age_from_dates()], [classify_age_scheme()], [agecraft_age],
#'   [compare_age_intervals()], [age_scheme_registry]
#' @examples
#' show_fractions <- function(x) {
#'   previous <- options(agecraft.display.fractional = TRUE)
#'   on.exit(options(previous), add = TRUE)
#'   format(x)
#' }
#' x <- age(c(0.5, 2.75), unit = "year")
#' x
#' as.numeric(x) # Stored values before changing display settings.
#' show_fractions(x)
#' getOption("agecraft.display.fractional", FALSE) # The previous setting is restored.
#' format(x, fractional = TRUE) # A choice for this call only
#'
#' # Inspect a setting while supplying its package default if unset.
#' getOption("agecraft.missing_dates", "warn")
#' @name agecraft_options
NULL
