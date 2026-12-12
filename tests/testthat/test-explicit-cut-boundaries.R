test_that("numeric conversion uses only explicitly supplied boundaries", {
  for (cuts in list(c(0, 5, 18), c(0, 5, 18, Inf), c(2.5, 2.75, 8),
                   c(0, Inf), c(5, 19), c(0L, 5L, 18L))) {
    expected <- age_interval(breaks = cuts, unit = "day")
    expect_identical(as_age_interval(cuts, unit = "day"), expected)
    expect_length(as_age_interval(cuts), length(cuts) - 1L)
    expect_identical(ivs::iv_end(as_age_interval(cuts)), as.double(tail(cuts, -1)))
  }
  expect_length(as_age_interval(numeric()), 0)
  expect_length(as_age_interval(integer()), 0)
  for (cut in list(0, 18, 18L, Inf)) {
    expect_error(as_age_interval(cut), "at least two boundaries",
                 class = "agecraft_error_invalid_interval")
  }
  # Character labels specify completed ages, rather than a numeric cut vector.
  expect_identical(ivs::iv_start(as_age_interval("18")), 18)
  expect_identical(ivs::iv_end(as_age_interval("18")), 19)
})

test_that("numeric cuts and converted definitions agree at finite and infinite tops", {
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  ages <- c(NA, 0, 4.999, 5, 17.9, 18, 18.9, 19, 100)
  for (cuts in list(c(0, 5, 18), c(0, 5, 18, 19), c(0, 5, 18, Inf))) {
    expected <- categorize_age(ages, by = cuts, above.char = "+")
    definitions <- as_age_interval(cuts)
    expect_identical(categorize_age(ages, by = definitions), expected)
    expect_identical(categorize_age(ages, by = definitions, output = "interval"),
                     categorize_age(ages, by = cuts, output = "interval", above.char = "+"))
  }
  expect_identical(as.character(categorize_age(c(18, 18.9), by = c(0, 5, 18))),
                   c(NA_character_, NA_character_))
  expect_identical(as.character(categorize_age(c(18, 100), by = c(0, 5, 18, Inf))),
                   c("18 +", "18 +"))
  expect_true(is.ordered(categorize_age(18, by = c(0, 5, 18, Inf))))
})

test_that("only the primary ordinary classifier remains public", {
  retired <- paste0("age_cat_", "iv")
  expect_false(retired %in% getNamespaceExports("agecraft"))
  expect_false(exists(retired, envir = asNamespace("agecraft"), inherits = FALSE))
  registered <- getNamespaceInfo("agecraft", "S3methods")
  expect_false(any(registered[, 1] == retired))
  expect_identical(names(formals(categorize_age)),
                   c("ages", "lower", "upper", "by", "sep", "above.char", "multiple",
                     "convert_units", "allow_approx", "output"))
})
