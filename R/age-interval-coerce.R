# age-interval-coerce.R
#
# Coercion infrastructure for age_interval objects.
# This file contains vctrs coercion methods plus as_age_interval() constructors and related coercion helpers.

# Coercion keeps age units explicit. Different display symbols use canonical labels.
age_interval_common_unit <- function(x, y) {
  x_unit <- normalize_age_unit(get_unit(x))
  y_unit <- normalize_age_unit(get_unit(y))
  if (!identical(x_unit, y_unit)) {
    age_abort("Cannot combine or cast age groups with incompatible units; convert explicitly first")
  }
  x_unit
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype
vec_ptype.agecraft_interval <- function(x, ...) {
  new_age_interval(symbols = get_symbols(x), unit = get_unit(x))
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype_finalise
vec_ptype_finalise.agecraft_interval <- function(x, ...) {
  new_age_interval(symbols = get_symbols(x), unit = get_unit(x))
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_interval.agecraft_interval <- function(x, y, ...) {
  unit <- age_interval_common_unit(x, y)
  symbols <- if (identical(get_symbols(x), get_symbols(y))) get_symbols(x) else
    list(below = "0-", sep = "-", above = "+")
  new_age_interval(symbols = symbols, unit = unit)
}

#' @noRd
#' @exportS3Method vctrs::vec_cast
vec_cast.agecraft_interval.agecraft_interval <- function(x, to, ...) {
  age_interval_common_unit(x, to)
  ret <- new_age_interval(ivs::iv_start(x), ivs::iv_end(x), get_symbols(to), unit = get_unit(to))
  names(ret) <- names(x)
  ret
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_interval.double <- function(x, y, ...) {
  age_abort("Convert numeric cut points with as_age_interval() before combining")
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.double.agecraft_interval <- function(x, y, ...) {
  vec_ptype2.agecraft_interval.double(y, x, ...)
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_interval.ivs_iv <- function(x, y, ...) {
  age_abort("Arguments must have the same class. Convert bare intervals with as_age_interval() before combining or calling ivs::iv_set_intersect()")
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.ivs_iv.agecraft_interval <- function(x, y, ...) {
  vec_ptype2.agecraft_interval.ivs_iv(y, x, ...)
}

# Explicit casts to bare intervals discard display and unit metadata.
#' @noRd
#' @exportS3Method vctrs::vec_cast
vec_cast.ivs_iv.agecraft_interval <- function(x, to, ...) {
  ivs::iv(as.double(ivs::iv_start(x)), as.double(ivs::iv_end(x)))
}

#' @noRd
#' @exportS3Method vctrs::vec_cast
vec_cast.agecraft_interval.ivs_iv <- function(x, to, ...) {
  ret <- new_age_interval(ivs::iv_start(x), ivs::iv_end(x), get_symbols(to), unit = get_unit(to))
  names(ret) <- names(x)
  ret
}

#' @noRd
#' @exportS3Method base::as.integer agecraft_interval
as.integer.agecraft_interval <- function(x, ...){
  ret <- iv_start(x) |> trunc()
  if(is.double(ret)) ret <- as.integer(ret)
  ret
}

#' Convert age interval definitions
#'
#' Convert numeric cut points, character labels, factors, or interval vectors
#' to [age_interval()] definitions. These represent ranges, not categorical
#' assignments; use [age_group()] for assignments. `is_age_interval()` tests
#' class membership and is not a full structural validator.
#'
#' @param x for as_age_interval() a character, factor, numeric vector or interval vector [ivs::iv()]. Character based age
#'   groups,  like " <5, 5-10, 11-15", must have two two numbers separated by: "-", "to", "thru", or, "through". If x is
#'   numeric vector, each entry is treated as a cut point with each group abutting the previous group. See details
#'   below. For the is_age_interval() function, x is an object to test.
#'
#' @param below,sep,above  are scalar strings of valid symbols for age groups. Valid symbols are:
#'  * below: '<'
#'  * sep:   'through , 'thru', 'to', '-'
#'  * above: '>', '+', 'plus'
#' @param unit optional character string identifying the age unit (e.g. "year", "month", "day").
#'
#' @details
#' Combining age_interval vectors preserves their class and unit. Units must match
#' (including the presence or absence of units); convert explicitly beforehand.
#' Differing display symbols fall back to canonical 0-, -, and + symbols.
#' For [ivs::iv_set_intersect()], both arguments must have the same class:
#' mixing an age_interval with a bare ivs interval is an error in either order.
#' Convert bare intervals with as_age_interval() before intersecting; their units
#' must also match the age groups.
#' Casting to a bare ivs interval explicitly discards age metadata.
#' Finite endpoints must be nonnegative numbers; fractional boundaries
#' are preserved without rounding. Numeric cuts must be strictly increasing,
#' with Inf allowed only at the end. At least two boundaries are required
#' for nonempty input. Empty input creates an empty vector. Missing character, factor,
#' and interval observations are preserved; numeric cut points cannot be missing.
#' Existing age intervals retain metadata unless explicitly overridden. Changing
#' an existing non-NULL unit requires explicit conversion first.
#'
#' The `agecraft_interval` class is based on numeric `ivs_iv` intervals. An [introduction to
#' ivs](https://davisvaughan.github.io/ivs/articles/ivs.html) intervals explains what they are, notation, and the math
#' that can be done with them. Regarding notation,age groups are presented as "5-10"  to represent all ages beginning
#' with 5 and ending with 10. However, the underneath encoding is a right open interval in this case
#' `[5, 11)` which means including five and all numbers through 10 but not including 11 which is the typical way ages are
#' interpreted.
#'
#' To convert from a character or factor vector to age_interval, the strings must be formatted using specific symbols to
#' show the age ranges. Those symbols are '-', 'to', 'through', or 'thru'. The exception are single ages that are
#' made into an age group of one year.  The as_age_interval() function also recognizes the prefix '<' to create a range of
#' ages from 0 up to but not including the given age. For example '< 5' would be all numbers below 5 but not including
#' 5. The Ages grouped above an age are recognized by the use of suffixes; '+', 'plus', 'above', and '>'.  These mean
#' the age stated plus all ages greater are included in the group. So, '80+' would be 80 and all greater ages. Two
#' special key words in the character vector can be used: 'all' and 'total', which are encoded as `[0, Inf)` and means all
#' ages.
#' Numeric values in character labels must be less than `2^53`, so that each
#' whole age and the exclusive boundary one unit above it are exactly
#' representable as doubles. Larger values error rather than rounding or
#' becoming an unintended open-ended interval. Numeric bounds can be supplied
#' directly with [age_interval()] when completed-age text is inappropriate.
#'
#' Numeric cut points define consecutive intervals, just as
#' `age_interval(by = cuts)` does. No final boundary is appended.
#' For example, `as_age_interval(c(0, 5, 18))` ends at 18; use
#' `c(0, 5, 18, Inf)` to include ages 18 and older. A single numeric
#' boundary errors; a character label such as `"18"` still denotes `[18, 19)`.
#'
#' A numeric vector will be converted to age groups by using each value as a cut point resulting in age groups with no
#' gaps. For example, a c(0,10,20,60,Inf) vector results in age groups: "0-9" "10-19", "20-59" and "60+".
#'
#' All age groups are encoded as right-open intervals. Examples `"< 5"`, `"0-4"`, `"85+"`, and `"14"` are encoded as
#' `[0, 5)`, `[0, 5)`, `[85, Inf)`, and `[14, 15)` respectively. Note that a single year of `"14"` is an age
#' group of one year encoded as an interval `[14, 15)` and is interpreted as all values beginning with 14 and
#' up to but not including 15.
#'
#' @return as_age_interval() returns an "agecraft_interval" vector with attributes of symbols used for the below, sep, and above
#'   characters.
#'
#' @examples
#'
#' # character vector of age groups
#' char_age_intervals <- c("0-5", "6-10", "11-20", "20+")
#'
#' ag <- as_age_interval(char_age_intervals)
#' ag
#' attributes(ag)
#'
#' # numeric vector of age cut points with 80 plus grouped together
#' num_cuts <- c(0,10,20,40,50,60,70,80,Inf)
#' ag_num <- as_age_interval(num_cuts, sep = " to ", above = " plus")
#' ag_num
#'
#' @seealso [age_interval()] for exact consecutive cut-point intervals;
#'   [categorize_age()] to classify observations.
#' @export
as_age_interval <- function(x = double(), below = "0-", sep = "-", above = "+", unit = NULL) {
  UseMethod("as_age_interval", x)
}

#' @rdname as_age_interval
#' @exportS3Method as_age_interval factor
as_age_interval.factor <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {
  as.character(x) |>
    as_age_interval.character(below = below, sep = sep, above = above, unit = unit)
}

#' @rdname as_age_interval
#' @exportS3Method as_age_interval character
as_age_interval.character <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {
  x <- str_trim(x, side = "both") |> str_to_lower()

  grammar <- "^(?:[0-9]+|< *[0-9]+|[0-9]+ *[-] *[0-9]+|[0-9]+ *(?:through|thru|to) *[0-9]+|[0-9]+ *(?:plus|above|>|\\+)|all(?: ages)?|total)$"
  if (any(!is.na(x) & !str_detect(x, grammar))) {
    age_abort("These age groups in x are malformed: use nonnegative whole numbers and supported symbols",
              class = "agecraft_error_invalid_interval",
              problem = age_problem_values(which(!is.na(x) & !str_detect(x, grammar)), x),
              remedy = 'Use labels such as "0-4", "5+", or construct fractional bounds with age_interval().')
  }
  # Whole-number labels must retain both their values and the end + 1 boundary.
  too_large <- vapply(stringr::str_extract_all(x, "[0-9]+"), function(tokens) {
    any(as.double(tokens) >= 2^53, na.rm = TRUE)
  }, logical(1))
  if (any(too_large)) {
    age_abort("Numeric values in character age labels must be less than 2^53",
              class = "agecraft_error_invalid_interval",
              problem = age_problem_values(which(too_large), x),
              remedy = "Use smaller whole-age labels or supply numeric bounds with age_interval().")
  }
  # check that the correct symbols are present
  valid_syms <- valid_age_interval_symbol(x[!is.na(x)])
  if(isFALSE(valid_syms)){
    msg <- paste0('These age groups in x are malformed: "', get_problems(valid_syms), '"')
    age_abort(msg)
  }
  rm(valid_syms)

  symbols <- list(below = character(),
                  sep = character(),
                  above = character())

  # get the symbols or character strings used in formatting the age group, always choose the first symbol encountered
  get_symbol <- compose(
    ~ if(length(.)) .[1] else NULL,
    stats::na.omit,
    ~ stringr::str_extract(string = x, pattern = .x)
  )

  below_str <- "^(< ?|0 ?-?)"
  symbols$below <- get_symbol(pattern = below_str) %||% below

  separator_str <- " ?(-|to|thru|through) ?"
  symbols$sep <- get_symbol(separator_str) %||% sep

  above_str <- " ?(plus|\\+|>|above)"
  symbols$above <- get_symbol(above_str) %||% above

  # get starts and ends. If special symbols/strings are present then replace them
  starts <- str_extract(x, regex("^(<|[0-9]+|all|total)", ignore_case = TRUE)) |>
    str_replace(pattern = regex("(all|total|<|-)", ignore_case = TRUE), replacement = "0") |>
    as.double()
  ends <- str_extract(x, regex("(>|[0-9]+|all( ages)?|total|\\+|plus|above)$", ignore_case = TRUE)) |>
    str_replace(pattern = regex("(all( ages)?|total|>|\\+|plus|above)", ignore_case = TRUE), replacement = "Inf") |>
    as.double()

  # check if any NAs exists and throw error with message
  st_ndx <- !is.na(x) & is.na(starts)
  en_ndx <- !is.na(x) & is.na(ends)
  if(any(st_ndx | en_ndx)) {
    ndx <- c(which(st_ndx), which(en_ndx)) |> unique() |> sort()
    err_age_intervals <- x[ndx] |> paste(collapse = ", ") |> unique()
    msg <- paste0("Unrecognized groups in x: ", err_age_intervals)
    age_abort(msg)
  }

  inclusive <- !is.na(x) & !str_detect(x, "^<")
  ends[inclusive] <- ends[inclusive] + 1
  ret <- new_age_interval(starts, ends, symbols, unit = unit)

  return(ret)
}

# integer vectors cannot include the grouped upper age range as integer cannot include 'Inf'
# this function passes the vector to the as_age_interval.double() function.
#' @rdname as_age_interval
#' @exportS3Method as_age_interval integer
as_age_interval.integer <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {
  x <- as.double(x)
  as_age_interval.double(x, below, sep, above, unit = unit)
}

#' @rdname as_age_interval
#' @exportS3Method as_age_interval double
as_age_interval.double <- function(x = double(), below = "0-", sep = "-", above = "+", unit = NULL) {
  if (anyNA(x) || any(x < 0)) {
    age_abort("Numeric cut points must be nonmissing, nonnegative numbers (or final Inf)")
  }
  if (is.unsorted(x, strictly = TRUE)) {
    age_abort("Numeric cut points must be strictly increasing")
  }
  if (length(x) == 1L) {
    age_abort("Numeric cut points require at least two boundaries",
              class = "agecraft_error_invalid_interval",
              remedy = "Supply both boundaries; use Inf explicitly for an open-ended top interval.")
  }
  start <- utils::head(x, -1L)
  end <- utils::tail(x, -1L)

  syms <- list("below" = below, "sep" = sep, "above" = above)

  #check the symbols are valid
  valid_syms <- valid_age_interval_symbol(unlist(syms))
  if(isFALSE(valid_syms)){
    msg <- paste0('These age groups in x are malformed: "', get_problems(valid_syms), '"')
    age_abort(msg)
  }
  rm(valid_syms)

  new_age_interval(start = start, end = end, symbols = syms, unit = unit)
}

#' @rdname as_age_interval
#' @exportS3Method as_age_interval ivs_iv
as_age_interval.ivs_iv <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {
  syms <- list("below" = below, "sep" = sep, "above" = above)
  unit <- unit %||% attr(x, "unit")
  new_age_interval(ivs::iv_start(x), ivs::iv_end(x), syms, unit = unit)
}

#' @rdname as_age_interval
#' @exportS3Method as_age_interval agecraft_interval
as_age_interval.agecraft_interval <- function(x, below = "0-", sep = "-", above = "+", unit = NULL) {
  symbols <- get_symbols(x)
  if (!missing(below)) symbols$below <- below
  if (!missing(sep)) symbols$sep <- sep
  if (!missing(above)) symbols$above <- above
  if (missing(unit)) unit <- get_unit(x)
  if (!identical(normalize_age_unit(unit), get_unit(x)) && !is.null(get_unit(x))) {
    age_abort("Changing age units requires explicit conversion first")
  }
  ret <- new_age_interval(ivs::iv_start(x), ivs::iv_end(x), symbols, unit)
  names(ret) <- names(x)
  ret
}
