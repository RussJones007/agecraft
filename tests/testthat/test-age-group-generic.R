test_that("label dispatch preserves assignments and compatible constructor calls", {
  bands <- age_interval(by = c(0, 1, 3, 18), unit = "year")
  names(bands) <- c("infant", "toddler", "child")
  labels <- c(a = "child", b = "infant", c = NA_character_)
  expected <- age_group(labels, intervals = bands)
  expect_identical(age_group(labels, by = bands), expected)
  expect_identical(age_group(labels, bands), expected)
  expect_identical(as.integer(expected), c(3L, 1L, NA_integer_))
  expect_identical(names(expected), names(labels))
  expect_identical(levels(expected), names(bands))
  expect_identical(interval_definitions(expected), bands)
  for (ordered in c(FALSE, TRUE)) {
    x <- factor(labels, levels = c("child", "infant", "unused"), ordered = ordered)
    expect_identical(age_group(x, by = bands), expected)
  }
  scheme <- age_scheme(bands, "example", "Example")
  expect_identical(age_group(labels, by = scheme), expected)
  expect_identical(age_group(by = bands), age_group(character(), bands))
  expect_identical(age_group(intervals = bands), age_group(character(), bands))
  expect_length(age_group(character(), by = age_interval()), 0)
  expect_error(age_group("unknown", by = bands), "Unknown category label")
  expect_error(age_group(labels, by = bands[3:1]), "chronological")
  expect_error(age_group(labels, by = c(0, 1, 3, 18)), "age_interval")
  expect_error(age_group(labels, by = bands, multiple = "first"), "must be empty")
  expect_error(age_group(labels, by = bands, intervals = bands), "only one")
  expect_error(age_group(labels), "Supply category definitions")
})

test_that("age methods agree with categorize_age including boundaries and missingness", {
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old))
  bands <- age_interval(by = c(0, 5, 18, Inf))
  numeric_inputs <- list(c(a = 0, b = 4.999, c = 5, d = 18, e = NA_real_),
                         c(0L, 5L, 18L, NA_integer_), numeric(), c(NA_real_, NaN))
  for (x in numeric_inputs) {
    expect_identical(age_group(x, by = bands), categorize_age(x, by = bands))
    expect_identical(age_group(x, by = c(0, 5, 18, Inf)),
                     categorize_age(x, by = c(0, 5, 18, Inf)))
    expect_identical(age_group(x, by = 5, lower = 0, upper = 85,
                               sep = " to ", above.char = "+"),
                     categorize_age(x, by = 5, lower = 0, upper = 85,
                                    sep = " to ", above.char = "+"))
  }
  expect_identical(as.character(age_group(c(4.999, 5, 18), bands)),
                   c("0-4", "5-17", "18+"))
  days <- age_interval(by = c(0, 1, 5, Inf), unit = "week")
  names(days) <- c("early", "later", "last")
  for (x in list(age(c(0, 7, 35, NA), unit = "day"),
                 units::set_units(c(0, 7, 35, NA), "day"), age(numeric(), unit = "day"))) {
    for (direction in c("age_to_group", "group_to_age")) {
      expect_identical(age_group(x, days, convert_units = direction),
                       categorize_age(x, by = days, convert_units = direction))
    }
    expect_error(age_group(x, days, convert_units = "none"), "not compatible")
  }
  years <- age_interval(by = c(0, 1, Inf), unit = "year")
  months <- age(c(6, 18), unit = "month")
  expect_error(age_group(months, years), "approximate")
  expect_identical(age_group(months, years, allow_approx = TRUE),
                   categorize_age(months, by = years, allow_approx = TRUE))
  expect_error(age_group(1, years), "one has units")
  names(years) <- c("infant", "older")
  scheme <- age_scheme(years, "years", "Year bands")
  expect_identical(age_group(age(c(0.5, 1, NA)), scheme),
                   categorize_age(age(c(0.5, 1, NA)), by = scheme))
  mixed <- mixed_age_scheme(
    data.frame(start = c(0, 1), end = c(1, Inf),
               start_unit = c("month", "year"), end_unit = c("year", "year"),
               label = c("young", "older")), "mixed", "Mixed bands")
  expect_identical(age_group(months, mixed), categorize_age(months, by = mixed))
})

test_that("interval methods use full containment and existing overlap policies", {
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old))
  bands <- age_interval(by = c(0, 5, 18, Inf))
  observed <- age_interval(c(0, 5, 4, NA_real_), c(5, 10, 6, NA_real_))
  bare <- ivs::iv(c(0, 5, 4, NA_real_), c(5, 10, 6, NA_real_))
  for (x in list(observed, bare)) {
    expect_identical(age_group(x, bands), categorize_age(x, by = bands))
    expect_identical(as.character(age_group(x, bands)), c("0-4", "5-17", NA, NA))
  }
  overlap <- age_interval(c(0, 5), c(10, 18))
  for (x in list(7, age_interval(6, 8))) {
    expect_error(age_group(x, overlap), class = "agecraft_multiple_match_error")
    for (policy in c("first", "last")) {
      expect_identical(age_group(x, overlap, multiple = policy),
                       categorize_age(x, by = overlap, multiple = policy))
    }
  }
})

test_that("construction cannot change its output type or reinterpret assigned groups", {
  bands <- age_interval(by = c(0, 5, Inf))
  for (x in list(1, 1L, age(1), units::set_units(1, "year"),
                 age_interval(0, 1), ivs::iv(0, 1), "0-4", factor("0-4"))) {
    expect_identical(class(age_group(x, bands)), c("agecraft_group", "ordered", "factor"))
    for (output in c("factor", "interval")) {
      expect_error(age_group(x, bands, output = output), "must be empty")
    }
  }
  assigned <- age_group("0-4", bands)
  expect_error(age_group(assigned, bands), "already contains age-group assignments")
  expect_identical(age_group(as.character(assigned), bands), assigned)
  for (x in list(TRUE, NA, NULL, list(1), data.frame(age = 1),
                 as.Date("2020-01-01"), as.POSIXct("2020-01-01", tz = "UTC"))) {
    expect_error(age_group(x, bands), "x must contain ages")
  }
})
