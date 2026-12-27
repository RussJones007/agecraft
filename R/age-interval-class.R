# age-interval-class.R
#
# Class definition and infrastructure for age_interval vectors.
# This file contains constructors, validators, and vctrs/ivs class restoration methods.

# age_interval utility functions -------------------------------------------------------------------------------
# convenience functions used internally to get attributes under the symbol attribute from age_interval objects.
# Used internally, not exported to the package namespace

get_symbols_attr <- attr_getter(attr = "symbols")

get_below <- compose(
  ~pluck(., "below"),
  get_symbols_attr
)

get_separator <- compose(
  ~pluck(., "sep"),
  get_symbols_attr
)

get_above <- compose(
  ~pluck(., "above"),
  get_symbols_attr
)

get_all <- compose(
  ~pluck(., "all"),
  get_symbols_attr
)

# internal convenience function to get the attribute 'symbols' list from an age_interval object
get_symbols <- purrr::attr_getter("symbols")
get_unit <- purrr::attr_getter("unit")

#' Create an age interval vector
#'
#' Creates validated, right-open age intervals. Finite endpoints must be
#' nonnegative numbers; endpoints are stored as doubles so that Inf can
#' represent an open-ended upper age group, such as [85, Inf).
#'
#' @param start,end Nonnegative numeric endpoints, stored as doubles.
#'   `start` determines the interval count; a scalar `end` is recycled.
#'   Only `end` may be Inf. Missing intervals have both endpoints missing.
#' @param unit Optional age unit, such as year or day.
#' @param symbols is a list of three with symbols for: separator, below, and above
#'
#' @return an age_interval object represented as intervals. The attribute "symbols" is set and is used to format the
#' age_interval when printed.
#' @noRd
new_age_interval <- function(start = double(),
                          end = double(),
                          symbols = list(below = "0-", sep = "-", above = "+"),
                          unit = NULL){
  start <- vctrs::vec_cast(start, double())
  end <- vctrs::vec_cast(end, double())
  end <- vctrs::vec_recycle(end, length(start))
  if (!is.list(symbols) || length(symbols) != 3L ||
      !setequal(names(symbols), c("below", "sep", "above")) ||
      !all(vapply(symbols, function(x) is.character(x) && length(x) == 1L && !is.na(x), logical(1)))) {
    age_abort("`symbols` must contain scalar strings named below, sep, and above")
  }
  if (!is.null(unit) && (!is.character(unit) || length(unit) != 1L || is.na(unit) || !nzchar(trimws(unit)))) {
    age_abort("`unit` must be NULL or a nonempty scalar string")
  }
  if (any(xor(is.na(start), is.na(end)))) {
    age_abort("Missing intervals must have both endpoints missing",
              class = "agecraft_error_invalid_interval",
              problem = age_problem_values(which(xor(is.na(start), is.na(end)))),
              remedy = "Supply both bounds, or set both bounds to NA.")
  }
  present <- !is.na(start)
  if (any(!is.finite(start[present]) | start[present] < 0) ||
      any(end[present] == -Inf | end[present] < 0)) {
    age_abort("Age endpoints must be nonnegative; only `end` may be Inf",
              class = "agecraft_error_invalid_interval",
              problem = age_problem_values(which(present &
                (!is.finite(start) | start < 0 | end < 0))),
              remedy = "Use finite nonnegative starts and nonnegative ends; Inf is allowed only for end.")
  }
  if (any(start[present] >= end[present])) {
    age_abort("Each interval must have start < end",
              class = "agecraft_error_invalid_interval",
              problem = age_problem_values(which(present & start >= end),
                paste0("[", start, ", ", end, ")")),
              remedy = "Use a lower start and a strictly greater end; the end is excluded.")
  }
  ivs::new_iv(start, end, class = "agecraft_interval", symbols = symbols,
              unit = normalize_age_unit(unit))
}

