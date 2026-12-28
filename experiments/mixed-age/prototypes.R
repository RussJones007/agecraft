# Source from repository root after devtools::load_all(). Experimental only.
unit_dictionary <- c("second", "minute", "hour", "day", "week", "month", "year")
fixed_seconds <- c(1, 60, 3600, 86400, 604800)

unit_codes <- function(unit, size) {
  # Validate the supplied label before zero-size recycling discards it.
  if (size == 0L && anyNA(match(unit, unit_dictionary))) {
    stop("Invalid or missing unit; use one of seven canonical units")
  }
  unit <- vctrs::vec_recycle(unit, size)
  codes <- match(unit, unit_dictionary)
  if (anyNA(codes)) {
    stop("Invalid or missing unit; use one of seven canonical units")
  }
  codes
}
validate_values <- function(value) {
  if (!is.numeric(value) || any(!is.na(value) & (!is.finite(value) | value < 0))) {
    stop("Ages must be numeric, nonnegative and finite or missing")
  }
  as.double(value)
}
encode_codes <- function(codes, storage) {
  switch(
    storage,
    raw = as.raw(codes),
    integer = as.integer(codes),
    double = as.double(codes),
    character = unit_dictionary[codes],
    factor = factor(codes, levels = seq_along(unit_dictionary)),
    stop("Unknown storage")
  )
}
decode_codes <- function(codes) {
  if (is.character(codes)) match(codes, unit_dictionary) else as.integer(codes)
}

# A: plain numeric payload; all supported operations must synchronize attributes.
new_attr_age <- function(value, codes, storage = "raw") {
  structure(value, codes = encode_codes(codes, storage), storage = storage, class = "agecraft_mixed_attr")
}
attr_age <- function(value = double(), unit = "year", storage = "raw") {
  value <- validate_values(value)
  new_attr_age(value, unit_codes(unit, length(value)), storage)
}
`[.agecraft_mixed_attr` <- function(x, i, ...) {
  if (missing(i)) {
    return(x)
  }
  # Missing/out-of-range subscripts get a valid placeholder unit for missing ages.
  codes <- mixed_codes(x)[i]
  codes[is.na(codes)] <- 7L
  new_attr_age(mixed_values(x)[i], codes, attr(x, "storage"))
}
`[<-.agecraft_mixed_attr` <- function(x, i, value) {
  if (!inherits(value, "agecraft_mixed_attr")) {
    stop("Explicit mixed replacement required")
  }
  if (anyNA(i) || any(i > length(x))) {
    stop("Extension and missing assignment indices unsupported")
  }
  values <- mixed_values(x)
  codes <- mixed_codes(x)
  size <- length(values[i])
  values[i] <- vctrs::vec_recycle(mixed_values(value), size)
  codes[i] <- vctrs::vec_recycle(mixed_codes(value), size)
  new_attr_age(values, codes, attr(x, "storage"))
}
c.agecraft_mixed_attr <- function(..., recursive = FALSE) {
  xs <- list(...)
  if (!all(vapply(xs, inherits, logical(1), "agecraft_mixed_attr"))) {
    stop("Explicit mixed concatenation required")
  }
  new_attr_age(
    unlist(lapply(xs, mixed_values), use.names = FALSE),
    unlist(lapply(xs, mixed_codes), use.names = FALSE),
    attr(xs[[1]], "storage")
  )
}
Ops.agecraft_mixed_attr <- function(e1, e2) stop("Use explicit mixed_compare()")

# B: raw supported by new_rcrd; 0 is reserved for missing-unit restoration.
new_record_age <- function(value, codes, storage = "raw") {
  vctrs::new_rcrd(
    list(value = value, code = encode_codes(codes, storage)),
    class = if (storage == "raw") "agecraft_mixed_raw" else "agecraft_mixed_int"
  )
}
record_age <- function(value = double(), unit = "year", storage = "raw") {
  if (!storage %in% c("raw", "integer")) {
    stop("Record storage must be raw or integer")
  }
  value <- validate_values(value)
  new_record_age(value, unit_codes(unit, length(value)), storage)
}
format.agecraft_mixed_raw <- function(x, ...) paste(mixed_values(x), unit_dictionary[mixed_codes(x)])
format.agecraft_mixed_int <- format.agecraft_mixed_raw
vec_ptype_abbr.agecraft_mixed_raw <- function(x, ...) "mix_raw"
vec_ptype_abbr.agecraft_mixed_int <- function(x, ...) "mix_int"
vec_proxy_compare.agecraft_mixed_raw <- function(x, ...) stop("Calendar ordering requires explicit context")
vec_proxy_compare.agecraft_mixed_int <- vec_proxy_compare.agecraft_mixed_raw
# Present-value equality is reporting identity, not duration equality.
# Missing values collapse for vctrs missingness; original codes remain stored.
vec_proxy_equal.agecraft_mixed_raw <- function(x, ...) {
  data.frame(value = mixed_values(x), code = ifelse(is.na(mixed_values(x)), NA, mixed_codes(x)))
}
vec_proxy_equal.agecraft_mixed_int <- vec_proxy_equal.agecraft_mixed_raw

