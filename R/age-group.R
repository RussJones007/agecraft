#' Assigned age groups and their interval definitions
#'
#' @name agecraft_group
#' @aliases age_group-class
#' @description
#' An `agecraft_group` vector records one age-group assignment per observation.
#' It is an ordered factor that keeps the interval definition behind every
#' level, including levels with no observations. This lets you inspect the
#' boundaries and retain consistent groups when you subset or combine data.
#'
#' Use [age_group()] to classify ages or to match existing category labels to
#' interval definitions. [categorize_age()] also returns this class by default.
#' @section Representation and storage:
#' The classes are `c("agecraft_group", "ordered", "factor")`. Like an ordered
#' factor, the vector represents assignments using integer codes and category
#' levels. Category labels become factor levels, and the integer codes identify
#' each observation's level. The object does not store a
#' separate character vector of labels. These codes identify groups, not
#' numerical ages.
#'
#' An associated `agecraft_interval` vector supplies one defining interval per
#' level, in the same chronological order. Each definition is present and has a
#' unique, nonblank label. Observation names are independent of category names.
#' Missing assignments use `NA`; missingness is not an additional category.
#' Empty assignment vectors and empty category definitions are supported.
#'
#' Original numerical ages, birth/reference dates, and scheme provenance are
#' not retained. Keep those separately when you need them. A group contains interval definitions; it
#' does not inherit from `agecraft_interval`.
#' @section Creation and inspection:
#' Use [age_group()] with ages, Date or POSIXct birth dates and an explicit
#' reference date, observed intervals, or existing category labels and their
#' definitions. [categorize_age()] also classifies numerical ages or
#' observed intervals; its default result is an `agecraft_group` object.
#'
#' `as.character(x)` retrieves one label per observation. `levels(x)` lists all
#' available categories. [interval_definitions()] retrieves one defining interval per
#' category, including unused categories, rather than one interval per
#' observation. For matched intervals per observation, use
#' `interval_definitions(x)[as.integer(x)]`. [is_age_group()] identifies the
#' assignment representation; it is not a full metadata validator.
#'
#' Definition units belong to the intervals returned by `interval_definitions()`. An
#' optional observation-unit attribute on classified groups describes the
#' original observations and can differ from the definition unit.
#' @section Subsetting and replacement:
#' `x[i, drop = FALSE]` returns an `agecraft_group` vector retaining all
#' category definitions; `drop = TRUE` removes unused categories and their
#' definitions after subsetting. Indices follow ordinary vector subsetting;
#' further dots are forwarded to the inherited factor operation. `x[[...]]`
#' uses the same class-preserving extraction rules. `droplevels(x, exclude =
#' NA, ...)` removes unused levels and definitions together; only `exclude =
#' NA` is accepted because missing assignments are not categories. Dots are
#' currently ignored. Observation names and original observation-unit metadata
#' are preserved by subsetting and dropping levels.
#'
#' `levels(x) <- labels` requires one unique, nonblank, non-missing label per
#' existing category. Relabeling updates interval names while reordering or
#' merging categories is rejected. To replace assignments, supply existing
#' category labels or missing values. A replacement group must have compatible
#' interval definitions. `rep(x, ...)` passes repetition arguments to ordinary
#' vector repetition while retaining definitions. `c(...)` requires compatible
#' definitions; its `recursive` argument is accepted but currently ignored.
#' Compatible comparisons follow ordered-factor semantics; comparison with
#' ordinary factors requires explicit conversion, and arithmetic follows factor
#' restrictions. Use ordinary factors for display-only reordering with
#' `relevel()` or `reorder()`.
#' @section Display, coercion and units:
#' `print(x)` displays category labels, the category-definition unit and
#' available levels, and invisibly returns `x`. `format(x, ...)` and
#' `as.character(x, ...)` follow factor conventions after validating the stored
#' assignment representation. `as.integer(x)` returns factor codes, not
#' numerical ages. `generics::as.factor(x)` and `generics::as.ordered(x)`
#' return ordinary factors with observation names and existing levels, dropping
#' interval metadata; their dots are ignored. Base factor coercers retain an
#' existing factor subclass.
#'
#' `units(x)` returns the definitions' `symbolic_units`, or NULL when
#' unspecified, after validation without repair. This can differ from original
#' observation units. Symbol conventions and nonstandard unit strings follow
#' [agecraft_interval]. The getter does not modify assignments or metadata.
#' There is no Agecraft unit-replacement method.
#' @section Metadata preservation and interoperability:
#' Combining groups requires identical ordered category labels, interval bounds
#' and definition units. If you change the boundaries, classify the original
#' ages again. Mixing groups with ordinary factors or character vectors
#' requires explicit conversion. Combining groups drops differing original
#' observation-unit attributes while preserving common definition units.
#' Conflicting display symbols normalize to package defaults. Use
#' `vctrs::vec_rbind()` or `dplyr::bind_rows()` for validated table binding.
#' Base data-frame binding and direct `data.table::rbindlist()` can strip the
#' subclass and definitions, even for matching levels; they do not validate
#' different definitions across inputs. Bind compatible groups with class-aware
#' tools before converting tables.
#' @section Saved objects:
#' Earlier development versions used the class name `age_group` for interval
#' records. Reconstruct those ranges with [age_interval()] before using them.
#' They are not categorical assignments: `is_age_group()` returns `FALSE`.
#' Rebuild saved assignments with [age_group()] and their interval definitions.
#' Objects with old class tags do not dispatch to the current group methods.
#' @seealso [age_group()] for construction; [categorize_age()] for classification;
#'   [interval_definitions()] for definitions; [agecraft_interval] for interval
#' behavior;   [agecraft-classes] for the four class roles.
#' @examples
#' bands <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
#' names(bands) <- c("Preschool", "School age", "Adult")
#' as.data.frame(bands) # Labels alongside the bounds they describe.
#' # One assignment per observation; School age is an unused category.
#' groups <- age_group(c("Adult", "Preschool", NA), by = bands)
#' groups
#' as.character(groups)
#' interval_definitions(groups)
#' droplevels(groups) # Removes School age and its defining interval
NULL

