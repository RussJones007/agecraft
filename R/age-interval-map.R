#' Map age intervals for exact aggregation
#'
#' Determine whether existing age intervals can be combined to reproduce each
#' requested target interval exactly, without splitting source intervals or
#' counting any age twice. Use this when only grouped data are available, rather
#' than individual ages that can be classified with [categorize_age()].
#'
#' @param source,target Interval definitions: numeric cut-point vectors,
#'   character completed-age labels, age_interval vectors, age_group objects
#'   or age_scheme objects. Numeric vectors specify consecutive boundaries,
#'   not a band width; use `Inf` explicitly for an open-ended last band.
#'   Empty numeric or character vectors and empty interval definitions are
#'   accepted. Missing definitions are not allowed. For age groups, use all
#'   level definitions, including unused levels.
#' @param unit A single supported time-unit string or `NULL`. Specify a unit
#'   to fill unspecified units on either side. It must agree with any existing
#'   units. With `NULL`, both inputs must have matching units or both be
#'   unspecified. No unit conversion is performed.
#'
#' @return A list with three components: `source` and `target`, normalized
#'   age_interval vectors in their original definition order, and `mapping`,
#'   a data frame with one row per target in its original order. Columns are:
#'   - `target_index`: the target's one-based position.
#'   - `target_label`: its supplied name or formatted interval label.
#'   - `source_indices`: integer list column of contributors to a unique
#'     exact mapping; empty for ambiguous or nonderivable targets.
#'   - `contained_indices`: integer list column of all source intervals
#'     entirely within the target.
#'   - `partial_indices`: integer list column of overlapping source intervals
#'     not entirely within the target.
#'   - `exact_match_indices`: integer list column of source intervals with
#'     identical bounds to the target.
#'   - `uncovered`: list column of age_interval vectors describing portions
#'     not covered by the union of contained source intervals.
#'   - `complete`: whether that union covers the entire target.
#'   - `overlaps`: whether any contained source intervals overlap.
#'   - `exact_derivable`: whether at least one exact mapping exists.
#'   - `status`: `"unique"`, `"ambiguous"` (multiple valid mappings), or
#'     `"not_derivable"` (no valid mapping).
#'
#'   All source indices are one-based positions in the returned source vector,
#'   in original definition order. Empty targets return a zero-row mapping.
#'   Original schemes should be retained separately for their provenance.
#'
#' @details All intervals are left-closed and right-open. A valid mapping uses
#'   only whole source intervals that jointly cover the target with no gaps or
#'   overlap. Complete coverage alone does not establish exact derivability:
#'   overlapping candidates may cover the target without any valid combination.
#'   Conversely, unused overlapping candidates do not invalidate an otherwise
#'   unique mapping. Duplicate source definitions are distinct choices.
#'   Ambiguous mappings are reported without selecting contributors, even if
#'   one candidate is a direct match.
#'
#'   Each target is assessed independently, including overlapping targets.
#'   Only the intervals themselves are mapped, not associated values. Check
#'   that values have compatible definitions, dates and additive semantics
#'   before summing them; overlapping target categories cannot be treated as
#'   a disjoint partition. No interpolation, proportional allocation, or
#'   calendar-unit approximation is performed. Fractional boundaries are
#'   compared as stored, without rounding or tolerance.
#'
#'   Mixed-unit schemes supply their stored day intervals. Mapping does not
#'   convert source bands or compare saved conversion policies. Exact agreement
#'   in days does not establish policy compatibility; retain the schemes and
#'   assess that separately before aggregating associated values.
#'
#' @seealso [compare_age_intervals()] for pairwise relationships and coverage,
#'   [age_interval()] for constructing definitions, and [has_overlaps()] for
#'   checking whether target categories overlap.
#' @examples
#' # Can five-year population bands supply these disease-reporting bands?
#' source_bands <- as_age_interval(c("0-4", "5-9", "10-14", "15-19"), unit = "year")
#' target_bands <- as_age_interval(c("0-9", "10-17"), unit = "year")
#' source_bands
#' target_bands
#' result <- map_age_intervals(source_bands, target_bands)
#' result$mapping[, c("target_label", "source_indices", "status")]
#' # The second target would require splitting a source band.
#' result$mapping$uncovered[[2]]
#'
#' # An existing aggregate and its constituent categories are alternatives.
#' map_age_intervals(c("0-4", "5-9", "0-9"), "0-9", unit = "year")$mapping
#' @export
map_age_intervals <- function(source, target, unit = NULL) {
  if (!is.null(unit)) {
    unit <- validate_age_unit(unit)
  }
  source <- mapping_intervals(source, unit, "source")
  target <- mapping_intervals(target, unit, "target")
  age_interval_common_unit(source, target)

  ns <- length(source)
  nt <- length(target)
  ss <- ivs::iv_start(source)
  se <- ivs::iv_end(source)
  ts <- ivs::iv_start(target)
  te <- ivs::iv_end(target)
  # Use bare ivs coordinates for set operations; reconstruct age metadata
  # on uncovered regions, without transferring old category names.
  source_iv <- ivs::iv(ss, se)
  target_iv <- ivs::iv(ts, te)
  candidates <- vector("list", nt)
  if (ns && nt) {
    locations <- ivs::iv_locate_overlaps(target_iv, source_iv, no_match = "drop")
    candidates <- split(locations$haystack, factor(locations$needles, levels = seq_len(nt)))
  }
  labels <- as.character(target)
  supplied <- names(target)
  if (!is.null(supplied)) {
    use <- !is.na(supplied) & nzchar(trimws(supplied))
    labels[use] <- supplied[use]
  }
  mapping <- data.frame(target_index = seq_len(nt), target_label = labels, stringsAsFactors = FALSE)
  for (column in c("source_indices", "contained_indices", "partial_indices", "exact_match_indices")) {
    mapping[[column]] <- vector("list", nt)
  }
  mapping$uncovered <- vector("list", nt)
  mapping$complete <- logical(nt)
  mapping$overlaps <- logical(nt)
  mapping$exact_derivable <- logical(nt)
  mapping$status <- rep("not_derivable", nt)

  for (i in seq_len(nt)) {
    candidate <- sort(as.integer(candidates[[i]]))
    within <- ss[candidate] >= ts[i] & se[candidate] <= te[i]
    contained <- candidate[within]
    mapping$contained_indices[[i]] <- contained
    mapping$partial_indices[[i]] <- candidate[!within]
    mapping$exact_match_indices[[i]] <-
      contained[ss[contained] == ts[i] & se[contained] == te[i]]
    gap <- ivs::iv_set_difference(target_iv[i], source_iv[contained])
    mapping$uncovered[[i]] <- new_age_interval(
      ivs::iv_start(gap),
      ivs::iv_end(gap),
      get_symbols(target),
      get_unit(target)
    )
    complete <- length(gap) == 0L
    overlaps <- age_interval_has_overlaps(source_iv[contained])
    mapping$complete[i] <- complete
    mapping$overlaps[i] <- overlaps
    mapping$source_indices[[i]] <- integer()
    if (!complete) {
      next
    }
    if (!overlaps) {
      mapping$source_indices[[i]] <- contained
      mapping$status[i] <- "unique"
    } else {
      path <- mapping_boundary_path(ss[contained], se[contained], ts[i], te[i])
      if (path$count == 1L) {
        mapping$source_indices[[i]] <- sort(contained[path$indices])
        mapping$status[i] <- "unique"
      } else if (path$count == 2L) {
        mapping$status[i] <- "ambiguous"
      }
    }
    mapping$exact_derivable[i] <- mapping$status[i] != "not_derivable"
  }
  list(source = source, target = target, mapping = mapping)
}