# Validate stored objects without coercing fields, recycling endpoints, repairing
# attributes, or substituting constructor defaults. Construction/restoration own
# the value checks; this wrapper first checks the record representation they need.
validate_age_interval <- function(x) {
  required_classes <- c("agecraft_interval", "ivs_iv", "vctrs_rcrd", "vctrs_vctr")
  if (!identical(class(x)[class(x) %in% required_classes], required_classes) ||
      !is.list(x) || !is.null(dim(x))) {
    age_abort("Invalid age_interval structure: expected an ivs/vctrs interval record")
  }
  fields <- unclass(x)
  if (!identical(names(fields), c("start", "end"))) {
    age_abort("Invalid age_interval fields: expected start and end")
  }
  plain_double <- function(value) {
    is.double(value) && !is.object(value) && is.null(dim(value))
  }
  if (!plain_double(fields$start) || !plain_double(fields$end) ||
      length(fields$start) != length(fields$end)) {
    age_abort("Invalid age_interval endpoints: start and end must be equal-length double vectors")
  }
  new_age_interval(fields$start, fields$end,
                symbols = attr(x, "symbols", exact = TRUE),
                unit = attr(x, "unit", exact = TRUE))
  labels <- attr(x, "group_names", exact = TRUE)
  if (!is.null(labels) && (!is.character(labels) || !is.null(dim(labels)) ||
                           length(labels) != length(fields$start))) {
    age_abort("Invalid age_interval group_names: expected one character name per interval")
  }
  invisible(x)
}

#' @returns is_age_interval returns either TRUE or FALSE
#' @rdname as_age_interval
#'
#' @export
is_age_interval <- function(x){ inherits(x, "agecraft_interval")}

#' @noRd
#' @exportS3Method vctrs::vec_ptype_abbr
vec_ptype_abbr.agecraft_interval <- function(x, ...){"aInt"}

#' @noRd
#' @exportS3Method vctrs::vec_ptype_full
vec_ptype_full.agecraft_interval <- function(x, ...) {
  unit <- get_unit(x)
  if (is.null(unit)) "age_interval" else paste0("age_interval [", unit, "]")
}

# functions for restoring attributes -------------------------------------------------------------------------------

#' @noRd
#' @exportS3Method vctrs::vec_restore
vec_restore.agecraft_interval <- function(x, to, ...){
  # restore the age_interval object
  ret <- new_age_interval(start = field(x, "start"), end = field(x, "end"), symbols = get_symbols(to), unit = get_unit(to))
  labels <- x[[".group_names"]]
  if (!is.null(labels) && any(x[[".group_named"]], na.rm = TRUE)) attr(ret, "group_names") <- labels
  return(ret)
}

#' @noRd
#' @exportS3Method ivs::iv_restore
iv_restore.agecraft_interval <- function(x, to, ...){
  ret <- new_age_interval(start = field(x, "start"), end = field(x, "end"), symbols = get_symbols(to), unit = get_unit(to))
  return(ret)
}

# internal convenience function to get the "problems" attribute character when checking for valid symbols
get_problems <- purrr::attr_getter("problems")
# internal function to get the locations of invalid entries in character string of age groups.
get_locations <- purrr::attr_getter(("locations"))

