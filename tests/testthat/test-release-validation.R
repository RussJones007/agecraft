test_that("classification rejects invalid public inputs before matching", {
  bands <- age_interval(by = c(0, 5, Inf))
  for (bad in list("5", TRUE, list(5), as.Date("2020-01-01"))) {
    expect_error(categorize_age(bad, by = bands), "numeric or an interval")
  }
  for (bad in list(NA, c(TRUE, FALSE), 1, logical())) {
    expect_error(age_group(x = 1, by = bands, allow_approx = bad), "TRUE or FALSE")
  }
  for (bad in list(NULL, numeric(), NA_real_, "five")) {
    expect_error(categorize_age(1, by = bad), "by.*must|positive finite width")
  }
  expect_error(categorize_age("5", by = bands), "numeric or an interval")
  expect_error(categorize_age(as.Date("2020-01-01"), by = bands), "numeric or an interval")
  expect_error(categorize_age(as.POSIXct("2020-01-01", tz = "UTC"), by = bands),
               "numeric or an interval")
  expect_error(compare_age_intervals(1, bands), "x must be")
  expect_error(compare_age_intervals(bands, 1), "y must be")
  for (bad in list(NA, c(TRUE, FALSE), 1, logical())) {
    expect_error(compare_age_intervals(bands, bands, keep_empty = bad), "TRUE or FALSE")
  }
})

test_that("bare ivs observations and explicit interval metadata remain compatible", {
  raw <- ivs::iv(c(0, 5), c(5, Inf))
  bands <- as_age_interval(raw)
  expect_identical(categorize_age(raw, by = bands), categorize_age(bands, by = bands))
  expect_identical(format(raw), c("[0, 5)", "[5, Inf)"))
  expect_identical(summary(bands)[c("Min", "Max", "Unique_n")],
                   list(Min = 0, Max = Inf, Unique_n = 2L))
  named <- age_interval(0, 5, unit = "year")
  names(named) <- "Child"
  styled <- as_age_interval(named, below = "<", sep = " to ", above = " plus")
  expect_identical(names(styled), "Child")
  expect_identical(ivs::iv_start(styled), 0)
  expect_identical(ivs::iv_end(styled), 5)
  expect_identical(get_unit(styled), "year")
  expect_identical(get_symbols(styled), list(below = "<", sep = " to ", above = " plus"))
  expect_error(as_age_interval(named, unit = "day"), "explicit conversion")
  expect_error(as_age_interval(named, unit = NULL), "explicit conversion")
})

test_that("interval set operations satisfy independent membership identities", {
  set.seed(41003)
  for (iteration in seq_len(25L)) {
    starts <- sample(0:50, 12L, replace = TRUE) / 2
    ends <- starts + sample(1:20, 12L, replace = TRUE) / 2
    x <- age_interval(starts[1:6], ends[1:6], unit = "year")
    y <- age_interval(starts[7:12], ends[7:12], unit = "year")
    # Include every endpoint, immediate neighbors, and the space between them.
    points <- sort(unique(c(seq(0, 40, by = 0.25), starts, ends,
                            pmax(0, starts - 1e-10), ends - 1e-10)))
    contains <- function(intervals) {
      if (!length(intervals)) return(rep(FALSE, length(points)))
      rowSums(outer(points, ivs::iv_start(intervals), ">=") &
                outer(points, ivs::iv_end(intervals), "<")) > 0
    }
    in_x <- contains(x)
    in_y <- contains(y)
    expect_identical(contains(compare_age_intervals(x, y, "union")), in_x | in_y)
    expect_identical(contains(compare_age_intervals(x, y, "intersection")), in_x & in_y)
    expect_identical(contains(compare_age_intervals(x, y, "difference")), in_x & !in_y)
  }
})
