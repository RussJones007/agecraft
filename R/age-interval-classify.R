# Shared age unit alignment and interval matching.

normalize_age_unit <- function(x) {
  if (is.null(x) || !length(x)) {
    return(NULL)
  }
  x <- tolower(trimws(as.character(x)[1]))
  if (x %in% c("s", "sec", "secs", "second", "seconds")) {
    return("second")
  }
  if (x %in% c("min", "mins", "minute", "minutes")) {
    return("minute")
  }
  if (x %in% c("h", "hr", "hrs", "hour", "hours")) {
    return("hour")
  }
  if (x %in% c("d", "day", "days")) {
    return("day")
  }
  if (x %in% c("wk", "wks", "week", "weeks")) {
    return("week")
  }
  if (x %in% c("mo", "mos", "month", "months")) {
    return("month")
  }
  if (x %in% c("yr", "yrs", "year", "years")) {
    return("year")
  }
  x
}

# Validate the entire expression before any unit comparison or numeric coercion.
# A supported alias denotes one simple time unit; products, powers and ratios
# must not be reduced to their first numerator or their net dimension.
validate_age_unit <- function(unit) {
  if (!is.character(unit) || length(unit) != 1L || is.na(unit)) {
    age_abort("unit must be one time-unit string identifying a supported simple time unit")
  }
  normalized <- normalize_age_unit(unit)
  if (!normalized %in% c("second", "minute", "hour", "day", "week", "month", "year")) {
    age_abort(
      "Unsupported age unit '",
      unit,
      "': an age must have a supported simple time unit ",
      "(second, minute, hour, day, week, month, or year)"
    )
  }
  normalized
}

age_units_unit <- function(x) {
  # deparse_unit() preserves the full symbolic expression, including powers and
  # denominators. The allowlist also excludes compound expressions whose net
  # dimension happens to be time (e.g. second^2 / minute).
  validate_age_unit(units::deparse_unit(x))
}

age_observation_unit <- function(age) {
  if (inherits(age, "units")) {
    return(age_units_unit(age))
  }
  if (is_age_interval(age) || is_age(age)) {
    unit <- get_unit(age)
    return(if (is.null(unit)) NULL else validate_age_unit(unit))
  }
  units_attr <- attr(age, "units")
  if (is.null(units_attr)) {
    return(NULL)
  }
  # Retain support for explicit unit attributes, validating the whole expression.
  validate_age_unit(as.character(units_attr, neg_power = TRUE, prod_sep = " "))
}

age_convert_values <- function(values, from_unit, to_unit) {
  from_unit <- normalize_age_unit(from_unit)
  to_unit <- normalize_age_unit(to_unit)
  if (identical(from_unit, to_unit)) {
    return(as.numeric(values))
  }
  supported <- c("second", "minute", "hour", "day", "week", "month", "year")
  if (length(values) > 1L && from_unit %in% supported && to_unit %in% supported) {
    # Keep the dependency's scale and multiply in the same operand order as
    # UDUNITS. No fixed calendar lengths or persistent conversion cache.
    probe <- units::set_units(c(0, 1), from_unit, mode = "standard")
    probe <- as.numeric(units::set_units(probe, to_unit, mode = "standard"))
    if (isTRUE(probe[1L] == 0) && is.finite(probe[2L]) && probe[2L] > 0) {
      return(probe[2L] * as.numeric(values))
    }
  }
  x <- units::set_units(as.numeric(values), from_unit, mode = "standard")
  x <- units::set_units(x, to_unit, mode = "standard")
  as.numeric(x)
}

age_conversion_is_approximate <- function(from_unit, to_unit) {
  fine <- c("second", "minute", "hour", "day", "week")
  coarse <- c("month", "year")
  (from_unit %in% fine && to_unit %in% coarse) ||
    (from_unit %in% coarse && to_unit %in% fine) ||
    (from_unit %in% coarse && to_unit %in% coarse && from_unit != to_unit)
}

