mixed_test_bands <- function() {
  data.frame(start = c(0, 7, 28, 6, 1), end = c(7, 28, 6, 1, Inf),
             start_unit = c("day", "day", "day", "month", "year"),
             end_unit = c("day", "day", "month", "year", "year"),
             label = c("early", "late", "young", "older", "year_plus"))
}
mixed_test_scheme <- function(...) {
  mixed_age_scheme(mixed_test_bands(), "mixed", "Mixed example", domain = c(0, Inf), ...)
}

test_that("mixed schemes preserve definitions and capture dependency scales", {
  s <- mixed_test_scheme()
  expect_identical(class(s), c("agecraft_mixed_scheme", "agecraft_scheme", "agecraft_interval_scheme"))
  expect_true(is_age_scheme(s))
  expect_true(is_mixed_age_scheme(s))
  expect_false(is_mixed_age_scheme(get_age_scheme("cdc_wonder_population_5yr_county_v2024")))
  expect_identical(s$bands, mixed_test_bands())
  for (u in mixed_scheme_units()) {
    expected <- as.numeric(units::set_units(units::set_units(1, u, mode = "standard"), "day", mode = "standard"))
    expect_identical(s$conversion_rules$factors[[u]], expected)
  }
  expect_true(summary(s)$complete)
  expect_false(has_overlaps(s))
  expect_identical(interval_definitions(s), s$intervals)
  expect_identical(get_unit(interval_definitions(s)), "day")
  expect_identical(units(s), units(s$intervals))
  expect_identical(unserialize(serialize(s, NULL)), s)
  expect_identical(validate_age_scheme(s), s)
  expect_output(print(s), "fixed_duration")
  expect_match(format(s), "fixed_duration")
  expect_identical(summary(s)$conversion_rules, s$conversion_rules)
  expect_output(print(summary(s)), "Conversion policy")
  tab <- as.data.frame(s)
  expect_identical(tab$original_start_unit, s$bands$start_unit)
  expect_identical(tab$original_end, s$bands$end)
  expect_identical(attr(tab, "scheme_metadata")$conversion_rules, s$conversion_rules)
  expect_s3_class(utils::toBibtex(s), "Bibtex")
})

test_that("fixed rules give shared half-open boundaries without dates", {
  s <- mixed_test_scheme()
  cuts <- ivs::iv_start(s$intervals)
  x <- age(c(cuts, NA_real_), unit = "day")
  assigned <- age_group(x = x, by = s, convert_units = "none")
  expect_identical(as.character(assigned), c(s$bands$label, NA_character_))
  expect_identical(interval_definitions(assigned), s$intervals)
  expect_identical(age_classify_internal(ages = x, by = s, output = "interval"), s$intervals[c(1:5, NA)])
  all <- classify_age_scheme(x, s)
  expect_identical(all$group_index, c(1:5, NA_integer_))
  expect_identical(all$status, c(rep("matched", 5), "missing"))
  expect_identical(as.character(categorize_age(age(27.999, unit = "day"), by = s)), "late")
  expect_length(categorize_age(age(numeric(), unit = "month"), by = s), 0)
  expect_equal(nrow(classify_age_scheme(age(numeric(), unit = "month"), s)), 0)
  expect_identical(as.character(categorize_age(age(6, unit = "month"), by = s)), "older")
  expect_identical(as.character(age_group(x = age(6, unit = "month"), by = s, convert_units = "group_to_age")), "older")
  expect_error(age_group(x = age(6, unit = "month"), by = s, convert_units = "none"), "not compatible")
  expect_error(categorize_age(6, by = s), "one has units")
  expect_error(classify_age_scheme(6, s), "one has units")
  bad_units <- units::set_units(1, "m")
  expect_error(categorize_age(bad_units, by = s), "Unsupported age unit")
  # Ordinary schemes still require explicit calendar conversion consent.
  ordinary <- mixed_scheme_base(s)
  expect_error(categorize_age(age(6, unit = "month"), by = ordinary), "approximate")
  expect_identical(as.character(age_group(x = age(6, unit = "month"), by = ordinary, allow_approx = TRUE)), "older")
})