# Normalization is deliberately narrower than general numeric coercion: age
# observations, dates and units vectors must not be mistaken for cut points.
mapping_intervals <- function(x, unit, arg) {
  if (is_age_interval(x) || is_age_group(x) || is_age_scheme(x)) {
    intervals <- interval_definitions(x)
  } else if (!is.object(x) && is.null(dim(x)) && (is.character(x) || typeof(x) %in% c("integer", "double"))) {
    if (anyNA(x)) {
      age_abort(
        "Interval definitions must not be missing",
        arg = arg,
        problem = age_problem_values(which(is.na(x)))
      )
    }
    intervals <- as_age_interval(x)
    # Character coercion does not retain input names. Numeric names identify
    # cut points, not intervals, and cannot label the consecutive pairs.
    if (is.character(x) && !is.null(names(x))) names(intervals) <- names(x)
  } else {
    age_abort("Supply numeric cut points, character labels, age_interval, age_group or age_scheme", arg = arg)
  }
  missing <- is.na(ivs::iv_start(intervals))
  if (any(missing)) {
    age_abort(
      "Interval definitions must not be missing",
      arg = arg,
      problem = age_problem_values(which(missing))
    )
  }
  existing <- get_unit(intervals)
  if (!is.null(existing)) {
    existing <- validate_age_unit(existing)
  }
  if (!is.null(unit)) {
    if (!is.null(existing) && !identical(existing, unit)) {
      age_abort(
        "Specified unit conflicts with interval units",
        arg = arg,
        class = "agecraft_error_unit_conversion"
      )
    }
    if (is.null(existing)) intervals <- as_age_interval(intervals, unit = unit)
  }
  intervals
}

# A chain of adjacent intervals is a path through ordered boundary vertices.
# Count distinct paths (including parallel duplicate edges), saturating at two.
# Only a unique path needs a predecessor; ambiguous paths are never selected.
mapping_boundary_path <- function(starts, ends, lower, upper) {
  vertices <- sort(unique(c(lower, starts, ends, upper)))
  from <- match(starts, vertices)
  to <- match(ends, vertices)
  edges <- split(seq_along(from), factor(from, levels = seq_along(vertices)))
  counts <- predecessor <- integer(length(vertices))
  counts[1L] <- 1L
  for (v in seq_along(vertices)) {
    if (!counts[v]) {
      next
    }
    for (edge in edges[[v]]) {
      next_v <- to[edge]
      counts[next_v] <- min(2L, counts[next_v] + counts[v])
      if (counts[next_v] == 1L) predecessor[next_v] <- edge
    }
  }
  n <- length(vertices)
  indices <- integer()
  if (counts[n] == 1L) {
    indices <- integer(length(starts))
    k <- 0L
    v <- n
    while (v != 1L) {
      edge <- predecessor[v]
      k <- k + 1L
      indices[k] <- edge
      v <- from[edge]
    }
    indices <- indices[seq_len(k)]
  }
  list(count = counts[n], indices = indices)
}
