test_that("definition accessor preserves validated intervals and level mappings", {
  g <- age_interval(c(0, 1.5, 5), c(2, 5, Inf), unit = "day", sep = " to ")
  names(g) <- c("Young", "Middle", "Older")
  attr(g, "custom") <- "retained"
  expect_identical(age_intervals(g), g)
  expect_identical(age_intervals(age_interval()), age_interval())
  missing <- age_interval(c(0, NA), c(1, NA))
  expect_identical(age_intervals(missing), missing)
  group <- age_group(c("Young", NA), g)
  expect_identical(age_intervals(group), group_intervals(group))
  expect_identical(age_intervals(group[0]), age_intervals(group))
  expect_identical(age_intervals(droplevels(group)), group_intervals(droplevels(group)))
  empty <- age_group(character(), age_interval())
  expect_identical(age_intervals(empty), age_interval())
  s <- age_scheme(g, "test", "Test", type = "classification", warn_overlap = FALSE)
  expect_identical(age_intervals(s), scheme_intervals(s))
  expect_identical(age_intervals(s), g)
  expect_identical(names(s), names(unserialize(serialize(s, NULL))))
})

test_that("definition accessor validates without broadening compatibility wrappers", {
  g <- age_interval(0, Inf, unit = "year")
  names(g) <- "All"
  for (x in list(1:3, "0-4", factor("0-4"), age(1), NULL, list())) {
    expect_error(age_intervals(x), "x must be")
  }
  for (x in list(g, age_group("All", g), age_scheme(g, "test", "Test"))) {
    expect_error(age_intervals(x, unused = TRUE), "must be empty")
  }
  expect_error(group_intervals(g))
  expect_error(scheme_intervals(g))
  bad <- g
  attr(bad, "symbols") <- NULL
  expect_error(age_intervals(bad), "symbols")
  s <- unclass(age_scheme(g, "test", "Test"))
  attr(s$intervals, "symbols") <- NULL
  class(s) <- "agecraft_scheme"
  expect_error(age_intervals(s), "symbols")
  group <- age_group("All", g)
  attr(group, "intervals") <- NULL
  expect_error(age_intervals(group))
  for (cl in c("default", "agecraft_interval", "agecraft_group", "agecraft_scheme")) {
    expect_true(is.function(getS3method("age_intervals", cl)))
  }
  # Existing factor-based coercion remains conversion of labels, not extraction.
  group <- age_group("All", g)
  expect_null(attr(as_age_interval(group), "unit"))
})