#' Check symbols in completed-age labels
#'
#' Check whether character labels contain recognized age-range symbols.
#' This compatibility helper checks symbols, not full interval validity.
#'
#' @param labels A character vector of completed-age labels, such as `"< 5"`,
#'   `"5-9"`, or `"85+"`. Missing labels are reported as problems.
#' @return One logical value. `FALSE` carries `problems` and `locations`
#'   attributes containing the offending labels and their indices. Empty input
#'   returns `TRUE`.
#' @details Recognized symbols include `-`, `<`, `>`, `+`, `to`, `thru`,
#'   `through`, `plus`, `above`, `all`, and `total`, ignoring case. A successful
#'   symbol check does not establish numeric ordering, nonnegative bounds, or
#'   valid syntax. Use [as_age_interval()] for validated conversion.
#' @seealso [as_age_interval()] to parse complete labels; [age_interval()]
#'   to construct intervals directly from numeric bounds.
#' @examples
#' labels <- c("< 5", "5-9", "10+")
#' labels
#' valid_age_interval_symbol(labels)
#'
#' # Inspect both the failed check and the labels it identifies.
#' result <- valid_age_interval_symbol(c("5-9", "unknown", NA_character_))
#' result
#' attr(result, "problems")
#' attr(result, "locations")
#' @export
valid_age_interval_symbol <- function(labels){
  symbol_regex <- regex("(through|thru|total|to|-|<|>|\\+|all|plus|above|,)", ignore_case = TRUE)
  invalid <- stringr::str_remove_all(labels, symbol_regex) |> stringr::str_trim()
  malformed <- !(str_detect(labels, symbol_regex) | str_detect(labels, "^[0-9]+$")) | str_detect(invalid, "[:alpha:]")

  malformed <- is.na(labels) | malformed
  if(any(malformed)){
    prob_ndx <- which(malformed)

    ret <- FALSE
    attr(ret, "problems") <- labels[prob_ndx]
    attr(ret, "locations") <- prob_ndx
  } else {
    ret <- TRUE
    attr(ret, "problems") <- NULL
    attr(ret, "locations") <- NULL
  }
  return(ret)
}

