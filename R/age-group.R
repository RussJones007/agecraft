#' Create age groups with interval definitions
#'
#' Construct an `agecraft_group` object from category labels and their defining age
#' intervals. The object records each observation's category and retains the
#' `agecraft_interval` vector defining all available categories.
#'
#' Use `age_group()` when the category labels are already known. To assign
#' numerical ages to categories, use [categorize_age()], which returns an
#' `agecraft_group` object by default. See [age_group class][age_group-class] for the class structure
#' and supported operations, and [agecraft-classes] for the package's four classes.
#'
#' Subsetting retains unused levels and their definitions. Use `droplevels()`
#' to remove them together, or [group_intervals()] to retrieve the definitions.
#' When combining vectors, the bounds, labels and definition units must match.
#' Unique nonblank relabeling is allowed; reordering or merging levels is not.
#'
#' Use `generics::as.factor()` or `generics::as.ordered()` to discard interval
#' metadata. Base coercers retain existing factor subclasses. For data-frame
#' binding, use `vctrs::vec_rbind()`; base binding can discard the metadata.
#' Direct `data.table::rbindlist()` can strip the subclass and interval definitions
#' even for matching levels; it does not validate definitions across inputs.
#' Use validated binding before converting a compatible table.
#' Original numerical ages and scheme provenance are not stored. The `units`
#' attribute, when present, describes the original observations; definition
#' units are available from `group_intervals()`.
#' Use [age_intervals()] as the common definition accessor and [units()] for
#' definition units. The class-specific accessor remains supported without
#' deprecation warnings.
#'
#' @param x Character category labels or a factor, one value per observation.
#'   Every non-missing label must match a category defined by `intervals`.
#'   Missing values are allowed. For `is_age_group()` and `group_intervals()`,
#'   an object to identify or an `agecraft_group` object to inspect, respectively.
#' @param intervals An `agecraft_interval` vector in chronological order. Each
#'   interval must be present and have a unique nonblank label, supplied by
#'   its name or formatted bounds. Unused intervals are retained as levels.
#' @return `age_group()` returns an `agecraft_group` object with classes
#'   `c("agecraft_group", "ordered", "factor")`, having the same length and observation
#'   names as `x`. Factor codes and levels represent the supplied assignments;
#'   an associated `agecraft_interval` vector defines one interval per level,
#'   including unused categories. Retrieve it with `group_intervals()`.
#'   `is_age_group()` returns a logical scalar; `group_intervals()` returns
#'   the defining `agecraft_interval` vector, including unused categories.
#' @seealso [age_group class][age_group-class] for the class contract; [agecraft-classes] for
#'   relationships among ages, intervals, assignments and schemes.
#' @section Saved objects:
#' Earlier development versions used the class name `age_group` for interval
#' records. Reconstruct those ranges with [age_interval()] before using them.
#' They are not categorical assignments: `is_age_group()` returns `FALSE`.
#' Rebuild saved assignments with [age_group()] and their interval definitions.
#' Objects with old class tags do not dispatch to the current group methods.
#' @examples
#' bands <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
#' names(bands) <- c("Preschool", "School age", "Adult")
#' groups <- age_group(c("Adult", "Preschool", NA), intervals = bands)
#' as.character(groups)     # One assignment per observation
#' age_intervals(groups)  # One interval per available category
#' droplevels(groups)       # Remove unused School age and its interval
#' @export
age_group <- function(x = character(), intervals) {
  reject_legacy_age_group(x)
  validate_age_interval(intervals)
  labels <- age_interval_labels(intervals)
  if (anyNA(intervals) || anyNA(labels) || anyDuplicated(labels) ||
      any(!nzchar(trimws(labels))) || !identical(order(intervals), seq_along(intervals))) {
    age_abort("intervals must have present intervals, unique nonblank labels and chronological order")
  }
  if (!(is.character(x) || is.factor(x))) age_abort("x must contain category labels")
  values <- as.character(x)
  if (any(!is.na(values) & !values %in% labels)) age_abort("Unknown category label")
  out <- new_age_group(match(values, labels), intervals, labels)
  names(out) <- names(x)
  out
}

new_age_group <- function(codes, intervals, labels = age_interval_labels(intervals), units = NULL) {
  structure(as.integer(codes), levels = labels, intervals = intervals, units = units,
            class = c("agecraft_group", "ordered", "factor"))
}

validate_age_group <- function(x) {
  reject_legacy_age_group(x)
  g <- attr(x, "intervals", exact = TRUE)
  validate_age_interval(g)
  labels <- levels(x)
  codes <- unclass(x)
  if (!identical(class(x), c("agecraft_group", "ordered", "factor")) ||
      !is.integer(codes) || !is.character(labels) ||
      length(labels) != length(g) || anyNA(g) ||
      anyNA(labels) || anyDuplicated(labels) || any(!nzchar(trimws(labels))) ||
      !identical(labels, age_interval_labels(g)) ||
      !identical(order(g), seq_along(g)) ||
      any(!is.na(codes) & (codes < 1L | codes > length(labels)))) {
    age_abort("Invalid age_group level-to-interval mapping")
  }
  invisible(x)
}

