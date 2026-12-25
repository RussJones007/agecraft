test_that("definition accessor preserves validated intervals and level mappings", {
  g <- age_interval(c(0, 1.5, 5), c(2, 5, Inf), unit = "day", sep = " to ")
  names(g) <- c("Young", "Middle", "Older")
  attr(g, "custom") <- "retained"
  expect_identical(interval_definitions(g), g)
  expect_identical(interval_definitions(age_interval()), age_interval())
  missing <- age_interval(c(0, NA), c(1, NA))
  expect_identical(interval_definitions(missing), missing)
  group <- age_group(c("Young", NA), g)
  expect_identical(interval_definitions(group), g)
  expect_identical(interval_definitions(group[0]), interval_definitions(group))
  expect_identical(interval_definitions(droplevels(group)), g[1])
  empty <- age_group(character(), age_interval())
  expect_identical(interval_definitions(empty), age_interval())
  s <- age_scheme(g, "test", "Test", allow_overlap = TRUE, warn_overlap = FALSE)
  expect_identical(interval_definitions(s), g)
  expect_identical(names(s), names(unserialize(serialize(s, NULL))))
})

test_that("definition accessor validates inputs and rejects unused arguments", {
  g <- age_interval(0, Inf, unit = "year")
  names(g) <- "All"
  for (x in list(1:3, "0-4", factor("0-4"), age(1), NULL, list())) {
    expect_error(interval_definitions(x), "x must be")
  }
  for (x in list(g, age_group("All", g), age_scheme(g, "test", "Test"))) {
    expect_error(interval_definitions(x, unused = TRUE), "must be empty")
  }
  bad <- g
  attr(bad, "symbols") <- NULL
  expect_error(interval_definitions(bad), "symbols")
  s <- unclass(age_scheme(g, "test", "Test"))
  attr(s$intervals, "symbols") <- NULL
  class(s) <- "agecraft_scheme"
  expect_error(interval_definitions(s), "symbols")
  group <- age_group("All", g)
  attr(group, "intervals") <- NULL
  expect_error(interval_definitions(group))
  for (cl in c("default", "agecraft_interval", "agecraft_group", "agecraft_scheme")) {
    expect_true(is.function(getS3method("interval_definitions", cl)))
  }
  # Existing factor-based coercion remains conversion of labels, not extraction.
  group <- age_group("All", g)
  expect_null(attr(as_age_interval(group), "unit"))
})

test_that("the renamed accessor replaces the former public generic", {
  exports <- getNamespaceExports("agecraft")
  expect_true("interval_definitions" %in% exports)
  expect_false("age_intervals" %in% exports)
  expect_false(exists("age_intervals", envir = asNamespace("agecraft"), inherits = FALSE))
})

test_that("the generic replaces both class-specific definition accessors", {
  for (name in c("group_intervals", "scheme_intervals")) {
    expect_false(name %in% getNamespaceExports("agecraft"))
    expect_false(exists(name, envir = asNamespace("agecraft"), inherits = FALSE))
  }
})