#' Age intervals: boundaries, labels, and supported operations
#'
#' @name agecraft_interval
#' @description
#' An `agecraft_interval` vector stores age ranges with lower and upper bounds,
#' an optional shared unit, and optional names. Each interval includes its
#' lower bound and excludes its upper bound: `[1, 5)` includes ages from 1 up
#' to 5, including fractional ages such as 4.9. Missing intervals have two
#' missing endpoints. Empty vectors are supported.
#'
#' The class inherits from `ivs_iv` and uses the ivs interval representation.
#' Use [age_interval()] to create intervals from cut points or paired bounds,
#' and [as_age_interval()] to convert supported inputs. [is_age_interval()]
#' checks the class; it does not fully validate stored values or metadata.
#' @section Interval relationships:
#' Each element represents one age range with a lower and upper bound. A vector
#' may contain overlapping intervals: some ages can belong to more than one
#' range. Overlap is valid interval data; the vector does not necessarily
#' define a mutually exclusive classification. Adjacent intervals `[0, 5)` and
#' `[5, 10)` do not overlap because their upper bounds are excluded.
#'
#' When you classify ages, choose how to handle multiple matches. By default,
#' [categorize_age()] stops with an error if an age matches several intervals;
#' [age_group()] accepts an explicit `multiple` policy to select one match. [classify_age_scheme()]
#' returns all memberships in a scheme. See [age_scheme()] for completeness and
#' partitions relative to an age domain.
#' @section Names and metadata:
#' Fractional bounds are preserved. Intervals with fractional endpoints display
#' as `[start, end)`; whole-number bounds retain completed-age labels such as
#' 1-4. Use `names(x) <- labels` to name the age groups. Classification and
#' factor conversion use those names when they are nonblank; otherwise they use
#' the formatted interval bounds. Distinct intervals must have unique resulting
#' factor labels. Names follow observations through slicing, sorting,
#' concatenation and casts; interval set operations discard names because they
#' can create new intervals. Names do not change interval equality or ordering.
#' Concatenation normalizes NA names to blank names; both use formatted-label
#' fallback during classification. Raw interval record vectors are not
#' supported as native data.table columns. In those workflows, keep the starts,
#' ends, and units in ordinary columns and retain the original definitions
#' separately. Use vctrs/dplyr to bind tables that contain interval vector
#' columns.
#' @section Display and coercion:
#' `format(x)` and `as.character(x)` return one boundary label per interval,
#' using completed-age labels for whole-number bounds and explicit right-open
#' notation for fractional bounds. Assigned category names and units are
#' omitted. Missing intervals become `NA_character_`; empty input returns
#' `character()`. `print(x)` shows the unit and interval count and invisibly
#' returns `x`. Dots supplied to interval display are currently ignored.
#'
#' `as.integer(x)` extracts truncated lower bounds as ordinary integers,
#' dropping upper bounds, labels and units. Missing lower bounds remain
#' missing. These values are neither category codes nor representative ages for
#' whole intervals.
#'
#' `generics::as.factor(x)` returns a nominal factor and
#' `generics::as.ordered(x)` an ordered factor. Nonblank category names supply
#' labels; otherwise boundary labels are used. Levels follow sorted interval
#' order, and distinct intervals require unique labels. Dots are ignored. These
#' ordinary factors discard interval definitions, units and display symbols;
#' they are not `agecraft_group` assignments. Base factor coercers do not
#' dispatch to these generics-package methods. Use [age_group()] for
#' assignments with associated definitions.
#' @section Endpoint tables:
#' `as.data.frame(x, row.names = NULL, optional = FALSE, ..., stringsAsFactors
#' = FALSE, validRN = TRUE)` validates the stored vector and returns one row
#' per interval in original order. Dots must be empty. `row.names` follows
#' ordinary data-frame conventions; `optional = TRUE` disables column-name
#' checking, though the four fixed names are already valid. `stringsAsFactors`
#' and `validRN` are accepted for calls from `data.frame()`; character columns
#' remain character and row names are always validated by the constructor.
#'
#' The columns are double `start`, double exclusive `end`, character `unit` and
#' character `label`. Bounds retain fractional precision and Inf. Missing
#' intervals have two missing endpoints. Units repeat on every row, or use
#' `NA_character_` when unspecified. Assigned names are copied exactly,
#' including blank or missing names; unnamed intervals receive `NA_character_`.
#' Empty input has zero rows with the same four column types. Gaps, overlaps,
#' duplicates and ordering are preserved without sorting, merging, conversion
#' or completed-age formatting. Display symbols and arbitrary attributes are
#' not included. The table does not retain the interval class. To reconstruct
#' intervals, use paired bounds and restore any names you need.
#'
#' `data.frame()` expands interval arguments through this operation. To retain
#' a native interval vector column, create the table first and assign the
#' vector with `$<-` or `[[<-` afterward.
#' @section Summary and inspection:
#' `summary(x, ..., digits = NULL, maxsum = 7L)` validates the intervals and
#' returns a list describing their coverage in the enclosing span. Dots must be
#' empty; `digits` is NULL or an integer from 1 to 22 controlling summary
#' formatting only. `maxsum` is accepted for data-frame compatibility without
#' limiting the result.
#'
#' Fields are `n_intervals`, `n_nonmissing`, `n_missing`, `Min` (minimum
#' present start), `Max` (maximum present end), `Unique_n` (distinct records,
#' including a missing record if present), `unit` (character or NULL),
#' `overlaps`, `has_gaps`, `open_ended`, and `gaps` (bare ivs intervals in the
#' same coordinates). Missing records do not affect the enclosing span or
#' coverage flags. Empty or all-missing input gives NA extrema, empty gaps and
#' FALSE flags. This is not a distribution of measured ages or a completeness
#' assessment against an external domain; use `summary(scheme)` for a scheme's
#' declared domain.
#'
#' For a summary `s`, `format(s, ..., digits = ...)` returns one named
#' character entry per list field, reporting the number of gap intervals rather
#' than every boundary. Digits default to the saved setting or 3. `print(s)`
#' invisibly returns `s`. Both summary display operations require empty dots.
#' Bare `ivs_iv` vectors retain their dependency/base summary behavior.
#' @section Units and interoperability:
#' `units(x)` validates the definitions without repair and returns a
#' `symbolic_units` object, or NULL for unspecified units. Nonstandard interval
#' unit strings remain single unvalidated symbols; compound-looking strings are
#' not parsed or registered with udunits. The units-package string `"1"`
#' denotes specified dimensionless units, distinct from NULL. A symbol does not
#' certify that a unit is suitable for age calculations or convertible. No
#' values or metadata change, and there is no Agecraft unit-replacement method.
#'
#' Combining or casting interval vectors requires matching units, including
#' whether units are specified. Combining inputs with conflicting display
#' symbols uses canonical 0-, - and + symbols. A class-aware cast adopts the
#' target prototype's display symbols and retains source interval names. Bare
#' ivs vectors must first be converted with [as_age_interval()] before
#' combining or intersecting with Agecraft intervals. An explicit cast to bare
#' ivs intervals discards Agecraft metadata. Class-aware slicing and
#' restoration preserve interval names, units and display metadata; coverage
#' set operations discard names when creating new intervals.
#' @seealso [age_interval()] for construction; [as_age_interval()] for conversion;
#'   [agecraft_group] for assignments; [agecraft_scheme] for reusable
#' definitions;   [compare_age_intervals()] for interval comparisons.
#' @examples
#' bands <- age_interval(c(0, 5, NA_real_), c(5, Inf, NA_real_), unit = "year")
#' names(bands) <- c("Young", "Older", NA_character_)
#' bands
#' as.data.frame(bands) # Numeric bounds alongside the assigned labels.
#' summary(bands)
#' generics::as.ordered(bands)
NULL