#' Construct age-group assignments from ages, dates, or category labels
#'
#' Use `age_group()` to classify ages, birth dates at reference dates, or observed
#' age intervals, or to match existing category labels to their interval
#' definitions. Both functions return an `agecraft_group` ordered factor.
#' `age_group()` dispatches on `x`. See [agecraft_group] for subsetting, relabeling, and combining assignments.
#' @name age_group
#' @aliases age_cat age.cat
#' @section Deprecated compatibility functions:
#' `age_cat()` remains exported and warns once per session. Replace it with
#' [age_group()] with interval definitions constructed by [age_interval()].
#' Its existing arguments and factor output are retained.
#'
#' `age.cat()` remains exported with its legacy arguments `.ages`, `.lower`,
#' `.upper`, `.by`, `.sep`, and `.above.char`. It emits a deprecation message
#' once per session. Use [age_group()] with [age_interval()] definitions instead.
#' Matching and default factor output are retained.
#' @section Numeric input compatibility:
#' Plain numeric negative or infinite ages are unmatched rather than rejected.
#' Construct an [age()] vector to validate values first.
#' [classify_age_scheme()] rejects present negative or nonfinite inputs.
#' @section Choosing a function:
#' Use `categorize_age(ages, by)` to classify existing age values with the
#' default matching policies. It accepts only `ages` and `by`, errors on
#' multiple matches, converts observations to definition units, and guards
#' approximate calendar conversion. Mixed schemes use their saved duration rules.
#'
#' Use `age_group(x, by, ...)` for birth dates at a reference date, existing
#' category labels, or control over overlap selection and unit conversion.
#' For measured ages with default controls, the two functions give identical
#' results. Both default to ten-unit bands, including "80 +".
#' @param ages Existing age values: a numeric or integer vector, an [age()]
#'   vector, a numeric `units` vector with a supported simple time unit,
#'   or an age interval vector. Dates are not accepted by `categorize_age()`;
#'   use `age_group()` with a named `reference_date` instead.
#' @param x A numeric or integer age vector, an `agecraft_age` vector, a numeric
#'   `units` vector, an `agecraft_interval` or bare `ivs_iv` vector of observed
#'   ranges, Date or POSIXct birth dates, or existing category labels supplied
#'   as character or factor values.
#'   Missing values are allowed. Every non-missing label must match a category
#'   defined by `by`. For `is_age_group()`, an object to identify.
#' @param by Category definitions. The default is ten-unit bands beginning at zero,
#'   with an open-ended band at 80 labeled "80 +". For age values or observed ranges, supply
#'   an `agecraft_interval`, an `agecraft_scheme`, a single positive numeric
#'   width, or at least two strictly increasing nonnegative numeric cut points.
#'   Only the final cut may be Inf. Numeric definitions inherit the observation
#'   unit and use the suffix " +". Supplied interval objects retain their labels
#'   and display symbols. Unitless definitions inherit the observation unit;
#'   unit-bearing definitions require unit-bearing ages. For character or
#'   factor labels, supply an `agecraft_interval` in chronological order or an
#'   `agecraft_scheme`. Label definitions must be present and have unique,
#'   nonblank labels, supplied by interval names or formatted bounds. For date
#'   input, supply an `agecraft_interval` or `agecraft_scheme`; numeric widths
#'   and cut points are not accepted.
#' @param ... For age values and observed ranges, classification arguments:
#'   `multiple = "error"` (or "first" or "last" in sorted interval order),
#'   `convert_units = "age_to_group"` (or "group_to_age" or "none"), and
#'   `allow_approx = FALSE`. Use [age_interval()] to customize boundaries and labels.
#'   For Date and POSIXct inputs, supply a named `reference_date` (required),
#'   and optionally `unit`, `leap_day`, and `multiple`, as described below.
#'   An `output` argument is not accepted. Label methods require empty dots.
#' @return Both functions return an `agecraft_group` ordered factor. Age and
#'   label inputs retain the length and observation names of `x` or `ages`. Date inputs
#'   return one element per recycled date pair, following
#'   [categorize_age_from_dates()]. Its levels retain unused categories
#'   and their defining intervals. `is_age_group()` returns a logical scalar;
#'   it identifies the class without fully validating metadata.
#'   Use [interval_definitions()] to retrieve one defining interval per level,
#'   including unused levels. A `units` attribute records the original observation
#'   unit when present. Original ages and full scheme provenance are not retained.
#' @details Age values and observed ranges use the classification rules of
#'   `categorize_age()`, with factor output fixed. Boundaries are
#'   left-closed and right-open; an observed range must fit entirely within a
#'   category. Missing or unmatched ages produce missing assignments. Unit
#'   conversion defaults to converting observations to definition units.
#'   `"group_to_age"` converts boundaries for comparison while retaining original
#'   definitions; `"none"` requires matching units. Approximate conversions
#'   involving months or years require `allow_approx = TRUE`, except mixed
#'   schemes, whose saved fixed-duration rules provide consent. Conversion
#'   direction can affect membership near floating-point boundaries; see [age()].
#'   Multiple matches error unless `multiple` selects the first or last match.
#'   Present unmatched ages warn by default; missing ages do not count toward
#'   that diagnostic. `agecraft.classify.unmatched` controls unmatched ages; see
#'   [agecraft_options] for session defaults.
#'
#'   Date and POSIXct methods delegate to [categorize_age_from_dates()] with
#'   factor output fixed. `reference_date` must be named and explicitly supplied;
#'   there is no current-date default. Dates recycle by scalar or equal lengths.
#'   `unit = NULL` infers the unit from `by`; unitless definitions need an explicit
#'   supported unit. A supplied unit must match the definition. Calendar rules,
#'   time zones, `leap_day = "mar1"` or `"feb28"`, overlap resolution with
#'   `multiple`, and mixed-unit scheme rules follow the date-classification
#'   engine. No unit conversion is introduced. `agecraft.missing_dates`,
#'   `agecraft.end_before_start`, and `agecraft.classify.unmatched` retain their
#'   existing effects. Use [categorize_age_from_dates()] directly when matched
#'   interval output is needed. Original dates and calculated ages are not stored.
#'
#'   Character and factor inputs match labels exactly, without parsing them as
#'   ages. Unknown labels error. Resulting levels follow the definitions, not
#'   the input factor's order. Numeric `by` is not accepted for label inputs.
#'   Original ages and full scheme provenance are not retained.
#'
#'   Existing `agecraft_group` inputs are rejected: use the original ages to
#'   reclassify, or explicitly extract labels with `as.character()` to construct
#'   assignments from known labels. Logical values, POSIXlt inputs, and tables
#'   are not accepted. Convert POSIXlt values explicitly to POSIXct first.
#' @seealso [agecraft_group] for the class and supported operations;
#'   [age_interval()] to construct definitions; [interval_definitions()] for definition access.
#' @examples
#' ages <- age(c(2, 10, 80, NA), unit = "year")
#' categorize_age(ages) # Default ten-unit bands.
#' age_group(ages)      # The same assignments.
#' categorize_age(ages, by = 5)
#'
#' # Define and inspect categories before assigning observations.
#' intervals <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
#' intervals
#' names(intervals) <- c("Preschool", "School age", "Adult")
#' as.data.frame(intervals) # Labels and bounds together.
#'
#' # Existing labels become assignments with retained interval definitions.
#' groups <- age_group(c("Adult", "Preschool", NA), by = intervals)
#' groups
#' is_age_group(groups)
#' interval_definitions(groups) # Includes the unused School age category.
#'
#' # Classify measured ages using the same definitions.
#' ages <- age(c(2, 5, 30, NA), unit = "year")
#' ages
#' age_group(ages, by = intervals) # Age 5 starts School age.
#' age_group(c(2, 5, 30), by = age_interval(by = 5, upper = 20))
#'
#' # Calculate and classify at an explicit reference date.
#' births <- as.Date(c("2020-02-29", "2000-01-01"))
#' reference <- as.Date("2025-02-28")
#' data.frame(birth_date = births, reference_date = reference)
#' age_group(births, by = intervals, reference_date = reference)
#' @export
age_group <- function(x = character(), by = age_interval(by = 10, above = " +"), ...) {
  reject_legacy_age_group(x)
  if (missing(by)) {
    return(age_group(x, by = by, ...))
  }
  if (missing(x)) {
    return(age_group(character(), by = by, ...))
  }
  UseMethod("age_group")
}