test_that("frozen alternative factors are applied to bands, observations and domains", {
  s <- mixed_test_scheme()
  rules <- s$conversion_rules
  rules$factors["month"] <- 30
  rules$factors["year"] <- 360
  rules$provider <- "local"
  rules$provider_version <- "1"
  bands <- mixed_test_bands()[1:4, ]
  custom <- mixed_age_scheme(bands, "custom", "360-day example",
                              conversion_rules = rules, domain = c(0, 360))
  expect_equal(ivs::iv_end(custom$intervals), c(7, 28, 180, 360))
  expect_identical(as.character(categorize_age(age(6, unit = "month"), by = custom)), "older")
  expect_identical(as.character(categorize_age(age(180, unit = "day"), by = custom)), "older")
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old))
  expect_identical(classify_age_scheme(age(c(6, 12), unit = "month"), custom,
                                       convert_units = "group_to_age")$status,
                    c("matched", "unmatched"))
  expect_equal(age_classification_domain(custom, age(6, unit = "month"), "group_to_age"), c(0, 12))
  saved <- unserialize(serialize(custom, NULL))
  expect_identical(saved$conversion_rules, rules)
  expect_identical(categorize_age(age(6, unit = "month"), by = saved),
                    categorize_age(age(6, unit = "month"), by = custom))
})

test_that("invalid source bands, policies and normalized tampering are rejected", {
  bands <- mixed_test_bands()
  construct <- function(b) mixed_age_scheme(b, "bad", "Bad")
  for (v in list(NA_real_, -1, Inf)) {
    b <- bands; b$start[1] <- v
    expect_error(construct(b), "endpoints")
  }
  b <- bands; b$end[1] <- 0
  expect_error(construct(b), "start|end")
  b <- bands; b$start_unit[1] <- "fortnight"
  expect_error(construct(b), "Unsupported")
  b <- bands; b$label[1] <- b$label[2]
  expect_error(construct(b), "unique")
  expect_error(construct(bands[FALSE, ]), "nonempty")
  b <- bands; b$extra <- 1
  expect_error(construct(b), "columns")
  # Ordering is decided by the declared duration policy, not calendar context.
  b <- data.frame(start = 31, end = 1, start_unit = "day", end_unit = "month", label = "bad")
  expect_error(construct(b), "start|end")
  s <- mixed_test_scheme()
  for (bad in list(NULL, list(policy = "calendar"))) {
    raw <- unclass(s); raw["conversion_rules"] <- list(bad); class(raw) <- class(s)
    expect_error(validate_age_scheme(raw), "conversion_rules")
  }
  raw <- unclass(s); raw$conversion_rules$factors["day"] <- 2; class(raw) <- class(s)
  expect_error(validate_age_scheme(raw), "day = 1")
  raw <- unclass(s); raw$bands$end[1] <- 8; class(raw) <- class(s)
  expect_error(validate_age_scheme(raw), "do not agree")
  raw <- unclass(s); raw$intervals <- age_interval(0, Inf, unit = "day"); class(raw) <- class(s)
  expect_error(categorize_age(age(1, unit = "day"), by = raw), "do not agree")
})

test_that("edits are atomic, rebuild definitions and track policy provenance", {
  s <- mixed_test_scheme(source = "Example", reference = "Example reference", version = "1", verified = TRUE)
  descriptive <- s; descriptive$notes <- "A note"
  expect_null(descriptive$derived_from)
  expect_true(descriptive$verified)
  expect_identical(descriptive$conversion_rules, s$conversion_rules)
  copy <- s
  expect_error(copy$intervals <- s$intervals, "Replace bands")
  expect_identical(copy, s)
  b <- s$bands; b$end[1] <- 8; b$start[2] <- 8
  copy$bands <- b
  expect_identical(copy$derived_from$id, s$id)
  expect_false(copy$verified)
  expect_equal(ivs::iv_start(copy$intervals)[2], 8)
  expect_identical(s$bands, mixed_test_bands())
  r <- s$conversion_rules; r$factors["month"] <- 30
  copy <- s; copy[["conversion_rules"]] <- r
  expect_identical(copy$derived_from$id, s$id)
  expect_equal(ivs::iv_start(copy$intervals)[4], 180)
  expect_identical(copy$bands, s$bands)
  copy <- s; copy[c("bands", "conversion_rules")] <- list(b, r)
  expect_equal(ivs::iv_start(copy$intervals)[c(2, 4)], c(8, 180))
  copy <- s; copy$bands <- s$bands
  expect_identical(copy, s)
  expect_error(copy$conversion_rules <- NULL, "conversion_rules")
  expect_identical(copy, s)
})

