test_that("factor and interval outputs preserve assignment and observation order", {
  # These fixtures intentionally exercise unmatched results, not diagnostics.
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  groups <- age_interval(c(0, 10), c(5, Inf), unit = "year")
  ages <- units::set_units(c(12, 2, 12, NA, 7, 5), "year")
  x <- age_classify_internal(ages = ages, by = groups, output = "interval")
  expect_identical(as.character(x), c("10+", "0-4", "10+", NA, NA, NA))
  expect_identical(attr(x, "unit"), "year")
  expect_identical(as.character(categorize_age(ages, by = groups)), as.character(x))
  expect_length(age_classify_internal(ages = numeric(), by = 10, output = "interval"), 0)
  expect_identical(as.character(categorize_age(c(0, 5, 10), by = c(0, 5, 10))), c("0-4", "5-9", NA))
  expect_error(categorize_age(1, by = 0), "positive")
  expect_identical(as.character(categorize_age(1, by = c(0, 2.5))), "[0, 2.5)")
})

test_that("advanced matching controls remain available in the shared engine", {
  # These fixtures intentionally exercise unmatched results, not diagnostics.
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  groups <- age_interval(c(0, 2), c(5, 8))
  expect_error(categorize_age(3, by = groups), "more than one")
  expect_identical(
    as.character(age_classify_internal(ages = 3, by = groups, multiple = "last", output = "interval")),
    "2-7"
  )
  expect_identical(
    as.character(categorize_age(ivs::iv(c(0, 4), c(2, 6)), by = age_interval(0, 5))),
    c("0-4", NA)
  )
  weeks <- age_interval(0, 2, unit = "week")
  days <- units::set_units(c(7, 14), "day")
  expect_identical(
    as.character(age_classify_internal(ages = days, by = weeks, output = "interval")),
    c("0-1", NA)
  )
  expect_identical(
    age_classify_internal(ages = days, by = weeks, convert_units = "group_to_age", output = "interval"),
    weeks[c(1, NA)]
  )
  expect_error(age_group(x = days, by = weeks, convert_units = "none"), "compatible")
  expect_error(categorize_age(days, by = age_interval(0, 1, unit = "year")), "approximate")
  expect_error(categorize_age(c(1, 2), by = weeks), "one has units")
})

test_that("interval output retains units inherited from observations", {
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  groups <- age_interval(c(0, 5), c(5, 10))
  names(groups) <- c("Young", "Older")
  inputs <- list(
    age(c(2, 7, NA, 12), unit = "day"),
    units::set_units(c(2, 7, NA, 12), "day"),
    age_interval(c(1, 6, NA, 11), c(3, 8, NA, 13), unit = "day")
  )
  for (ages in inputs) {
    for (direction in c("age_to_group", "group_to_age", "none")) {
      out <- age_classify_internal(ages = ages, by = groups, convert_units = direction, output = "interval")
      expected <- as_age_interval(groups, unit = "day")[c(1, 2, NA, NA)]
      expect_identical(out, expected)
      assigned <- age_group(x = ages, by = groups, convert_units = direction)
      expect_identical(interval_definitions(assigned), as_age_interval(groups, unit = "day"))
    }
    expect_identical(
      attr(age_classify_internal(ages = ages[0], by = groups, output = "interval"), "unit"),
      "day"
    )
  }
  expect_null(attr(groups, "unit"))
  expect_null(attr(age_classify_internal(ages = c(2, 7), by = groups, output = "interval"), "unit"))
  expect_identical(
    attr(
      age_classify_internal(ages = age(2, unit = "day"), by = age_interval(), output = "interval"),
      "unit"
    ),
    "day"
  )
  dated <- categorize_age_from_dates(
    as.Date("2000-01-01"),
    as.Date("2000-01-03"),
    by = groups,
    unit = "day",
    output = "interval"
  )
  expect_identical(dated, as_age_interval(groups, unit = "day")[1])
})

test_that("converted matching retains explicit definition coordinates in interval output", {
  groups <- age_interval(by = c(0, 1, Inf), unit = "week")
  names(groups) <- c("First week", "Later")
  ages <- age(c(2, 8, NA), unit = "day")
  for (direction in c("age_to_group", "group_to_age")) {
    expect_identical(
      age_classify_internal(ages = ages, by = groups, convert_units = direction, output = "interval"),
      groups[c(1, 2, NA)]
    )
  }
})
