test_that("overlap detection respects exact half-open boundaries", {
  expect_false(has_overlaps(age_interval()))
  expect_false(has_overlaps(age_interval(0, Inf)))
  expect_false(has_overlaps(age_interval(c(NA_real_, NA_real_), c(NA_real_, NA_real_))))
  expect_false(has_overlaps(age_interval(c(5, 0), c(Inf, 5))))
  expect_false(has_overlaps(age_interval(c(0, 5 + 1e-12), c(5, 10))))
  expect_true(has_overlaps(age_interval(c(0, 5 - 1e-12), c(5, 10))))
  expect_true(has_overlaps(age_interval(c(0, 0), c(5, 5))))
  expect_true(has_overlaps(age_interval(c(0, 1, 3), c(Inf, 2, 4))))
  x <- age_interval(c(3, NA_real_, 0), c(5, NA_real_, 4), unit = "year")
  names(x) <- c("Late", NA_character_, "Early")
  original <- x
  expect_true(has_overlaps(x))
  expect_identical(x, original)
  expect_error(has_overlaps(x, unused = TRUE), "empty")
  bad <- x
  attr(bad, "symbols") <- NULL
  expect_error(has_overlaps(bad), "symbols")
  expect_error(has_overlaps(1:3), "no applicable method")
})

test_that("scheme overlap detection agrees with its interval collection", {
  for (overlap in c(FALSE, TRUE)) {
    x <- age_interval(c(0, if (overlap) 3 else 5), c(5, 10), unit = "year")
    names(x) <- c("First", "Second")
    scheme <- age_scheme(
      warn_overlap = FALSE,
      warn_incomplete = FALSE,
      x,
      "example",
      "Example",
      allow_overlap = TRUE
    )
    expect_identical(has_overlaps(scheme), overlap)
    expect_identical(has_overlaps(scheme), summary(scheme)$overlaps)
    expect_error(has_overlaps(scheme, unused = TRUE), "empty")
    invalid <- unclass(scheme)
    invalid$intervals <- "invalid"
    class(invalid) <- "agecraft_scheme"
    expect_error(has_overlaps(invalid), "age_interval")
  }
})

test_that("overlap detection agrees with an independent pairwise oracle", {
  set.seed(1301)
  for (i in seq_len(100)) {
    starts <- sample(0:30, sample(0:20, 1), replace = TRUE) / 3
    ends <- starts + sample(1:15, length(starts), replace = TRUE) / 3
    pairs <- which(upper.tri(matrix(FALSE, length(starts), length(starts))), arr.ind = TRUE)
    expected <- any(
      starts[pairs[, 1]] < ends[pairs[, 2]] &
        starts[pairs[, 2]] < ends[pairs[, 1]]
    )
    expect_identical(has_overlaps(age_interval(starts, ends)), expected)
  }
})