test_that("overlap, gaps and interval observations reuse existing policies", {
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old))
  b <- data.frame(start = c(0, 1), end = c(14, 28),
                   start_unit = c("day", "week"), end_unit = c("day", "day"),
                   label = c("first", "second"))
  expect_error(mixed_age_scheme(b, "overlap", "Overlap"), "overlap")
  s <- mixed_age_scheme(b, "overlap", "Overlap", allow_overlap = TRUE, warn_overlap = FALSE)
  expect_true(has_overlaps(s))
  expect_error(categorize_age(age(8, unit = "day"), by = s), "multiple|more than one")
  expect_identical(as.character(age_group(x = age(8, unit = "day"), by = s, multiple = "first")), "first")
  expect_identical(classify_age_scheme(age(8, unit = "day"), s)$group_index, 1:2)
  obs <- age_interval(c(0, 1, NA), c(1, 2, NA), unit = "week")
  expect_identical(classify_age_scheme(obs, s)$group_index, c(1L, 1L, 2L, NA_integer_))
  b$start[2] <- 3
  gap <- suppressWarnings(mixed_age_scheme(b, "gap", "Gap", domain = c(0, 28)))
  expect_false(summary(gap)$complete)
  expect_identical(classify_age_scheme(age(c(15, NA), unit = "day"), gap)$status, c("unmatched", "missing"))
})

test_that("date classification uses elapsed days and stores no dates", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings({
    s <- mixed_test_scheme()
    birth <- as.Date("2020-02-29")
    ref <- birth + c(0, 7, 28, 183, 366, NA)
    expected <- categorize_age(calculate_age(birth, ref, unit = "day"), by = s)
    expect_identical(categorize_age_from_dates(birth, ref, by = s), expected)
    expect_identical(categorize_age_from_dates(birth, ref, by = s, leap_day = "feb28"), expected)
    expect_identical(categorize_age_from_dates(birth, ref, by = s, output = "interval"),
                      age_classify_internal(ages = calculate_age(birth, ref, unit = "day"), by = s, output = "interval"))
    expect_error(categorize_age_from_dates(birth, ref, by = s, unit = "year"), "must match")
    expect_false(any(vapply(attributes(expected), inherits, logical(1), "Date")))
    posix <- as.POSIXct("2024-03-09 12:00:00", tz = "America/Chicago")
    expect_identical(categorize_age_from_dates(posix, posix + c(3600, 86400), by = s),
                      categorize_age(calculate_age(posix, posix + c(3600, 86400), unit = "day"), by = s))
  }, classes = "agecraft_warning_missing_dates")
})

test_that("all seven observation units use the saved scale in both directions", {
  s <- mixed_test_scheme()
  elapsed <- c(0, 5, 20, 40, 200, 400, NA)
  expected <- c("early", "early", "late", "young", "older", "year_plus", NA)
  for (u in mixed_scheme_units()) {
    values <- elapsed / s$conversion_rules$factors[[u]]
    for (direction in c("age_to_group", "group_to_age")) {
      a <- age(values, unit = u)
      expect_identical(as.character(age_group(x = a, by = s, convert_units = direction)), expected)
      expect_identical(classify_age_scheme(a, s, convert_units = direction)$label, expected)
      a <- units::set_units(values, u, mode = "standard")
      expect_identical(as.character(age_group(x = a, by = s, convert_units = direction)), expected)
    }
  }
  # Classification must not query a different conversion database after loading.
  local_mocked_bindings(age_convert_values = function(...) stop("Unexpected conversion lookup"))
  expect_identical(as.character(categorize_age(age(6, unit = "month"), by = s)), "older")
  expect_identical(validate_age_scheme(s), s)
})