#' @noRd
#' @exportS3Method
age_group.character <- function(x, by, ...) {
  rlang::check_dots_empty()
  intervals <- if (is_age_scheme(by)) interval_definitions(by) else by
  validate_age_interval(intervals)
  labels <- age_interval_labels(intervals)
  if (
    anyNA(intervals) ||
      anyNA(labels) ||
      anyDuplicated(labels) ||
      any(!nzchar(trimws(labels))) ||
      !identical(order(intervals), seq_along(intervals))
  ) {
    age_abort("intervals must have present intervals, unique nonblank labels and chronological order")
  }
  values <- as.character(x)
  if (any(!is.na(values) & !values %in% labels)) {
    age_abort("Unknown category label")
  }
  out <- new_age_group(match(values, labels), intervals, labels)
  names(out) <- names(x)
  out
}

#' @noRd
#' @exportS3Method
age_group.factor <- function(x, by, ...) {
  age_group.character(x, by, ...)
}

#' @noRd
#' @exportS3Method
age_group.numeric <- function(x, by, ...) {
  age_group_classify(x, by, ...)
}

#' @noRd
#' @exportS3Method
age_group.Date <- function(
  x,
  by,
  ...,
  reference_date,
  unit = NULL,
  leap_day = c("mar1", "feb28"),
  multiple = c("error", "first", "last")
) {
  rlang::check_dots_empty()
  if (missing(reference_date)) {
    age_abort(
      "Supply reference_date for birth-date inputs",
      remedy = "Use age_group(birth_dates, by = definitions, reference_date = reference_dates)."
    )
  }
  categorize_age_from_dates(
    x,
    reference_date,
    by = by,
    unit = unit,
    leap_day = leap_day,
    multiple = multiple,
    output = "factor"
  )
}

