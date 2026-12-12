# age-interval-print.R
#
# Formatting and display helpers for age_interval objects.
# This file contains methods used for rendering age_interval values as character and factor-like outputs.

# Changes the interval to print out as typical age groups
#' @exportS3Method
format.agecraft_interval <- function(x, ...){
  as.character.agecraft_interval(x)
}

#' @exportS3Method
print.agecraft_interval <- function(x, ...){
  unit <- get_unit(x)
  if (is.null(unit)) unit <- "unknown"
  cat(sprintf("<age_interval (%s) [%d]>\n", unit, length(x)))
  out <- format.agecraft_interval(x, ...)
  print(out, quote = FALSE)
  invisible(x)
}

# Function from iv age to character age groups ---------------------------------------------------------------
#' Format age interval boundaries as labels
#'
#' Render boundaries using completed-age labels for whole-number intervals and
#' explicit right-open notation for fractional intervals. For ordinary display,
#' use `format()` or `as.character()` on an `agecraft_interval` vector.
#'
#' @param groups An `agecraft_interval` vector, or an ivs interval vector with numeric
#'   age boundaries. Missing intervals are allowed.
#' @param sep A single separator string for whole-number ranges. Defaults to
#'   the interval's stored separator, with `"-"` as fallback.
#' @param above A single suffix string for open-ended whole-number intervals.
#'   Defaults to the stored symbol, with `" +"` as fallback.
#' @param below A single string for intervals starting at zero. A string
#'   beginning with `"<"` displays the exclusive upper boundary; other strings
#'   retain the ordinary range format. Defaults to the stored symbol.
#' @param all_ages A single label for `[0, Inf)`. Defaults to `"All"`.
#' @return A character vector of the same length and order as `groups`.
#'   Missing intervals produce `NA_character_`. Custom interval names and units
#'   are not included in these boundary labels.
#' @details This compatibility helper formats boundaries; it does not validate
#'   an arbitrary object or reconstruct fractions from completed-age text.
#' @seealso [age_interval()] for construction; [as_age_interval()] for parsing
#'   supported labels; [categorize_age()] for names with boundary-label fallback.
#' @examples
#' bands <- age_interval(breaks = c(0, 5, 18, Inf), unit = "year")
#' age_interval_to_char(bands)
#' age_interval_to_char(bands, below = "< ", sep = " to ", above = " plus")
#' @keywords internal
#' @export
age_interval_to_char <- function(groups, sep = get_symbols(groups)[["sep"]] %||% "-",
                              above = get_symbols(groups)[["above"]] %||% " +",
                              below = get_symbols(groups)[["below"]] %||% "0",
                              all_ages = "All") {
  sep = sep %||% get_symbols(groups)[["sep"]] %||% "-"
  above = above %||% get_symbols(groups)[["above"]] %||% " +"
  below = below %||% get_symbols(groups)[["below"]] %||% "0"
  all_ages = all_ages %||% "All"

  starts <- ivs::iv_start(groups)
  ends <- ivs::iv_end(groups)

  # format the regular character vector with separators for multiple ages covered and single numbers if only one age covered
  ret <- character(length = length(groups)) # ret is the vector to return

  # use a separator for multi-ages is TRUE
  missing <- is.na(starts) | is.na(ends)
  multi_ages <- !missing & (starts != (ends - 1))
  ret[multi_ages] <- paste0(starts[multi_ages], sep, ends[multi_ages] - 1)

  # Fractional bounds use explicit right-open notation, never end minus one.
  fractional <- !missing & (starts != trunc(starts) | (is.finite(ends) & ends != trunc(ends)))
  ret[fractional] <- paste0("[", starts[fractional], ", ", ends[fractional], ")")

  # use a single age when separator is not needed
  single <- !missing & !multi_ages & !fractional
  ret[single] <- starts[single]

  # if any of the mutli age groups starts with zero and the '<' below character is present in symbols, then format the
  # group to use the below symbol and the end of the group to show less than that age.
  zero_present <- !missing & !fractional & (starts <= 0 & 0 < ends) & str_detect(below, "^<")
  if(any(zero_present)) ret[zero_present] <- paste0(below, iv_end(groups[zero_present]))
  rm(zero_present)

  # check for using the above character when any group ends with Inf, then use the above symbol
  inf_present <- !missing & !fractional & (ends == Inf)
  if(any(inf_present)) ret[inf_present] <- paste0(iv_start(groups[inf_present]), above)

  # represent all ages as a single label
  all_present <- !missing & starts <= 0 & ends == Inf
  if(any(all_present)) ret[all_present] <- all_ages
  ret[missing] <- NA_character_
  ret
}

#' Coerce age_interval to character vector
#'
#' Get a character vector from an age_interval object.
#'
#' @param x  an age group object
#' @param ... Reserved for future extensions; currently ignored.
#'
#' @return  age groups as a character vector.
#' @exportS3Method base::as.character agecraft_interval
as.character.agecraft_interval <- function(x, ...){
  syms <- get_symbols(x)
  if(!rlang::is_empty(x)) age_interval_to_char(x, sep = syms$sep, above = syms$above, below = syms$below) else character(0)
}

#' Coerce age_interval to a nominal factor
#'
#' @param x An age_interval vector.
#' @param ... Reserved for future extensions; currently ignored.
#' @return A nominal factor using nonblank group names, otherwise interval labels.
#'   Levels follow interval order; distinct intervals require unique labels.
#' @exportS3Method generics::as.factor agecraft_interval
#' @examples
#'
#' ag <- as_age_interval(c(0, 1, 5, 10, 20, 30, 40, 50))
#' ag
#' ag_fac <- generics::as.factor(ag)
#' ag_fac
#'
#' ag_ord <- generics::as.ordered(ag)
#' ag_ord
#'
as.factor.agecraft_interval <- function(x, ...) {
  factor(age_interval_labels(x), levels = unique(age_interval_labels(sort(x))))
}

#' Coerce age_interval to ordered factor
#'
#' @param x An age_interval vector.
#' @param ... Reserved for future extensions; currently ignored.
#' @return An ordinal factor using nonblank group names, otherwise interval labels.
#'   Levels follow interval order; distinct intervals require unique labels.
#' @exportS3Method generics::as.ordered agecraft_interval
as.ordered.agecraft_interval <- function(x, ...) {
  factor(age_interval_labels(x), levels = unique(age_interval_labels(sort(x))), ordered = TRUE)
}
