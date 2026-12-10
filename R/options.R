# Read session defaults without modifying the caller's options.
get_option <- function(name, default, choices = NULL) {
  value <- getOption(name, default)
  valid <- if (is.null(choices)) {
    is.logical(value) && length(value) == 1L && !is.na(value)
  } else {
    is.character(value) && length(value) == 1L && !is.na(value) &&
      value %in% choices
  }
  if (!valid) {
    expected <- if (is.null(choices)) "TRUE or FALSE" else
      paste(sprintf('"%s"', choices), collapse = ", ")
    stop("Option `", name, "` must be ", expected, ".", call. = FALSE)
  }
  value
}

# Mask once before calendar or elapsed calculation, including automatic units.
age_end_before_start <- function(start, end) {
  policy <- get_option("agecraft.end_before_start", "warn", c("warn", "error"))
  reversed <- !is.na(start) & !is.na(end) & end < start
  count <- sum(reversed)
  if (count) {
    text <- if (policy == "error") {
      "end must not precede start when calculating age"
    } else {
      sprintf(ngettext(count,
                       "Produced NA for %d entry where `end` occurs before `start`.",
                       "Produced NA for %d entries where `end` occurs before `start`."), count)
    }
    if (policy == "error") stop(text, call. = FALSE)
    warning(text, call. = FALSE)
    end[reversed] <- NA
  }
  end
}

# Count observations rather than membership rows; missing input is not unmatched.
age_check_unmatched <- function(ages, locations, intervals, domain = NULL) {
  policy <- get_option("agecraft.classify.unmatched", "warn",
                       c("allow", "warn", "error"))
  if (policy == "allow") return(invisible(NULL))
  missing <- if (inherits(ages, "ivs_iv")) {
    is.na(ivs::iv_start(ages)) | is.na(ivs::iv_end(ages))
  } else {
    is.na(as.numeric(ages))
  }
  matched <- locations$needles[!is.na(locations$haystack)]
  unmatched <- setdiff(which(!missing), matched)
  count <- length(unmatched)
  if (count) {
    if (is.null(domain)) {
      starts <- ivs::iv_start(intervals)
      ends <- ivs::iv_end(intervals)
      present <- !is.na(starts) & !is.na(ends)
      if (any(present)) domain <- c(min(starts[present]), max(ends[present]))
    }
    interval_input <- inherits(ages, "ivs_iv")
    outside <- if (is.null(domain)) rep(FALSE, count) else if (interval_input) {
      ivs::iv_start(ages)[unmatched] < domain[1] |
        ivs::iv_end(ages)[unmatched] > domain[2]
    } else {
      values <- as.numeric(ages)[unmatched]
      values < domain[1] | values >= domain[2]
    }
    counts <- c(outside_domain = sum(outside),
                within_domain = if (is.null(domain)) 0L else sum(!outside),
                no_domain = if (is.null(domain)) count else 0L)
    detail <- if (is.null(domain)) {
      "No effective domain is available from the empty or missing definitions."
    } else {
      paste0(counts[["outside_domain"]], " outside the domain; ",
             counts[["within_domain"]], if (interval_input)
               " within the domain without a single containing category." else
               " within the domain in coverage gaps.")
    }
    text <- sprintf(ngettext(count,
                             "%d non-missing age observation has no matching category.",
                             "%d non-missing age observations have no matching category."), count)
    text <- paste(text, detail)
    if (policy == "error") rlang::abort(text, class = "agecraft_unmatched_error", counts = counts)
    rlang::warn(text, class = "agecraft_unmatched_warning", counts = counts)
  }
  invisible(NULL)
}
