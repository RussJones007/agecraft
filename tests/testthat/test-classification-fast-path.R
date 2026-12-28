test_that("disjoint numeric matching agrees with ivs at exact boundaries and gaps", {
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  set.seed(20261210)
  for (iteration in seq_len(100L)) {
    n <- sample(1:30, 1)
    start <- cumsum(sample(1:5, n, replace = TRUE)) / 3
    end <- c(start[-1], Inf)
    # Some definitions have small gaps; others have exactly adjacent ends.
    if (iteration %% 2L) {
      end[-n] <- end[-n] - 1e-12
    }
    ordering <- sample.int(n)
    g <- age_interval(start[ordering], end[ordering], unit = "year")
    names(g) <- paste0("Band ", ordering)
    before <- g
    values <- c(
      runif(100, 0, max(start) + 5),
      start,
      end,
      start - 1e-12,
      start + 1e-12,
      NA_real_,
      NaN,
      -1,
      Inf
    )
    expected <- ivs::iv_locate_between(values, g)
    actual <- agecraft:::age_interval_locations(values, g)
    expect_identical(actual$needles, expected$needles)
    expect_identical(actual$haystack, expected$haystack)
    expect_identical(g, before)
  }
})

test_that("general matching retains ivs behavior for other interval relationships", {
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  definitions <- list(
    age_interval(c(0, 0, 3), c(10, 10, 4)),
    age_interval(c(0, NA_real_), c(5, NA_real_)),
    age_interval()
  )
  for (g in definitions) {
    values <- c(0, 3, 5, 10, NA_real_)
    expected <- ivs::iv_locate_between(values, g)
    actual <- agecraft:::age_interval_locations(values, g)
    expect_identical(actual$needles, expected$needles)
    expect_identical(actual$haystack, expected$haystack)
  }
  g <- age_interval(c(0, 5), c(5, 10))
  observed <- age_interval(c(0, 3, 9, NA_real_), c(5, 7, 11, NA_real_))
  expected <- ivs::iv_locate_overlaps(observed, g, type = "within")
  actual <- agecraft:::age_interval_locations(observed, g)
  expect_identical(actual$needles, expected$needles)
  expect_identical(actual$haystack, expected$haystack)
  expect_length(agecraft:::age_interval_locations(numeric(), g)$needles, 0L)
})