# C: scalar for homogeneous, RLE only if its payload is smaller than raw.
adaptive_age <- function(value = double(), unit = "year") {
  value <- validate_values(value)
  codes <- unit_codes(unit, length(value))
  runs <- rle(codes)
  mode <- if (length(runs$values) <= 1L) {
    "scalar"
  } else if (length(runs$values) * 8 < length(codes)) {
    "rle"
  } else {
    "raw"
  }
  compact <- switch(mode, scalar = if (length(codes)) codes[1] else 7L, rle = runs, raw = as.raw(codes))
  structure(value, codes = compact, mode = mode, class = "agecraft_mixed_adaptive")
}
`[.agecraft_mixed_adaptive` <- function(x, i, ...) {
  if (missing(i)) {
    return(x)
  }
  codes <- mixed_codes(x)[i]
  codes[is.na(codes)] <- 7L
  adaptive_age(mixed_values(x)[i], unit_dictionary[codes])
}
mixed_values <- function(x) {
  if (inherits(x, "vctrs_rcrd")) {
    return(vctrs::field(x, "value"))
  }
  attributes(x) <- NULL
  x
}
mixed_codes <- function(x) {
  if (inherits(x, "vctrs_rcrd")) {
    codes <- decode_codes(vctrs::field(x, "code"))
    codes[codes == 0L | is.na(codes)] <- 7L
    return(codes)
  }
  codes <- attr(x, "codes")
  if (inherits(x, "agecraft_mixed_adaptive")) {
    return(switch(
      attr(x, "mode"),
      scalar = rep.int(as.integer(codes), length(x)),
      rle = inverse.rle(codes),
      raw = as.integer(codes)
    ))
  }
  decode_codes(codes)
}
mixed_columns <- function(x) data.frame(value = mixed_values(x), unit = unit_dictionary[mixed_codes(x)])
from_columns <- function(x, constructor = record_age) constructor(x$value, x$unit)
normalize_mixed <- function(x, unit, allow_approx = FALSE) {
  values <- mixed_values(x)
  codes <- mixed_codes(x)
  out <- values
  for (code in unique(codes)) {
    take <- which(codes == code)
    out[take] <- as.numeric(agecraft::as_age(
      agecraft::age(values[take], unit_dictionary[code]),
      unit,
      allow_approx = allow_approx
    ))
  }
  agecraft::age(out, unit)
}
# Semantic comparison is deliberately separate from record identity.
mixed_compare <- function(x, y, allow_approx = FALSE) {
  xy <- vctrs::vec_recycle_common(
    x = mixed_values(x),
    y = mixed_values(y),
    u = mixed_codes(x),
    v = mixed_codes(y)
  )
  out <- rep(NA_integer_, length(xy$x))
  present <- !is.na(xy$x) & !is.na(xy$y)
  same <- xy$u == xy$v
  fixed <- xy$u <= 5 & xy$v <= 5
  safe <- present & (same | fixed)
  lhs <- xy$x
  rhs <- xy$y
  take <- which(present & fixed & !same)
  lhs[take] <- lhs[take] * fixed_seconds[xy$u[take]]
  rhs[take] <- rhs[take] * fixed_seconds[xy$v[take]]
  out[safe] <- sign(lhs[safe] - rhs[safe])
  ambiguous <- which(present & !safe)
  if (length(ambiguous) && !allow_approx) {
    stop("Calendar comparison requires birth-date context or allow_approx")
  }
  if (length(ambiguous)) {
    left <- normalize_mixed(record_age(xy$x[ambiguous], unit_dictionary[xy$u[ambiguous]]), "second", TRUE)
    right <- normalize_mixed(record_age(xy$y[ambiguous], unit_dictionary[xy$v[ambiguous]]), "second", TRUE)
    out[ambiguous] <- sign(as.numeric(left) - as.numeric(right))
  }
  out
}