test_that("missing metadata, invalid rules and unsafe edits fail without repair", {
  s <- mixed_test_scheme()
  for (field in c("bands", "conversion_rules")) {
    raw <- unclass(s); raw[field] <- NULL; class(raw) <- class(s)
    expect_error(validate_age_scheme(raw), "require")
  }
  for (value in c(0, -1, Inf, NA_real_)) {
    rules <- s$conversion_rules
    rules$factors["month"] <- value
    expect_error(mixed_age_scheme(s$bands, "invalid", "Invalid", conversion_rules = rules), "factors")
  }
  rules <- s$conversion_rules; rules$provider <- NA_character_
  expect_error(mixed_age_scheme(s$bands, "invalid", "Invalid", conversion_rules = rules), "provider")
  b <- s$bands; b$end[1] <- NA_real_
  expect_error(s$bands <- b, "endpoints")
  expect_identical(s$bands, mixed_test_bands())
  b <- s$bands; b$label[1] <- "New label"
  changed <- s; changed$bands <- b
  expect_identical(names(changed$intervals)[1], "New label")
  expect_identical(changed$derived_from$id, s$id)
  b <- s$bands[c(5, 1:4), ]
  changed <- mixed_age_scheme(b, "unordered", "Unordered")
  expect_identical(classify_age_scheme(age(c(400, 5), unit = "day"), changed)$group_index, c(1L, 2L))
  expect_identical(as.character(categorize_age(age(c(400, 5), unit = "day"), by = changed)), c("year_plus", "early"))
})

test_that("named cuts produce the existing mixed scheme representation", {
  cuts <- c(day = 0, day = 7, day = 28, month = 6, year = 1, year = Inf)
  b <- mixed_test_bands()
  a <- mixed_age_scheme(by = cuts, labels = b$label, id = "mixed", name = "Mixed example",
                        domain = c(0, Inf))
  s <- mixed_test_scheme()
  expect_identical(a, s)
  expect_identical(interval_definitions(a), interval_definitions(s))
  expect_identical(summary(a), summary(s))
  expect_identical(as.data.frame(a), as.data.frame(s))
  expect_identical(unserialize(serialize(a, NULL)), s)
  x <- age(c(0, 7, 28, 200, 400), unit = "day")
  expect_identical(age_group(x, by = a), age_group(x, by = s))
  expect_identical(categorize_age(x, by = a), categorize_age(x, by = s))
  expect_identical(classify_age_scheme(x, a), classify_age_scheme(x, s))
  birth <- as.Date("2020-01-01")
  expect_identical(categorize_age_from_dates(birth, birth + as.numeric(x), by = a),
                   categorize_age_from_dates(birth, birth + as.numeric(x), by = s))
  b$end[1] <- 8; b$start[2] <- 8
  a$bands <- b; s$bands <- b
  expect_identical(a, s)
  expect_identical(mixed_age_scheme(bands = mixed_test_bands(), id = "mixed",
                                    name = "Mixed example", domain = c(0, Inf)),
                   mixed_test_scheme())
})

test_that("automatic labels describe original completed ages", {
  construct <- function(by) mixed_age_scheme(by = by, id = "labels", name = "Labels")
  s <- construct(c(day = 0, day = 7, day = 28, month = 6, month = 12, year = Inf))
  expect_identical(s$bands$label,
                   c("0-6 days", "7-27 days", "28 days-5 months", "6-11 months", "12 months+"))
  expect_identical(s$bands$end, c(7, 28, 6, 12, Inf))
  expect_identical(ivs::iv_end(s$intervals), s$bands$end *
                     unname(s$conversion_rules$factors[s$bands$end_unit]))
  expect_identical(construct(c(day = 0, day = 1, day = 2, day = 3))$bands$label,
                   c("0 days", "1 day", "2 days"))
  expect_identical(construct(c(days = 0, days = 2))$bands$label, "0-1 days")
  expect_identical(construct(c(year = 0, year = Inf))$bands$label, "All")
  expect_identical(construct(c(day = 1, month = Inf))$bands$label, "1 day+")
  expect_identical(construct(c(day = 0.5, day = 2))$bands$label, "[0.5, 2) days")
  expect_identical(construct(c(day = 28, month = 2.5, month = 6))$bands$label,
                   c("[28 days, 2.5 months)", "[2.5, 6) months"))
  expect_identical(construct(c(day = 0.5, day = Inf))$bands$label, "[0.5, Inf) days")
  expect_identical(construct(c(day = 28, month = 1))$bands$label,
                   "[28 days, 1 month)")
  expect_identical(construct(c(day = 7, week = 2))$bands$label,
                   "[7 days, 2 weeks)")
  for (u in mixed_scheme_units()) {
    cuts <- setNames(c(0, 1, 5, Inf), rep(u, 4))
    expected <- age_interval_to_char(age_interval(by = unname(cuts), unit = u))
    expected <- c(paste(expected[1:2], paste0(u, "s")), paste0("5 ", u, "s+"))
    expect_identical(construct(cuts)$bands$label, expected)
  }
  s2 <- construct(c(day = 0, day = 7, day = 28, month = 6, month = 12, year = Inf))
  expect_identical(s2, s)
  # Text rounding of very close fractional cuts must not merge categories.
  close <- construct(c(day = 1, day = 1 + 1e-15, day = 1 + 2e-15, day = 2))
  expect_false(anyDuplicated(close$bands$label) > 0)
  expect_true(all(nzchar(close$bands$label)))
  custom <- c("A {custom}", "B", "C", "D", "E")
  s <- mixed_age_scheme(by = c(day = 0, day = 7, day = 28, month = 6, year = 1, year = Inf),
                        labels = custom, id = "custom", name = "Custom")
  expect_identical(s$bands$label, custom)
})