# Reject the pre-refactor interval representation before factor dispatch.
reject_legacy_age_group <- function(x) {
  if (inherits(x, "age_group") && inherits(x, "ivs_iv")) {
    age_abort(paste("Legacy age_group interval object: rebuild it with age_interval()",
               "using the original bounds, units and names before use.",
               "age_group now represents categorical assignments."))
  }
  invisible(NULL)
}

#' @rdname age_group
#' @export
is_age_group <- function(x) {
  inherits(x, "agecraft_group") && typeof(x) == "integer" && is.ordered(x) &&
    !inherits(x, "ivs_iv")
}

#' @rdname age_group
#' @export
group_intervals <- function(x) {
  age_intervals.agecraft_group(x)
}

#' @export
#' @name age_group-class
#' @rdname age_group-class
#' @param x An `agecraft_group` vector.
#' @param i Observation indices, following ordinary vector subsetting.
#' @param ... For subsetting, forwarded to the inherited factor method.
#'   `droplevels()` currently ignores these arguments.
#' @param drop If `TRUE`, remove unused categories and their definitions after
#'   subsetting. The default retains all category definitions.
`[.agecraft_group` <- function(x, i, ..., drop = FALSE) {
  validate_age_group(x)
  out <- NextMethod("[", drop = FALSE)
  attr(out, "intervals") <- attr(x, "intervals", exact = TRUE)
  attr(out, "units") <- attr(x, "units", exact = TRUE)
  if (drop) out <- droplevels(out)
  out
}

#' @noRd
#' @export
`[[.agecraft_group` <- function(x, ...) x[..., drop = FALSE]

#' @export
#' @rdname age_group-class
#' @param exclude Must be `NA`; missing assignments are not categories.
droplevels.agecraft_group <- function(x, exclude = NA, ...) {
  validate_age_group(x)
  if (!identical(exclude, NA)) {
    age_abort("age_group only supports exclude = NA; missing values are not categories")
  }
  used <- seq_along(levels(x)) %in% as.integer(x)
  out <- new_age_group(match(as.integer(x), which(used)), group_intervals(x)[used],
                          levels(x)[used], attr(x, "units", exact = TRUE))
  names(out) <- names(x)
  out
}

#' @noRd
#' @export
`levels<-.agecraft_group` <- function(x, value) {
  validate_age_group(x)
  if (!is.character(value) || length(value) != nlevels(x) || anyNA(value) ||
      anyDuplicated(value) || any(!nzchar(trimws(value))) ||
      (!identical(value, levels(x)) && setequal(value, levels(x)))) {
    age_abort("Use unique nonblank labels without reordering or merging categories")
  }
  g <- group_intervals(x)
  attr(x, "levels") <- value
  names(g) <- value
  attr(x, "intervals") <- g
  x
}

#' @noRd
#' @export
as.factor.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  out <- factor(as.character(x), levels = levels(x))
  names(out) <- names(x)
  out
}

#' @noRd
#' @export
as.ordered.agecraft_group <- function(x, ...) {
  out <- as.factor.agecraft_group(x)
  class(out) <- c("ordered", "factor")
  out
}

#' @noRd
#' @export
rep.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  idx <- rep(seq_along(x), ...)
  x[idx]
}

#' @noRd
#' @export
`[<-.agecraft_group` <- function(x, i, ..., value) {
  validate_age_group(x)
  if (is_age_group(value)) {
    age_group_common(x, value)
    value <- as.character(value)
  }
  if (any(!is.na(value) & !as.character(value) %in% levels(x))) {
    age_abort("Replacement must use existing category labels")
  }
  out <- NextMethod("[<-")
  validate_age_group(out)
  out
}

age_group_common <- function(x, y) {
  gx <- group_intervals(x)
  gy <- group_intervals(y)
  if (!identical(levels(x), levels(y)) ||
      !identical(ivs::iv_start(gx), ivs::iv_start(gy)) ||
      !identical(ivs::iv_end(gx), ivs::iv_end(gy)) ||
      !identical(attr(gx, "unit"), attr(gy, "unit"))) {
    age_abort("age_group definitions, labels and units must match")
  }
  if (!identical(attr(gx, "symbols"), attr(gy, "symbols"))) {
    attr(gx, "symbols") <- attr(age_interval(numeric(), numeric()), "symbols")
  }
  names(gx) <- levels(x)
  unit <- attr(x, "units", exact = TRUE)
  if (!identical(unit, attr(y, "units", exact = TRUE))) unit <- NULL
  new_age_group(integer(), gx, levels(x), unit)
}

