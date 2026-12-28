test_that("date validation rejects incompatible classes before recycling", {
  date <- as.Date("2000-01-01")
  time <- as.POSIXct("2000-01-01", tz = "UTC")
  for (bad in list(1, 1L, NA_real_, NaN, Inf, TRUE, NULL, "2000-01-01", as.POSIXlt(time))) {
    expect_error(calculate_age(bad, rep(date, 2)), "Date or POSIXct")
    expect_error(calculate_age(time, bad), "Date or POSIXct")
  }
  expect_error(calculate_age(time, date), "is.POSIXct")
  expect_error(calculate_age(rep(date, 2), rep(date, 3)), class = "vctrs_error_incompatible_size")
})

test_that("date validation retains coercion, storage, subclasses and missingness", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      date <- as.Date("2000-01-01")
      # Date starts still allow the pre-existing as.Date(end) coercion.
      for (end in list("2000-01-03", as.POSIXct("2000-01-03", tz = "UTC"))) {
        expect_equal(calculate_age(date, end, unit = "day", output = "numeric"), 2)
      }
      for (start in list(
        date,
        structure(as.integer(date), class = "Date"),
        structure(date, class = c("birth_date", "Date"))
      )) {
        expect_equal(calculate_age(start, date + 2, unit = "day", output = "numeric"), 2)
      }
      expect_equal(calculate_age(date[FALSE], date, output = "numeric"), numeric())
      expect_true(is.na(calculate_age(as.Date(NA), date, output = "numeric")))
      time <- as.POSIXct("2000-01-01", tz = "UTC")
      expect_equal(calculate_age(time, time + 3600, unit = "hour", output = "numeric"), 1)
      expect_true(is.na(calculate_age(time, as.POSIXct(NA), output = "numeric")))
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("date validation accepts large vectors without changing recycling", {
  date <- as.Date("2000-01-01")
  for (n in c(100000L, 1000000L)) {
    result <- calculate_age(rep(date, n), date + 1, unit = "day", output = "numeric")
    expect_length(result, n)
    expect_true(all(result == 1))
  }
})
