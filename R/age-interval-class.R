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
#' @keywords internal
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
  ivs::new_iv(start, end, class = "age_interval", symbols = symbols,
              unit = normalize_age_unit(unit))
}

# Validate stored objects without coercing fields, recycling endpoints, repairing
# attributes, or substituting constructor defaults. Construction/restoration own
# the value checks; this wrapper first checks the record representation they need.
validate_age_interval <- function(x) {
  required_classes <- c("age_interval", "ivs_iv", "vctrs_rcrd", "vctrs_vctr")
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
is_age_interval <- function(x){ inherits(x, "age_interval")}

#' @keywords internal
#' @exportS3Method vctrs::vec_ptype_abbr
vec_ptype_abbr.age_interval <- function(x, ...){"aInt"}

#' @keywords internal
#' @exportS3Method vctrs::vec_ptype_full
vec_ptype_full.age_interval <- function(x, ...) {
  unit <- get_unit(x)
  if (is.null(unit)) "age_interval" else paste0("age_interval [", unit, "]")
}

# functions for restoring attributes -------------------------------------------------------------------------------

#' @keywords internal
#' @exportS3Method vctrs::vec_restore
vec_restore.age_interval <- function(x, to, ...){
  # restore the age_interval object
  ret <- new_age_interval(start = field(x, "start"), end = field(x, "end"), symbols = get_symbols(to), unit = get_unit(to))
  labels <- x[[".group_names"]]
  if (!is.null(labels) && any(x[[".group_named"]], na.rm = TRUE)) attr(ret, "group_names") <- labels
  return(ret)
}

#' @keywords internal
#' @exportS3Method ivs::iv_restore
iv_restore.age_interval <- function(x, to, ...){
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
#' @param x A character vector of completed-age labels, such as `"< 5"`,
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
#' valid_age_interval_symbol(c("< 5", "5-9", "10+"))
#' result <- valid_age_interval_symbol(c("5-9", "unknown", NA_character_))
#' attr(result, "locations")
#' @export
valid_age_interval_symbol <- function(x){
  symbol_regex <- regex("(through|thru|total|to|-|<|>|\\+|all|plus|above|,)", ignore_case = TRUE)
  invalid <- stringr::str_remove_all(x, symbol_regex) |> stringr::str_trim()
  malformed <- !(str_detect(x, symbol_regex) | str_detect(x, "^[:digit:]{1,3}$")) | str_detect(invalid, "[:alpha:]")

  malformed <- is.na(x) | malformed
  if(any(malformed)){
    prob_ndx <- which(malformed)

    ret <- FALSE
    attr(ret, "problems") <- x[prob_ndx]
    attr(ret, "locations") <- prob_ndx
  } else {
    ret <- TRUE
    attr(ret, "problems") <- NULL
    attr(ret, "locations") <- NULL
  }
  return(ret)
}

#' Define age intervals from cut points or paired bounds
#'
#' Describe adjacent age bands with `breaks`, or supply paired `start` and
#' `end` bounds for intervals with gaps or overlaps. Use these intervals to
#' define reporting categories, record ages known only as ranges, or compare
#' age coverage. Each interval includes `start` and excludes `end`: bounds
#' 1 and 5 describe completed ages 1–4. Gaps and overlaps are allowed.
#' @param breaks An unclassed numeric vector of at least two strictly increasing,
#'   nonnegative cut points, or NULL (the default) to use paired bounds. Missing
#'   values are not allowed. Only the final cut point may be Inf. Each consecutive
#'   pair defines one interval; no boundary is appended. Supply `breaks` without
#'   `start` or `end`. Names on cut points are ignored.
#' @param start,end Nonnegative numeric endpoints. A scalar end is recycled
#'   to the length of start. Only end may be Inf. Missing pairs require two NAs.
#' @param unit Optional time unit, such as "year" or "day".
#' @param below,sep,above Display symbols, as in [as_age_interval()].
#' @details
#' `age_interval` is an S3 subclass of `ivs_iv`. Classification accepts
#' supported `units` objects and performs explicit unit conversion.
#' @section Interval relationships:
#' Each element represents one age range with a lower and upper bound. A vector
#' may contain overlapping intervals: some ages can belong to more than one
#' range. Overlap is valid interval data; the vector does not necessarily define
#' a mutually exclusive classification. Adjacent intervals `[0, 5)` and
#' `[5, 10)` do not overlap because their upper bounds are excluded.
#'
#' Operations impose their own requirements. For example, [categorize_age()]
#' errors by default when an observation matches multiple intervals; an explicit
#' `multiple` policy selects one match. [classify_age_scheme()] returns all
#' memberships in a scheme. See [age_scheme()] for completeness and partitions
#' relative to an age domain.
#' @details
#'
#' With `breaks`, `n` cut points create `n - 1` adjacent intervals. A finite
#' final cut is the exclusive upper boundary of the final interval; append Inf
#' for an open-ended group. These rules agree with numeric cut points in
#' [categorize_age()]. In contrast, [as_age_interval()] retains its legacy
#' numeric conversion rule, adding a one-unit interval after a finite final cut.
#'
#' Fractional bounds are preserved. Intervals with fractional endpoints display
#' as `[start, end)`; whole-number bounds retain completed-age labels such as 1-4.
#' Assign category labels with `names(x) <- labels`. Classification and factor
#' coercion use nonblank names, falling back to interval labels for missing or
#' blank names. Distinct intervals must have unique resulting factor labels.
#' Names follow observations through slicing, sorting, concatenation and casts;
#' interval set operations discard names because they can create new intervals.
#' Names do not change interval equality or ordering.
#' Concatenation normalizes NA names to blank names; both use formatted-label
#' fallback during classification. Raw interval record vectors are not supported
#' as native data.table columns. For those workflows, use ordinary start/end/unit
#' columns and retain the original definition separately; use vctrs/dplyr for
#' validated binding of interval vector columns.
#' @return An `age_interval` vector with `length(breaks) - 1` intervals when
#'   using cut points, or one interval per element of `start` with paired bounds.
#'   It retains the supplied bounds and one common unit. Use `names()` to
#'   assign optional labels and [categorize_age()] to classify observations.
#' @seealso [as_age_interval()] for label conversion; [age_group()] for assignments;
#'   [age_scheme()] for reusable definitions; [has_overlaps()] for overlap checks.
#' @export
#' @examples
#' age_interval(breaks = c(0, 5, 18, 65, Inf), unit = "year")
#' age_interval(breaks = c(0, 5, 18), unit = "year")
#' # Adjacent intervals: age 5 belongs only to the second interval.
#' age_interval(start = c(0, 5), end = c(5, 10), unit = "year")
#' # Overlapping intervals share ages from 5 up to, but excluding, 10.
#' age_interval(start = c(0, 5), end = c(10, 15), unit = "year")
#' # Gapped intervals leave ages from 5 up to 10 uncovered.
#' age_interval(start = c(0, 10), end = c(5, 15), unit = "year")
#' groups <- age_interval(breaks = c(0, 0.077, 1, 3), unit = "year")
#' names(groups) <- c("Neonate", "Infant", "Toddler")
#' categorize_age(units::set_units(c(0.02, 0.5, 2), "year"), by = groups)
age_interval <- function(start = double(), end = double(), unit = NULL,
                      below = "0-", sep = "-", above = "+", breaks = NULL) {
  if (!is.null(breaks)) {
    if (!missing(start) || !missing(end)) {
      age_abort("Supply `breaks` without `start` or `end`")
    }
    if (!is.numeric(breaks) || is.object(breaks) || !is.null(dim(breaks)) ||
        length(breaks) < 2L || anyNA(breaks) || any(breaks < 0) ||
        is.unsorted(breaks, strictly = TRUE) ||
        any(!is.finite(utils::head(breaks, -1L)))) {
      age_abort(paste("`breaks` must contain at least two strictly increasing,",
                 "nonmissing, nonnegative numeric cut points; only the final cut may be Inf"))
    }
    start <- utils::head(breaks, -1L)
    end <- utils::tail(breaks, -1L)
  }
  new_age_interval(start, end, symbols = list(below = below, sep = sep, above = above),
                unit = unit)
}

# Record vectors cannot use the physical names attribute: it identifies fields.
# Expose observation names through names(), and carry them in the slicing proxy.
#' @exportS3Method base::names age_interval
names.age_interval <- function(x) attr(x, "group_names")

#' @exportS3Method base::`names<-` age_interval
`names<-.age_interval` <- function(x, value) {
  if (!is.null(value)) {
    value <- as.character(value)
    if (length(value) > length(x)) age_abort("Too many group names")
    length(value) <- length(x)
  }
  attr(x, "group_names") <- value
  x
}

#' @exportS3Method vctrs::vec_proxy
vec_proxy.age_interval <- function(x, ...) {
  fields <- unclass(x)
  vctrs::new_data_frame(list(start = fields[["start"]], end = fields[["end"]],
                            .group_names = names(x) %||% rep(NA_character_, length(fields[["start"]])),
                            .group_named = rep(!is.null(names(x)), length(fields[["start"]]))))
}

# Names describe observations, not interval identity or chronological order.
#' @exportS3Method vctrs::vec_proxy_equal
vec_proxy_equal.age_interval <- function(x, ...) {
  fields <- unclass(x)
  vctrs::new_data_frame(list(start = fields[["start"]], end = fields[["end"]]))
}

#' @exportS3Method vctrs::vec_proxy_compare
vec_proxy_compare.age_interval <- function(x, ...) vec_proxy_equal.age_interval(x)
