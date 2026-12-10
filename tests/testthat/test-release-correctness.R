# Independent Gregorian oracle: base Date construction and explicit month lengths,
# without the package calendar helpers, lubridate, or native date library.
reference_anniversary <- function(birth, year, month, march_first) {
  day <- as.integer(format(birth, "%d"))
  leap <- year %% 4 == 0 & (year %% 100 != 0 | year %% 400 == 0)
  month_days <- c(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)[month]
  month_days[month == 2 & leap] <- 29
  first <- as.Date(sprintf("%04d-%02d-01", year, month))
  first + pmin(day, month_days) - 1 +
    as.integer(march_first & month == 2 & day > month_days)
}

reference_calendar_age <- function(birth, end, yearly, march_first) {
  by <- as.integer(format(birth, "%Y"))
  bm <- as.integer(format(birth, "%m"))
  ey <- as.integer(format(end, "%Y"))
  em <- as.integer(format(end, "%m"))
  steps <- if (yearly) ey - by else 12L * (ey - by) + em - bm
  anniversary <- function(n) {
    month_index <- 12L * by + bm - 1L + n * if (yearly) 12L else 1L
    reference_anniversary(birth, month_index %/% 12L,
                          month_index %% 12L + 1L, yearly && march_first)
  }
  lower <- anniversary(steps)
  steps <- steps - as.integer(end < lower)
  lower <- anniversary(steps)
  upper <- anniversary(steps + 1L)
  steps + as.numeric(end - lower) / as.numeric(upper - lower)
}

test_that("native calendar results match an independent Gregorian oracle", {
  set.seed(41001)
  birth <- as.Date("1800-01-01") + sample.int(109573L, 2000L, replace = TRUE) - 1L
  end <- birth + sample(0:40000, length(birth), replace = TRUE)
  # Century rules, leap birthdays and all month-end lengths at either side
  # of anniversaries supplement the random sample.
  special <- as.Date(c("1896-02-29", "1996-02-29", "2096-02-29",
                       "2000-01-31", "2000-03-31", "2000-08-31"))
  birth <- c(birth, rep(special, each = 10L))
  end <- c(end, rep(special, each = 10L) + rep(c(0, 27, 28, 29, 30, 31,
                                               365, 366, 1460, 1461), 6L))
  for (yearly in c(TRUE, FALSE)) {
    for (march_first in c(TRUE, FALSE)) {
      expected <- reference_calendar_age(birth, end, yearly, march_first)
      actual <- calendar_age_cpp(as.numeric(birth), as.numeric(end),
                                 yearly, TRUE, march_first)
      expect_equal(actual, expected, tolerance = 1e-12)
      expect_identical(calendar_age_cpp(as.numeric(birth), as.numeric(end),
                                       yearly, FALSE, march_first), floor(expected))
      unit <- if (yearly) "year" else "month"
      policy <- if (march_first) "mar1" else "feb28"
      expect_equal(as.numeric(calculate_age(birth, end, unit, leap_day = policy)),
                   expected, tolerance = 1e-12)
      expect_true(all(actual >= 0 & is.finite(actual)))
    }
  }
})

test_that("native kernel boundaries and whole-vector fallback are explicit", {
  expect_error(calendar_age_cpp(0, c(0, 1), TRUE, TRUE, TRUE), "equal-length")
  expect_identical(calendar_age_cpp(numeric(), numeric(), TRUE, TRUE, TRUE), numeric())
  expect_identical(calendar_age_cpp(c(NA_real_, NaN), c(0, NA_real_),
                                   TRUE, TRUE, TRUE), c(NA_real_, NA_real_))
  for (unsupported in c(0.5, Inf, -Inf, 1e9, -1e9)) {
    expect_null(calendar_age_cpp(c(0, unsupported), c(1, unsupported),
                                 TRUE, TRUE, TRUE))
  }
  start <- as.Date(c("2000-01-01", "2000-02-29"))
  end <- start + c(365.5, 366.5)
  for (unit in c("year", "month")) {
    for (policy in c("mar1", "feb28")) {
      expect_identical(as.numeric(calculate_age(start, end, unit, leap_day = policy)),
                       calendar_age_r(start, end, unit == "year", TRUE, policy))
    }
  }
})

test_that("date classification matches independent membership at scale", {
  set.seed(41002)
  n <- 100000L
  birth <- as.Date("1900-01-01") + sample.int(36525L, n, replace = TRUE) - 1L
  references <- list(as.Date("2026-12-10"),
                     birth + sample.int(40000L, n, replace = TRUE) - 1L)
  cuts <- c(0, 0.5, 1, 5, 18, 65, Inf)
  for (end in references) {
    for (unit in c("year", "month")) {
      values <- reference_calendar_age(birth, end, unit == "year", TRUE)
      bands <- age_interval(breaks = cuts, unit = unit)
      expected <- cut(values, cuts, right = FALSE, labels = FALSE)
      expect_identical(as.integer(categorize_age_from_dates(birth, end, bands)), expected)
      expect_identical(as.integer(categorize_age(calculate_age(birth, end, unit), by = bands)),
                       expected)
    }
  }
})
