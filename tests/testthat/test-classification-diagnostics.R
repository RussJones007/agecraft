diagnostic_groups <- function(unit = "year") {
  g <- age_interval(c(10, 20), c(15, 25), unit = unit)
  names(g) <- c("First", "Second")
  g
}

capture_unmatched <- function(expr) {
  condition <- NULL
  withCallingHandlers(force(expr), agecraft_unmatched_warning = function(w) {
    condition <<- w
    invokeRestart("muffleWarning")
  })
  condition
}

test_that("default unmatched diagnostics separate domain gaps and missing input", {
  old <- options(agecraft.classify.unmatched = NULL)
  on.exit(options(old), add = TRUE)
  g <- diagnostic_groups()
  s <- age_scheme(g, "diagnostics", "Diagnostics", domain = c(0, 30), warn_incomplete = FALSE)
  a <- age(c(5, 12, 17, 25, 30, NA), unit = "year")
  for (classify in list(function() categorize_age(a, by = s),
                       function() classify_age_scheme(a, s))) {
    w <- capture_unmatched(classify())
    expect_s3_class(w, "agecraft_unmatched_warning")
    expect_identical(unname(w$counts), c(1L, 3L, 0L))
    expect_match(conditionMessage(w), "4 non-missing")
    expect_match(conditionMessage(w), "1 outside.*3 within")
  }
  # The same bands infer [10,25) without an explicit domain.
  w <- capture_unmatched(categorize_age(a, by = g))
  expect_identical(unname(w$counts), c(3L, 1L, 0L))
  expect_no_warning(categorize_age(age(c(NA_real_, NA_real_), unit = "year"), by = s))
  expect_no_warning(categorize_age(age(numeric(), unit = "year"), by = s))
})

test_that("diagnostic domains follow unit conversion and date classification", {
  old <- options(agecraft.classify.unmatched = "warn")
  on.exit(options(old), add = TRUE)
  g <- diagnostic_groups("day")
  s <- age_scheme(g, "days", "Days", domain = c(0, 30), warn_incomplete = FALSE)
  for (direction in c("age_to_group", "group_to_age")) {
    a <- age(c(5, 17, 30, NA) * 24, unit = "hour")
    w <- capture_unmatched(categorize_age(a, by = s, convert_units = direction))
    expect_identical(unname(w$counts), c(1L, 2L, 0L))
    w <- capture_unmatched(classify_age_scheme(a, s, convert_units = direction))
    expect_identical(unname(w$counts), c(1L, 2L, 0L))
  }
  birth <- as.Date("2020-01-01")
  expect_warning(w <- capture_unmatched(categorize_age_from_dates(birth, birth + c(5, 17, 30, NA), s)),
                 class = "agecraft_warning_missing_dates")
  expect_identical(unname(w$counts), c(1L, 2L, 0L))
})

test_that("interval containment failures are not described as point-age gaps", {
  old <- options(agecraft.classify.unmatched = "warn")
  on.exit(options(old), add = TRUE)
  g <- age_interval(by = c(0, 5, 10), unit = "day")
  observed <- age_interval(c(3, 9, NA_real_), c(7, 11, NA_real_), unit = "day")
  w <- capture_unmatched(categorize_age(observed, by = g))
  expect_identical(unname(w$counts), c(1L, 1L, 0L))
  expect_match(conditionMessage(w), "without a single containing category")
  expect_false(grepl("coverage gaps", conditionMessage(w)))
})

test_that("strict and allow modes preserve results and overlap policy", {
  old <- options(agecraft.classify.unmatched = "error")
  on.exit(options(old), add = TRUE)
  g <- diagnostic_groups()
  expect_error(categorize_age(age(17), by = g), class = "agecraft_unmatched_error")
  options(agecraft.classify.unmatched = "allow")
  expect_no_warning(result <- categorize_age(age(c(17, NA)), by = g))
  expect_true(all(is.na(result)))
  overlap <- age_interval(c(0, 5), c(20, 30), unit = "year")
  e <- tryCatch(categorize_age(age(c(10, 12, NA)), by = overlap), error = identity)
  expect_s3_class(e, "agecraft_multiple_match_error")
  expect_identical(e$count, 2L)
  expect_no_warning(categorize_age(age(10), by = overlap, multiple = "first"))
  options(agecraft.classify.unmatched = "warn")
  w <- capture_unmatched(categorize_age(1, by = age_interval()))
  expect_identical(unname(w$counts), c(0L, 0L, 1L))
})
