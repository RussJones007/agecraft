test_that("end names the reference date across age construction methods", {
  birth <- as.Date(c("2000-02-29", "2001-01-31"))
  reference <- as.Date("2024-03-01")
  for (unit in c("year", "month", "week", "day", "hour", "minute", "second")) {
    for (leap_day in c("mar1", "feb28")) {
      expected <- calculate_age(birth, reference, unit, leap_day = leap_day)
      expect_identical(age(birth, end = reference, unit = unit, leap_day = leap_day), expected)
      expect_identical(age(birth, reference, unit, leap_day = leap_day), expected)
    }
  }
  instant <- as.POSIXct(birth, tz = "UTC")
  finish <- as.POSIXct("2024-03-01 12:30:00", tz = "UTC")
  for (x in list(instant, as.POSIXlt(instant))) {
    for (end in list(finish, as.POSIXlt(finish))) {
      # POSIXct calculation requires a POSIXct reference; POSIXlt accepts both.
      if (inherits(x, "POSIXlt") || inherits(end, "POSIXct")) {
        expect_identical(age(x, end = end, unit = "hour"),
                         calculate_age(instant, as.POSIXct(end), "hour"))
      }
    }
  }
  expect_identical(age(birth[FALSE], end = reference), calculate_age(birth[FALSE], reference))
  expect_warning(value <- age(birth, end = as.Date(NA)), class = "agecraft_warning_missing_dates")
  expect_true(all(is.na(value)))
  expect_error(age(birth, end = rep(reference, 3)), "recycle")
  expect_identical(age(c(12, 25, NA), unit = "years"), as_age(c(12, 25, NA)))
  expect_error(age(12, end = reference), "do not accept end")
  expect_error(age(birth, y = reference), "must be empty")
  expect_error(age(birth, end = reference, y = reference), "must be empty")
  expect_error(age(birth, end = NULL))
  for (method in c("numeric", "default", "Date", "POSIXct", "POSIXlt")) {
    expect_identical(formals(getS3method("age", method))[1:3], formals(age)[1:3])
  }
})

test_that("interval and label helpers expose their semantic inputs", {
  bands <- age_interval(c(0, 1.5, 5, NA), c(1.5, 5, Inf, NA), unit = "year")
  expect_identical(age_interval_to_char(intervals = bands), age_interval_to_char(bands))
  expect_identical(age_interval_to_char(intervals = bands, sep = " to ", above = " plus"),
                   age_interval_to_char(bands, sep = " to ", above = " plus"))
  expect_error(age_interval_to_char(groups = bands), "unused argument")
  labels <- c("<5", "5-9", "unknown", NA_character_)
  expect_identical(valid_age_interval_symbol(labels = labels), valid_age_interval_symbol(labels))
  expect_error(valid_age_interval_symbol(x = labels), "unused argument")
})
