test_that("age summary uses fractions and standard quantile algorithms", {
  x <- age(c(1.2, 1.8, 2.5, NA, NaN), unit = "year")
  saved <- serialize(x, NULL)
  for (type in c(1, 7, 8, 9)) {
    out <- summary(x, quantile.type = type)
    expected <- as.numeric(summary.default(as.numeric(x), quantile.type = type))[1:6]
    expect_s3_class(out, "agecraft_summary_age")
    expect_equal(unname(out$statistics), expected)
    expect_identical(out$unit, "year")
    expect_identical(out$n, 5L)
    expect_identical(out$n_nonmissing, 3L)
    expect_identical(out$n_missing, 2L)
  }
  previous <- options(agecraft.display.fractional = TRUE)
  on.exit(options(previous), add = TRUE)
  expect_identical(summary(x)$statistics, summary(x, digits = 1)$statistics)
  options(agecraft.display.fractional = FALSE)
  expect_equal(summary(x)$statistics[["Mean"]], mean(c(1.2, 1.8, 2.5)))
  expect_identical(serialize(x, NULL), saved)
  expect_output(print(summary(x)), "Missing: 2")
  expect_identical(print(summary(x)), summary(x))
  expect_error(summary(x, unused = TRUE), "must be empty")
  expect_error(summary(x, digits = 0))
  expect_error(summary(x, quantile.type = 0))
})

test_that("age summary handles empty missing and extreme finite values in all units", {
  for (unit in c("second", "minute", "hour", "day", "week", "month", "year")) {
    for (values in list(numeric(), c(NA_real_, NaN), 1.25, c(2.5, 2.5), c(1e300, 1e300))) {
      out <- summary(age(values, unit = unit))
      expect_identical(out$unit, unit)
      expect_false(any(is.infinite(out$statistics)))
      expect_identical(out$n, length(values))
      if (!any(!is.na(values))) {
        expect_identical(unname(out$statistics), rep(NA_real_, 6))
      } else {
        expect_true(all(is.finite(out$statistics)))
      }
    }
  }
  expect_true(is.function(getS3method("summary", "agecraft_age")))
})

test_that("age summaries accept the standard data-frame forwarding arguments", {
  x <- age(c(1.2, 2.5, NA))
  out <- summary(data.frame(age = x))
  expect_s3_class(out, "table")
  expect_true(any(grepl("Mean", out)))
  expect_true(any(grepl("year", out)))
  info <- summary(x, maxsum = 1)
  expect_identical(info$statistics, summary(x)$statistics)
  expect_length(format(info), length(info))
})
