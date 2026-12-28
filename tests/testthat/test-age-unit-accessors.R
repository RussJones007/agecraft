test_that("units methods use the existing generic and symbolic units", {
  expect_identical(environmentName(environment(base::units)), "base")
  for (unit in c("second", "minute", "hour", "day", "week", "month", "year")) {
    a <- age(c(1, NA, NaN), unit = unit)
    g <- age_interval(0, Inf, unit = unit)
    names(g) <- "All"
    xs <- list(
      a,
      a[0],
      g,
      g[0],
      age_interval(NA_real_, NA_real_, unit = unit),
      age_group(c("All", NA), g),
      age_scheme(g, "test", "Test")
    )
    expected <- base::units(units::as_units(unit))
    for (x in xs) {
      saved <- serialize(x, NULL)
      expect_s3_class(base::units(x), "symbolic_units")
      expect_identical(base::units(x), expected)
      expect_identical(serialize(x, NULL), saved)
    }
  }
  expect_identical(units(age(1, unit = "days")), units(age(1, unit = "day")))
  expect_identical(units(age_interval(unit = "yrs")), units(age(1, unit = "year")))
  expect_null(units(age_interval()))
  expect_null(units(age_group(character(), age_interval())))
  for (cl in c("agecraft_age", "agecraft_interval", "agecraft_group", "agecraft_scheme")) {
    expect_true(is.function(getS3method("units", cl)))
    expect_null(getS3method("units<-", cl, optional = TRUE))
  }
})

test_that("group units describe definitions and unusual labels remain inspectable", {
  g <- age_interval(by = c(0, 1, Inf), unit = "week")
  x <- categorize_age(age(c(2, 8), unit = "day"), by = g)
  expect_identical(attr(x, "units"), "day")
  expect_identical(units(x), units(g))
  for (label in c("unknown-time-coordinate", "year/day", "1", "meter")) {
    g <- age_interval(0, 5, unit = label)
    saved <- serialize(g, NULL)
    expect_silent(u <- units(g))
    expect_s3_class(u, "symbolic_units")
    expect_identical(serialize(g, NULL), saved)
    if (label %in% c("unknown-time-coordinate", "year/day")) {
      expect_identical(u$numerator, label)
    }
  }
  bad <- age_interval(0, 5)
  attr(bad, "symbols") <- NULL
  expect_error(units(bad), "symbols")
})