age_align_units <- function(
  age,
  intervals,
  convert_units = c("age_to_group", "group_to_age", "none"),
  allow_approx = FALSE,
  conversion_rules = NULL
) {
  convert_units <- match.arg(convert_units)
  age_unit <- age_observation_unit(age)
  group_unit <- normalize_age_unit(get_unit(intervals))

  if (is.null(age_unit) && is.null(group_unit)) {
    return(list(age = age, intervals = intervals))
  }
  if (is.null(group_unit)) {
    attr(intervals, "unit") <- age_unit
    return(list(age = age, intervals = intervals))
  }
  if (is.null(age_unit) || is.null(group_unit)) {
    age_abort(
      'Age and intervals units are not compatible: one has units and the other does not',
      class = "agecraft_error_unit_conversion",
      remedy = "Assign known observation units with age(x, unit = ...) before classifying."
    )
  }
  if (identical(age_unit, group_unit)) {
    return(list(age = age, intervals = intervals))
  }

  if (convert_units == "none") {
    age_abort(
      'Age and intervals units are not compatible',
      class = "agecraft_error_unit_conversion",
      problem = paste0("Age unit: ", age_unit, "; interval unit: ", group_unit, "."),
      remedy = "Convert explicitly or select a convert_units direction."
    )
  }

  from_unit <- if (convert_units == "age_to_group") age_unit else group_unit
  to_unit <- if (convert_units == "age_to_group") group_unit else age_unit
  if (!is.null(conversion_rules)) {
    return(mixed_scheme_align(age, intervals, age_unit, group_unit, convert_units, conversion_rules))
  }
  if (age_conversion_is_approximate(from_unit, to_unit) && !isTRUE(allow_approx)) {
    age_abort(
      paste(
        "Age unit conversion is approximate. Calendar month and year coordinates",
        "cannot generally be converted exactly without the original dates.",
        "Use age_group(..., allow_approx = TRUE) for numerical unit conversion."
      ),
      class = "agecraft_error_unit_conversion",
      remedy = "For exact calendar ages, calculate from the original dates in the target unit."
    )
  }

  if (convert_units == "age_to_group") {
    if (is_age_interval(age) || inherits(age, "ivs_iv")) {
      age <- ivs::iv(
        start = age_convert_values(ivs::iv_start(age), age_unit, group_unit),
        end = age_convert_values(ivs::iv_end(age), age_unit, group_unit)
      )
    } else if (is_age(age)) {
      age <- as_age(age, unit = group_unit, allow_approx = allow_approx)
    } else {
      if (!is.null(attr(age, "units"))) {
        age <- units::set_units(age, group_unit, mode = "standard")
      }
    }
  } else {
    haystack <- ivs::iv(
      start = age_convert_values(ivs::iv_start(intervals), group_unit, age_unit),
      end = age_convert_values(ivs::iv_end(intervals), group_unit, age_unit)
    )
  }

  list(
    age = age,
    intervals = intervals,
    haystack = if (convert_units == "group_to_age") haystack else intervals
  )
}

# convert iv locate output to an ordered factor aligned to input needle order.
age_match_indices <- function(locations, n_needles, multiple = c("error", "first", "last")) {
  multiple <- match.arg(multiple)

  if (anyDuplicated(locations$needles)) {
    if (multiple == "error") {
      count <- length(unique(locations$needles[duplicated(locations$needles)]))
      age_abort(
        paste0(count, " age observation(s) match more than one group in the intervals argument"),
        class = "agecraft_multiple_match_error",
        count = count,
        problem = age_problem_values(unique(locations$needles[duplicated(locations$needles)])),
        remedy = 'Use age_group(..., multiple = "first") or "last", or classify_age_scheme() for all memberships.'
      )
    }

    locations <- locations[order(locations$needles, locations$haystack), , drop = FALSE]
    if (multiple == "first") {
      locations <- locations[!duplicated(locations$needles), , drop = FALSE]
    } else {
      locations <- locations[!duplicated(locations$needles, fromLast = TRUE), , drop = FALSE]
    }
  }

  idx <- rep.int(NA_integer_, n_needles)
  idx[locations$needles] <- locations$haystack
  idx
}

# Classification labels are separate from the interval's character rendering.
age_interval_labels <- function(x) {
  labels <- as.character(x)
  supplied <- names(x)
  if (!is.null(supplied)) {
    use <- !is.na(supplied) & nzchar(trimws(supplied)) & !is.na(labels)
    labels[use] <- supplied[use]
  }
  # Repeated observations of the same interval can share a label, but different
  # categories must never collapse silently into a single factor level.
  present <- !is.na(labels)
  definitions <- unique(data.frame(
    start = ivs::iv_start(x)[present],
    end = ivs::iv_end(x)[present],
    label = labels[present]
  ))
  if (anyDuplicated(definitions$label)) {
    age_abort("Distinct age intervals must have unique factor labels")
  }
  labels
}

# Shared matching path for single assignment and all-membership output.
age_interval_locations <- function(ages, intervals, domain = NULL) {
  starts <- ivs::iv_start(intervals)
  ends <- ivs::iv_end(intervals)
  numeric_disjoint <- !inherits(ages, "ivs_iv") &&
    length(starts) > 0L &&
    !anyNA(starts) &&
    !anyNA(ends) &&
    !age_interval_has_overlaps(intervals)
  locations <- if (numeric_disjoint) {
    # A point can match at most one disjoint interval. Search sorted starts,
    # check exclusive ends (including gaps), then restore original group indices.
    ordering <- order(starts)
    values <- as.numeric(ages)
    index <- findInterval(values, starts[ordering])
    index[index == 0L] <- NA_integer_
    index[which(!is.na(index) & values >= ends[ordering][index])] <- NA_integer_
    data.frame(needles = seq_along(values), haystack = as.integer(ordering[index]))
  } else if (inherits(ages, "ivs_iv")) {
    ivs::iv_locate_overlaps(
      ivs::iv(ivs::iv_start(ages), ivs::iv_end(ages)),
      ivs::iv(ivs::iv_start(intervals), ivs::iv_end(intervals)),
      type = "within"
    )
  } else {
    ivs::iv_locate_between(as.numeric(ages), intervals)
  }
  age_check_unmatched(ages, locations, intervals, domain)
  locations
}