#' Define age intervals from cut points or paired bounds
#'
#' Use `by` to create adjacent intervals from a width or cut points. Supply
#' paired `start` and `end` bounds when you need gaps or overlaps. Each interval
#' includes its lower bound and excludes its upper bound: bounds 1 and 5
#' include completed ages 1 through 4.
#'
#' See [agecraft_interval] for naming, display, summaries, tables, and other
#' operations on interval vectors.
#' @param by An unclassed numeric vector. A single positive finite number
#'   specifies the width of regular intervals; two or more strictly increasing,
#'   nonnegative cut points specify exact boundaries. Missing values are not
#'   allowed; only the final explicit cut point may be Inf. Use NULL (the
#'   default) for paired bounds. Non-NULL `by` cannot be combined with
#'   `start` or `end`. Names on cut points are ignored.
#' @param lower,upper Finite nonnegative limits for generating regular intervals,
#'   with `lower <= upper` (defaults 0 and 80). Used only with scalar `by`.
#'   The last generated cut point at or below `upper` starts an open-ended band.
#' @param start,end Nonnegative numeric endpoints. A scalar end is recycled
#'   to the length of start. Only end may be Inf. Missing pairs require two NAs.
#' @param unit Optional time unit, such as "year" or "day".
#' @param below,sep,above Display symbols, as in [as_age_interval()].
#' @details
#' With a vector of `n` cut points in `by`, the result contains `n - 1`
#' adjacent intervals. A finite final cut is the exclusive upper boundary of the final interval; append Inf
#' for an open-ended group. These rules agree with numeric cut points in
#' [categorize_age()] and [as_age_interval()]; no final interval is inferred.
#' With scalar `by`, cut points follow `seq(lower, upper, by = by)` and
#' Inf is appended. For example, `by = 5, upper = 72` ends with 70+,
#' not 72+. Use explicit cut points for a different terminal boundary.
#'
#' @return An `agecraft_interval` vector with one interval per consecutive
#'   pair of explicit or generated cut points, or one per element of `start`
#'   with paired bounds.
#'   It retains the supplied bounds and one common unit. Use `names()` to
#'   assign optional labels and [categorize_age()] to classify observations.
#' @seealso [agecraft_interval] for the class and supported operations;
#'   [as_age_interval()] for conversion; [categorize_age()] for classification;
#'   [age_scheme()] for reusable definitions.
#' @examples
#' # A regular width includes an open-ended final band.
#' age_interval(by = 5, upper = 20, unit = "year")
#' # Explicit cuts use consecutive pairs; Inf must be supplied explicitly.
#' age_interval(by = c(0, 5, 18, Inf), unit = "year")
#' age_interval(by = c(0, 5, 18), unit = "year")
#' # Adjacent intervals: age 5 belongs only to the second interval.
#' age_interval(start = c(0, 5), end = c(5, 10), unit = "year")
#' # Overlapping intervals share ages from 5 up to, but excluding, 10.
#' age_interval(start = c(0, 5), end = c(10, 15), unit = "year")
#' # Gapped intervals leave ages from 5 up to 10 uncovered.
#' age_interval(start = c(0, 10), end = c(5, 15), unit = "year")
#'
#' bands <- age_interval(by = c(0, 0.077, 1, 3), unit = "year")
#' names(bands) <- c("Neonate", "Infant", "Toddler")
#' bands
#' as.data.frame(bands) # Names do not replace the stored boundaries.
#' ages <- age(c(0.02, 0.5, 2), unit = "year")
#' as.numeric(ages)
#' age_group(ages, by = bands)
#' @export
age_interval <- function(start = double(), end = double(), unit = NULL,
                      below = "0-", sep = "-", above = "+", by = NULL,
                      lower = 0, upper = 80) {
  if (!is.null(by)) {
    if (!missing(start) || !missing(end)) {
      age_abort("Supply `by` without `start` or `end`")
    }
    if (is.numeric(by) && !is.object(by) && is.null(dim(by)) &&
        length(by) == 1L) {
      if (!is.finite(by) || by <= 0 ||
          !checkmate::test_number(lower, lower = 0, finite = TRUE) ||
          !checkmate::test_number(upper, lower = lower, finite = TRUE) ||
          is.object(lower) || is.object(upper) ||
          !is.null(dim(lower)) || !is.null(dim(upper))) {
        age_abort("Use a positive finite width and finite bounds with 0 <= lower <= upper")
      }
      by <- c(seq(lower, upper, by = by), Inf)
    }
    if (!is.numeric(by) || is.object(by) || !is.null(dim(by)) ||
        length(by) < 2L || anyNA(by) || any(by < 0) ||
        is.unsorted(by, strictly = TRUE) ||
        any(!is.finite(utils::head(by, -1L)))) {
      age_abort(paste("`by` must be a positive finite width or contain at least two strictly increasing,",
                 "nonmissing, nonnegative numeric cut points; only the final cut may be Inf"))
    }
    start <- utils::head(by, -1L)
    end <- utils::tail(by, -1L)
  }
  new_age_interval(start, end, symbols = list(below = below, sep = sep, above = above),
                unit = unit)
}

