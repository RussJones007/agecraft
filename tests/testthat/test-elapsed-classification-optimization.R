test_that("fixed durations retain second arithmetic and completed output", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      for (kind in c("Date", "POSIXct")) {
        b <- as.Date("2000-02-28") + c(0, .125, 1, 7, NA)
        e <- b + c(0, .5, 7, 14.25, 1)
        if (kind == "POSIXct") {
          b <- as.POSIXct(b, tz = "America/Chicago")
          e <- as.POSIXct(e, tz = "America/Chicago")
        }
        divisors <- c(second = 1, minute = 60, hour = 3600, day = 86400, week = 604800)
        for (unit in names(divisors)) {
          expected <- as.numeric(difftime(e, b, units = "secs")) / divisors[[unit]]
          expect_identical(as.numeric(calculate_age(b, e, unit)), expected)
          expect_identical(calculate_age(b, e, unit, "numeric"), floor(expected))
          expect_identical(as.numeric(calculate_age(b, e, unit, "units")), floor(expected))
        }
      }
      b <- as.POSIXct("2024-03-09 12:00:00", tz = "America/Chicago")
      e <- as.POSIXct("2024-03-10 12:00:00", tz = "America/Chicago")
      expect_equal(as.numeric(calculate_age(b, e, "hour")), 23)
      expect_length(calculate_age(as.Date(character()), as.Date("2020-01-01"), "week"), 0)
      expect_error(calculate_age(as.Date("2020-01-01") + 1:2, as.Date("2021-01-01") + 1:3, "day"))
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("classification preserves complete definitions and assignment methods", {
  rlang::local_options(agecraft.classify.unmatched = "allow")
  g <- age_interval(by = c(0, 5, 18, 65, Inf), unit = "year")
  names(g) <- c("young", "school", "adult", "older")
  x <- age(c(0, 5 - 1e-14, 5, 18, 65, NA), unit = "year")
  names(x) <- letters[1:6]
  out <- categorize_age(x, by = g)
  expected <- age_group(c("young", "young", "school", "adult", "older", NA), g)
  names(expected) <- names(x)
  attr(expected, "units") <- "year"
  expect_identical(out, expected)
  expect_identical(interval_definitions(out), g)
  expect_identical(vctrs::vec_slice(out, 1:2), out[1:2])
  expect_identical(c(out[1:2], out[3:6]), out)
  expect_identical(levels(categorize_age(age(numeric(), unit = "year"), by = g)), names(g))
  duplicate <- c(g, g[1])
  expect_identical(age_group(x = x, by = duplicate, multiple = "first"), out)
  expect_identical(age_group(x = x, by = duplicate, multiple = "last"), out)
  expect_error(categorize_age(x, by = duplicate), class = "agecraft_multiple_match_error")
  bad <- g
  names(bad) <- c("x", "x", "adult", "older")
  expect_error(categorize_age(x, by = bad), "unique")
})

test_that("disjoint classification agrees with independent containment", {
  rlang::local_options(agecraft.classify.unmatched = "allow")
  set.seed(12016)
  for (i in seq_len(30)) {
    starts <- c(0, sort(runif(10, 1, 100)))
    ends <- c(starts[-1], Inf)
    if (i %% 2 == 0) {
      ends[-length(ends)] <- (starts[-length(starts)] + ends[-length(ends)]) / 2
    }
    g <- age_interval(starts, ends, unit = "year")
    names(g) <- paste0("band", seq_along(g))
    values <- c(runif(200, 0, 140), starts, ends[is.finite(ends)], NA_real_)
    labels <- vapply(
      values,
      function(value) {
        if (is.na(value)) {
          return(NA_character_)
        }
        matches <- which(starts <= value & value < ends)
        if (length(matches)) names(g)[matches[1]] else NA_character_
      },
      character(1)
    )
    expected <- age_group(labels, g)
    attr(expected, "units") <- "year"
    expect_identical(categorize_age(age(values, unit = "year"), by = g), expected)
  }
})