#' @noRd
#' @exportS3Method
age_group.POSIXct <- function(
  x,
  by,
  ...,
  reference_date,
  unit = NULL,
  leap_day = c("mar1", "feb28"),
  multiple = c("error", "first", "last")
) {
  age_group.Date(
    x,
    by,
    ...,
    reference_date = reference_date,
    unit = unit,
    leap_day = leap_day,
    multiple = multiple
  )
}

#' @noRd
#' @exportS3Method
age_group.agecraft_age <- function(x, by, ...) {
  age_group_classify(x, by, ...)
}

#' @noRd
#' @exportS3Method
age_group.units <- function(x, by, ...) {
  age_group_classify(x, by, ...)
}

#' @noRd
#' @exportS3Method
age_group.agecraft_interval <- function(x, by, ...) {
  age_group_classify(x, by, ...)
}

#' @noRd
#' @exportS3Method
age_group.ivs_iv <- function(x, by, ...) {
  age_group_classify(x, by, ...)
}

#' @noRd
#' @exportS3Method
age_group.agecraft_group <- function(x, by, ...) {
  age_abort(
    "x already contains age-group assignments",
    remedy = paste(
      "Use the original ages to reclassify, or as.character(x)",
      "to construct assignments from existing labels."
    )
  )
}

#' @noRd
#' @exportS3Method
age_group.default <- function(x, by, ...) {
  age_abort(
    "x must contain ages, birth dates, observed age intervals, or category labels",
    remedy = paste(
      "Supply supported age vectors, Date or POSIXct birth dates,",
      "character labels or a factor."
    )
  )
}