# Record vectors cannot use the physical names attribute: it identifies fields.
# Expose observation names through names(), and carry them in the slicing proxy.
#' @noRd
#' @exportS3Method base::names agecraft_interval
names.agecraft_interval <- function(x) attr(x, "group_names")

#' @noRd
#' @exportS3Method base::`names<-` agecraft_interval
`names<-.agecraft_interval` <- function(x, value) {
  if (!is.null(value)) {
    value <- as.character(value)
    if (length(value) > length(x)) age_abort("Too many group names")
    length(value) <- length(x)
  }
  attr(x, "group_names") <- value
  x
}

#' @noRd
#' @exportS3Method vctrs::vec_proxy
vec_proxy.agecraft_interval <- function(x, ...) {
  fields <- unclass(x)
  vctrs::new_data_frame(list(start = fields[["start"]], end = fields[["end"]],
                            .group_names = names(x) %||% rep(NA_character_, length(fields[["start"]])),
                            .group_named = rep(!is.null(names(x)), length(fields[["start"]]))))
}

# Names describe observations, not interval identity or chronological order.
#' @noRd
#' @exportS3Method vctrs::vec_proxy_equal
vec_proxy_equal.agecraft_interval <- function(x, ...) {
  fields <- unclass(x)
  vctrs::new_data_frame(list(start = fields[["start"]], end = fields[["end"]]))
}

#' @noRd
#' @exportS3Method vctrs::vec_proxy_compare
vec_proxy_compare.agecraft_interval <- function(x, ...) vec_proxy_equal.agecraft_interval(x)