test_that("named cuts validate definitions, labels and chronological order", {
  construct <- function(by, ...) mixed_age_scheme(by = by, id = "bad", name = "Bad", ...)
  for (bad in list(c(0, 7), c(day = 0), c(day = -1, day = 2),
                   c(day = NA_real_, day = 2), c(day = 0, day = NaN),
                   c(day = 0, day = Inf, year = Inf), c(day = -Inf, day = 2),
                   c(day = 0, day = -Inf), c(day = "0", day = "7"),
                   matrix(c(0, 7), nrow = 1), structure(c(0, 7), class = "other"))) {
    expect_error(construct(bad), "named numeric")
  }
  for (nm in list(c("", "day"), c("day", "  "), c(NA_character_, "day"))) {
    expect_error(construct(setNames(c(0, 7), nm)), "nonblank")
  }
  expect_error(construct(c(day = 0, fortnight = 1)), "Unsupported")
  for (bad in list(c(day = 0, day = 0), c(day = 0, day = 7, week = 1),
                   c(day = 0, day = 30, week = 3))) {
    expect_error(construct(bad), "strictly increasing")
  }
  expect_error(construct(c(day = 0, day = 2), labels = c("a", "b")), "one label")
  expect_error(construct(c(day = 0, day = 2), labels = 1), "character")
  for (labels in list(c("a", "a"), c("a", NA_character_), c("a", " "))) {
    expect_error(construct(c(day = 0, day = 2, day = 3), labels = labels), "unique|nonblank")
  }
  expect_error(construct(c(day = 0, day = 2), bands = mixed_test_bands()), "exactly one")
  expect_error(mixed_age_scheme(id = "bad", name = "Bad"), "exactly one")
  expect_error(mixed_age_scheme(mixed_test_bands(), "bad", "Bad", labels = "x"), "only supported")
  expect_error(construct(c(year = 0, year = .Machine$double.xmax)), "overflow")
})

test_that("named cuts respect independent saved month and year factors", {
  rules <- mixed_scheme_default_rules()
  rules$factors[c("month", "year")] <- c(30, 365)
  cuts <- c(day = 0, day = 28, month = 6, month = 12, year = 1, year = Inf)
  s <- mixed_age_scheme(by = cuts, id = "custom", name = "Custom", conversion_rules = rules)
  expect_identical(ivs::iv_end(s$intervals), c(28, 180, 360, 365, Inf))
  expect_identical(s$bands$label[4], "[12 months, 1 year)")
  b <- s$bands
  expect_identical(s, mixed_age_scheme(b, "custom", "Custom", rules))
  rules$factors["year"] <- 360
  expect_error(mixed_age_scheme(by = cuts, id = "bad", name = "Bad", conversion_rules = rules),
               "strictly increasing")
  rules$factors["year"] <- 350
  expect_error(mixed_age_scheme(by = cuts, id = "bad", name = "Bad", conversion_rules = rules),
               "strictly increasing")
})