# Keep output fixed and validate dots before delegating to the shared engine.
age_group_classify <- function(
  x,
  by,
  ...,
  multiple = c("error", "first", "last"),
  convert_units = c("age_to_group", "group_to_age", "none"),
  allow_approx = FALSE
) {
  rlang::check_dots_empty()
  age_classify_internal(
    x,
    by,
    multiple = multiple,
    convert_units = convert_units,
    allow_approx = allow_approx
  )
}

new_age_group <- function(codes, intervals, labels = age_interval_labels(intervals), units = NULL) {
  structure(
    as.integer(codes),
    levels = labels,
    intervals = intervals,
    units = units,
    class = c("agecraft_group", "ordered", "factor")
  )
}

validate_age_group <- function(x) {
  reject_legacy_age_group(x)
  g <- attr(x, "intervals", exact = TRUE)
  validate_age_interval(g)
  labels <- levels(x)
  codes <- unclass(x)
  if (
    !identical(class(x), c("agecraft_group", "ordered", "factor")) ||
      !is.integer(codes) ||
      !is.character(labels) ||
      length(labels) != length(g) ||
      anyNA(g) ||
      anyNA(labels) ||
      anyDuplicated(labels) ||
      any(!nzchar(trimws(labels))) ||
      !identical(labels, age_interval_labels(g)) ||
      !identical(order(g), seq_along(g)) ||
      any(!is.na(codes) & (codes < 1L | codes > length(labels)))
  ) {
    age_abort("Invalid age_group level-to-interval mapping")
  }
  invisible(x)
}

# Reject the pre-refactor interval representation before factor dispatch.
reject_legacy_age_group <- function(x) {
  if (inherits(x, "age_group") && inherits(x, "ivs_iv")) {
    age_abort(paste(
      "Legacy age_group interval object: rebuild it with age_interval()",
      "using the original bounds, units and names before use.",
      "age_group now represents categorical assignments."
    ))
  }
  invisible(NULL)
}