# D: boundary sequence, not a replacement for agecraft_interval.
mixed_scheme <- function(
  value = c(0, 7, 28, 8, 6, 1, 2, 5, Inf),
  unit = c("day", "day", "day", "week", "month", "year", "year", "year", "year")
) {
  codes <- unit_codes(unit, length(value))
  if (
    length(value) < 2L ||
      anyNA(value) ||
      any(value < 0) ||
      any(!is.finite(head(value, -1))) ||
      any(value != trunc(value))
  ) {
    stop("Boundaries require nonnegative whole values; Inf only last")
  }
  structure(
    list(
      value = as.double(value),
      code = codes,
      labels = paste0(
        "[",
        head(value, -1),
        " ",
        head(unit_dictionary[codes], -1),
        ", ",
        tail(value, -1),
        " ",
        tail(unit_dictionary[codes], -1),
        ")"
      )
    ),
    class = "agecraft_mixed_scheme"
  )
}
# Calendar bounds are converted to actual anniversary dates for each birth.
boundary_days <- function(scheme, birth, leap_day = "mar1") {
  lapply(seq_along(scheme$value), function(j) {
    v <- scheme$value[j]
    u <- scheme$code[j]
    if (is.infinite(v)) {
      return(rep(Inf, length(birth)))
    }
    if (u <= 5) {
      return(as.numeric(birth) + v * fixed_seconds[u] / 86400)
    }
    period <- if (u == 7) lubridate::period(year = v) else lubridate::period(month = v)
    as.numeric(lubridate::add_with_rollback(birth, period, roll_to_first = u == 7 && leap_day == "mar1"))
  })
}
context_intervals <- function(scheme, birth, leap_day = "mar1") {
  stopifnot(length(birth) == 1L, inherits(birth, "Date"), !is.na(birth))
  b <- unlist(boundary_days(scheme, birth, leap_day))
  if (any(diff(b) <= 0)) {
    stop("Boundaries are not strictly ordered for this birth")
  }
  ivs::iv(head(b, -1), tail(b, -1))
}
classify_dates_r <- function(birth, reference, scheme = mixed_scheme(), leap_day = "mar1") {
  dates <- vctrs::vec_recycle_common(birth = birth, reference = reference)
  if (!inherits(dates$birth, "Date") || !inherits(dates$reference, "Date")) {
    stop("Date inputs required")
  }
  b <- boundary_days(scheme, dates$birth, leap_day)
  for (j in seq_len(length(b) - 1L)) {
    if (any(b[[j]] >= b[[j + 1L]], na.rm = TRUE)) stop("Context-dependent reversed or zero-width interval")
  }
  out <- rep(NA_integer_, length(dates$birth))
  r <- as.numeric(dates$reference)
  for (j in seq_len(length(b) - 1L)) {
    out[which(r >= b[[j]] & r < b[[j + 1L]])] <- j
  }
  out[which(dates$reference < dates$birth)] <- NA_integer_
  out
}
# Staged mixed observations: calculate only the unit needed by each candidate band.
# This uses native-unit age interpolation, never an average year length.
classify_staged <- function(birth, reference, scheme = mixed_scheme(), leap_day = "mar1") {
  dates <- vctrs::vec_recycle_common(birth = birth, reference = reference)
  ages <- lapply(unique(scheme$code), function(u) {
    agecraft::calculate_age(dates$birth, dates$reference, unit_dictionary[u], leap_day = leap_day)
  })
  names(ages) <- unique(scheme$code)
  out <- rep(NA_integer_, length(dates$birth))
  for (j in seq_len(length(scheme$value) - 1L)) {
    lower <- as.numeric(ages[[as.character(scheme$code[j])]])
    upper <- as.numeric(ages[[as.character(scheme$code[j + 1L])]])
    out[which(lower >= scheme$value[j] & upper < scheme$value[j + 1L])] <- j
  }
  out
}

# Materialized heterogeneous staging: one record vector of all native coordinates.
# A single reported coordinate cannot recover all calendar/elapsed coordinates.
classify_mixed_staged <- function(birth, reference, scheme = mixed_scheme(), leap_day = "mar1") {
  dates <- vctrs::vec_recycle_common(birth = birth, reference = reference)
  n <- length(dates$birth)
  codes <- unique(scheme$code)
  values <- lapply(codes, function(code) {
    as.numeric(agecraft::calculate_age(
      dates$birth,
      dates$reference,
      unit_dictionary[code],
      leap_day = leap_day
    ))
  })
  x <- record_age(unlist(values, use.names = FALSE), rep(unit_dictionary[codes], each = n))
  out <- rep(NA_integer_, n)
  v <- mixed_values(x)
  for (j in seq_len(length(scheme$value) - 1L)) {
    lo <- v[seq_len(n) + (match(scheme$code[j], codes) - 1L) * n]
    hi <- v[seq_len(n) + (match(scheme$code[j + 1L], codes) - 1L) * n]
    out[which(lo >= scheme$value[j] & hi < scheme$value[j + 1L])] <- j
  }
  out
}

# Context-free reuse is limited to a single, fixed-duration coordinate family.
fixed_scheme_intervals <- function(scheme) {
  if (any(scheme$code > 5L)) {
    stop("Calendar endpoints require context")
  }
  seconds <- scheme$value * fixed_seconds[scheme$code]
  if (any(diff(seconds) <= 0)) {
    stop("Unordered fixed endpoints")
  }
  agecraft::age_interval(head(seconds, -1), tail(seconds, -1), unit = "second")
}