# Single-assignment search avoids membership tables for disjoint definitions.
# Check current bounds on every call; no scheme-validity cache is trusted.
# NULL delegates overlaps, interval observations and diagnostics to ivs/R.
age_disjoint_indices <- function(ages, intervals) {
  if (inherits(ages, "ivs_iv")) {
    return(NULL)
  }
  starts <- ivs::iv_start(intervals)
  ends <- ivs::iv_end(intervals)
  if (
    !length(starts) ||
      anyNA(starts) ||
      anyNA(ends) ||
      is.unsorted(starts) ||
      age_interval_has_overlaps(intervals)
  ) {
    return(NULL)
  }
  policy <- get_option("agecraft.classify.unmatched", "warn", c("allow", "warn", "error"))
  age_classify_cpp(as.numeric(ages), starts, ends, policy == "allow")
}

# Express an explicit scheme domain in the same coordinates used for matching.
# NULL leaves enclosing-span inference to the shared diagnostic helper.
age_classification_domain <- function(scheme, ages, convert_units) {
  if (is.null(scheme) || is.null(scheme$domain)) {
    return(NULL)
  }
  domain <- scheme$domain
  if (convert_units == "group_to_age") {
    if (is_mixed_age_scheme(scheme)) {
      domain <- mixed_scheme_convert(
        domain,
        get_unit(scheme$intervals),
        age_observation_unit(ages),
        scheme$conversion_rules
      )
    } else {
      domain <- age_convert_values(domain, get_unit(scheme$intervals), age_observation_unit(ages))
    }
  }
  domain
}

# Shared single-assignment engine; public interfaces choose their controls.
age_classify_internal <- function(
  ages,
  by,
  multiple = c("error", "first", "last"),
  convert_units = c("age_to_group", "group_to_age", "none"),
  allow_approx = FALSE,
  output = c("factor", "interval")
) {
  output <- match.arg(output)
  multiple <- match.arg(multiple)
  convert_units <- match.arg(convert_units)
  if (inherits(ages, "Date") || inherits(ages, "POSIXt") || !(is.numeric(ages) || inherits(ages, "ivs_iv"))) {
    age_abort("ages must be numeric or an interval vector")
  }
  if (!is.logical(allow_approx) || length(allow_approx) != 1L || is.na(allow_approx)) {
    age_abort("allow_approx must be TRUE or FALSE")
  }
  scheme <- if (is_age_scheme(by)) by else NULL
  if (!is.null(scheme)) {
    by <- interval_definitions(scheme)
  }
  if (is_age_interval(by)) {
    groups <- sort(interval_definitions(by))
  } else {
    if (!is.numeric(by) || is.object(by)) {
      age_abort("by must be a positive width, numeric cut points, an age_interval, or an age_scheme")
    }
    groups <- age_interval(by = by, unit = age_observation_unit(ages), above = " +")
  }
  rules <- if (is_mixed_age_scheme(scheme)) scheme$conversion_rules else NULL
  aligned <- age_align_units(ages, groups, convert_units, allow_approx, conversion_rules = rules)
  haystack <- aligned$haystack %||% groups
  domain <- age_classification_domain(scheme, ages, convert_units)
  idx <- age_disjoint_indices(aligned$age, haystack)
  if (is.null(idx)) {
    locations <- age_interval_locations(aligned$age, haystack, domain)
    idx <- age_match_indices(locations, length(ages), multiple)
  }
  if (output == "interval") {
    return(aligned$intervals[idx])
  }
  labels <- age_interval_labels(groups)
  # Resolve duplicate labels at definition size, retaining legacy factor
  # collapsing and missing-level behavior without observation-sized strings.
  prototype <- factor(seq_along(groups), levels = seq_along(groups), labels = labels, ordered = TRUE)
  definitions <- aligned$intervals[match(levels(prototype), labels)]
  validated <- age_group(character(), definitions)
  codes <- as.integer(prototype)
  if (!identical(codes, seq_along(groups))) {
    idx <- codes[idx]
  }
  ret <- new_age_group(idx, definitions, levels(validated))
  names(ret) <- names(ages)
  unit <- age_observation_unit(ages)
  if (!is.null(unit)) {
    attr(ret, "units") <- unit
  }
  ret
}