#' @rdname age_group
#' @export
is_age_group <- function(x) {
  inherits(x, "agecraft_group") && typeof(x) == "integer" && is.ordered(x) && !inherits(x, "ivs_iv")
}

#' @noRd
#' @export
`[.agecraft_group` <- function(x, i, ..., drop = FALSE) {
  validate_age_group(x)
  out <- NextMethod("[", drop = FALSE)
  attr(out, "intervals") <- attr(x, "intervals", exact = TRUE)
  attr(out, "units") <- attr(x, "units", exact = TRUE)
  if (drop) {
    out <- droplevels(out)
  }
  out
}

#' @noRd
#' @export
`[[.agecraft_group` <- function(x, ...) x[..., drop = FALSE]

#' @noRd
#' @export
droplevels.agecraft_group <- function(x, exclude = NA, ...) {
  validate_age_group(x)
  if (!identical(exclude, NA)) {
    age_abort("age_group only supports exclude = NA; missing values are not categories")
  }
  used <- seq_along(levels(x)) %in% as.integer(x)
  out <- new_age_group(
    match(as.integer(x), which(used)),
    interval_definitions(x)[used],
    levels(x)[used],
    attr(x, "units", exact = TRUE)
  )
  names(out) <- names(x)
  out
}

#' @noRd
#' @export
`levels<-.agecraft_group` <- function(x, value) {
  validate_age_group(x)
  if (
    !is.character(value) ||
      length(value) != nlevels(x) ||
      anyNA(value) ||
      anyDuplicated(value) ||
      any(!nzchar(trimws(value))) ||
      (!identical(value, levels(x)) && setequal(value, levels(x)))
  ) {
    age_abort("Use unique nonblank labels without reordering or merging categories")
  }
  g <- interval_definitions(x)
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
  gx <- interval_definitions(x)
  gy <- interval_definitions(y)
  if (
    !identical(levels(x), levels(y)) ||
      !identical(ivs::iv_start(gx), ivs::iv_start(gy)) ||
      !identical(ivs::iv_end(gx), ivs::iv_end(gy)) ||
      !identical(attr(gx, "unit"), attr(gy, "unit"))
  ) {
    age_abort("age_group definitions, labels and units must match")
  }
  if (!identical(attr(gx, "symbols"), attr(gy, "symbols"))) {
    attr(gx, "symbols") <- attr(age_interval(numeric(), numeric()), "symbols")
  }
  names(gx) <- levels(x)
  unit <- attr(x, "units", exact = TRUE)
  if (!identical(unit, attr(y, "units", exact = TRUE))) {
    unit <- NULL
  }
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
  codes <- do.call(
    c,
    lapply(xs, function(x) {
      out <- as.integer(x)
      names(out) <- names(x)
      out
    })
  )
  out <- new_age_group(codes, interval_definitions(ptype), levels(ptype), attr(ptype, "units"))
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
  out <- new_age_group(x, interval_definitions(to), levels(to), attr(to, "units"))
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
  if (!missing(e2)) {
    reject_legacy_age_group(e2)
  }
  if (is_age_group(e1) && is_age_group(e2)) {
    age_group_common(e1, e2)
  } else if (is.factor(e1) && is.factor(e2)) {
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
  unit <- attr(interval_definitions(x), "unit", exact = TRUE)
  if (is.null(unit)) {
    unit <- "unspecified"
  }
  paste0("age_group [", unit, "]")
}

#' @noRd
#' @exportS3Method vctrs::vec_ptype_abbr
vec_ptype_abbr.agecraft_group <- function(x, ...) {
  unit <- attr(interval_definitions(x), "unit", exact = TRUE)
  if (is.null(unit)) {
    unit <- "unk"
  }
  paste0("aGrp-", unit)
}

#' @noRd
#' @export
print.agecraft_group <- function(x, ...) {
  validate_age_group(x)
  unit <- attr(attr(x, "intervals", exact = TRUE), "unit", exact = TRUE)
  if (is.null(unit)) {
    unit <- "unknown"
  }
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
