# Compare sorted coordinates exactly for overlap; retain ivs for domain gaps.
age_scheme_coverage <- function(groups, domain) {
  interval_scheme_coverage(groups, domain, age_interval_has_overlaps)
}

# The caller validates coordinates and supplies its specialized overlap worker.
# ivs span/set operations retain endpoint types, including Date.
interval_scheme_coverage <- function(groups, domain, overlap_worker) {
  starts <- ivs::iv_start(groups)
  ends <- ivs::iv_end(groups)
  bare <- ivs::iv(starts, ends)
  overlaps <- overlap_worker(groups)
  inferred <- is.null(domain)
  if (inferred) {
    span <- ivs::iv_span(bare)
    domain <- c(ivs::iv_start(span), ivs::iv_end(span))
  }
  gaps <- ivs::iv_set_difference(ivs::iv(domain[1], domain[2]), bare)
  list(overlaps = overlaps, gaps = gaps,
       covered = length(gaps) == 0L, domain = domain, domain_inferred = inferred)
}

age_scheme_check_warning_flag <- function(value, name) {
  if (!is.logical(value) || length(value) != 1L || is.na(value)) {
    age_abort(name, " must be TRUE or FALSE")
  }
}

# Diagnostics belong to construction/edits, never to routine validation.
age_scheme_warn <- function(x, coverage, previous = NULL, previous_coverage = NULL) {
  overlap_enabled <- !identical(attr(x, "warn_overlap", exact = TRUE), FALSE)
  incomplete_enabled <- !identical(attr(x, "warn_incomplete", exact = TRUE), FALSE)
  changed_intervals <- is.null(previous) ||
    !identical(ivs::iv_start(x$intervals), ivs::iv_start(previous$intervals)) ||
    !identical(ivs::iv_end(x$intervals), ivs::iv_end(previous$intervals))
  if (overlap_enabled && coverage$overlaps && changed_intervals) {
    age_warn(paste0("Scheme intervals overlap; categories are not mutually exclusive. ",
                       "Use warn_overlap = FALSE for intentional overlap."),
                class = "agecraft_overlap_warning")
  }
  if (!is.null(previous) && is.null(previous_coverage)) {
    previous_coverage <- interval_scheme_assess(previous)
  }
  changed_gaps <- is.null(previous) || is.null(previous$domain) ||
    !identical(coverage$gaps, previous_coverage$gaps)
  if (incomplete_enabled && !coverage$domain_inferred && !coverage$covered && changed_gaps) {
    gaps <- paste0("[", ivs::iv_start(coverage$gaps), ", ",
                   ivs::iv_end(coverage$gaps), ")")
    age_warn(paste0("Scheme does not completely cover its explicit domain. Uncovered: ",
                       paste(utils::head(gaps, 5L), collapse = ", "),
                       if (length(gaps) > 5L) paste0("; ", length(gaps) - 5L, " more"),
                       ". Use warn_incomplete = FALSE for intentional gaps."),
                class = "agecraft_incomplete_warning")
  }
}
