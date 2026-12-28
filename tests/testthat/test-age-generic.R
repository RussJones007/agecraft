test_that("numeric construction and conversion have separate contracts", {
  expect_identical(age(1:3), as_age(1:3))
  expect_length(age(), 0)
  expect_error(age(c(2, 5, 27, 44), "year"), "unit by name")
  expect_error(age(2, end = Sys.Date()), "do not accept end")
  expect_error(age(2, typo = TRUE), "must be empty")
  for (x in list(
    age(1),
    units::set_units(1, day),
    as.difftime(1, units = "days"),
    "2020-01-01",
    factor("2"),
    TRUE,
    list(1),
    structure(1, class = "cat")
  )) {
    expect_error(age(x), "as_age")
  }
  expect_equal(as_age(age(7, unit = "day"), unit = "week"), age(1, unit = "week"))
  expect_error(as_age(age(1), unit = "month"), "approximate")
  expect_error(as_age(as.Date("2000-01-01")), "Cannot convert")
})

test_that("date methods share the calculation engine and its policies", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      x <- as.Date(c("2000-02-29", "2020-01-31", NA))
      y <- as.Date("2023-02-28")
      for (unit in c("year", "month", "day", "hour", "minute", "second", "week")) {
        for (leap_day in c("mar1", "feb28")) {
          expect_identical(
            age(x, y, unit, leap_day = leap_day),
            calculate_age(x, y, unit, leap_day = leap_day)
          )
        }
      }
      expect_identical(age(x), calculate_age(x, Sys.Date()))
      expect_identical(age(x[FALSE], y), calculate_age(x[FALSE], y))
      expect_error(age(x, y, output = "numeric"), "must be empty")
      expect_error(age(x, y[rep(1, 2)]), "recycle")
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("date-time methods accept explicit instants and default to now", {
  x <- as.POSIXct("2020-01-01 12:00:00", tz = "UTC")
  y <- as.POSIXct("2021-03-01 18:00:00", tz = "UTC")
  for (unit in c("year", "month", "day", "second")) {
    expect_identical(age(x, y, unit), calculate_age(x, y, unit))
    expect_identical(age(as.POSIXlt(x), as.POSIXlt(y), unit), calculate_age(x, y, unit))
  }
  before <- as.numeric(calculate_age(x, Sys.time(), "second"))
  value <- as.numeric(age(x, unit = "second"))
  after <- as.numeric(calculate_age(x, Sys.time(), "second"))
  expect_gte(value, before)
  expect_lte(value, after)
  expect_error(age(x, as.Date(y)), "Date or POSIXct pair")
})