#' @noRd
#' @export
c.agecraft_group <- function(..., recursive = FALSE) {
  xs <- list(...)
  invisible(lapply(xs, reject_legacy_age_group))
  if (!all(vapply(xs, is_age_group, logical(1)))) {
    age_abort("Convert explicitly before mixing age_group with other types")
  }
  ptype <- Reduce(age_group_common, xs)
  codes <- do.call(c, lapply(xs, function(x) {
    out <- as.integer(x)
    names(out) <- names(x)
    out
  }))
  out <- new_age_group(codes, group_intervals(ptype), levels(ptype), attr(ptype, "units"))
  names(out) <- names(codes)
  out
}

#' @noRd
#' @exportS3Method vctrs::vec_proxy
vec_proxy.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  out <- as.integer(x)
  names(out) <- names(x)
  out
}

#' @noRd
#' @exportS3Method vctrs::vec_restore
vec_restore.agecraft_group <- function(x, to, ...) {
  reject_legacy_age_group(x)
  out <- new_age_group(x, group_intervals(to), levels(to), attr(to, "units"))
  names(out) <- names(x)
  validate_age_group(out)
  out
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_group.agecraft_group <- function(x, y, ...) age_group_common(x, y)

#' @noRd
#' @exportS3Method vctrs::vec_cast
vec_cast.agecraft_group.agecraft_group <- function(x, to, ...) {
  age_group_common(x, to)
  codes <- as.integer(x)
  names(codes) <- names(x)
  vec_restore.agecraft_group(codes, to)
}

#' @noRd
#' @export
`[[<-.agecraft_group` <- function(x, i, ..., value) {
  x[i] <- value
  x
}

#' @noRd
#' @export
Ops.agecraft_group <- function(e1, e2) {
  reject_legacy_age_group(e1)
  if (!missing(e2)) reject_legacy_age_group(e2)
  if (is_age_group(e1) && is_age_group(e2)) age_group_common(e1, e2)
  else if (is.factor(e1) && is.factor(e2)) {
    age_abort("Convert explicitly before comparing categories with ordinary factors")
  }
  NextMethod()
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_group.factor <- function(x, y, ...) {
  reject_legacy_age_group(x)
  age_abort("Convert explicitly before mixing age_group with other types")
}
#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.factor.agecraft_group <- function(x, y, ...) vec_ptype2.agecraft_group.factor(y, x, ...)
#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_group.ordered <- function(x, y, ...) vec_ptype2.agecraft_group.factor(x, y, ...)
#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.ordered.agecraft_group <- function(x, y, ...) vec_ptype2.agecraft_group.factor(y, x, ...)
#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.agecraft_group.character <- function(x, y, ...) vec_ptype2.agecraft_group.factor(x, y, ...)
#' @noRd
#' @exportS3Method vctrs::vec_ptype2
vec_ptype2.character.agecraft_group <- function(x, y, ...) vec_ptype2.agecraft_group.factor(y, x, ...)

#' @noRd
#' @exportS3Method vctrs::vec_ptype_full
vec_ptype_full.agecraft_group <- function(x, ...) {
  unit <- attr(group_intervals(x), "unit", exact = TRUE)
  if (is.null(unit)) unit <- "unspecified"
  paste0("age_group [", unit, "]")
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype_abbr
vec_ptype_abbr.agecraft_group <- function(x, ...) {
  unit <- attr(group_intervals(x), "unit", exact = TRUE)
  if (is.null(unit)) unit <- "unk"
  paste0("aGrp-", unit)
}

#' @noRd
#' @export
print.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  unit <- attr(attr(x, "intervals", exact = TRUE), "unit", exact = TRUE)
  if (is.null(unit)) unit <- "unknown"
  cat(sprintf("<age_group (%s) [%d]>\n", unit, length(x)))
  print(as.ordered.agecraft_group(x), ...)
  invisible(x)
}

#' @noRd
#' @exportS3Method stats::reorder
reorder.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  age_abort("Category levels must remain chronological; convert to an ordinary factor for display ordering")
}

#' @noRd
#' @exportS3Method stats::relevel
relevel.agecraft_group <- function(x, ref, ...) {
  validate_age_group(x)
  age_abort("Category levels must remain chronological; convert to an ordinary factor for display ordering")
}

# Forward valid assignments to ordinary factor methods; never interpret an old
# interval record as factor codes through inherited coercion/formatting paths.
#' @noRd
#' @export
as.character.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  NextMethod("as.character")
}

#' @noRd
#' @export
as.integer.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  NextMethod("as.integer")
}

#' @noRd
#' @export
format.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  NextMethod("format")
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype
vec_ptype.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  x[0]
}
