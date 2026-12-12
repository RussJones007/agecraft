test_that("interval summaries distinguish internal coverage from intended domains", {
  cases <- list(adjacent = list(c(0, 5), c(5, 10), FALSE, FALSE),
                gaps = list(c(5, 15), c(10, 20), FALSE, TRUE),
                overlap = list(c(0, 4), c(5, 10), TRUE, FALSE),
                nested = list(c(0, 2), c(10, 4), TRUE, FALSE),
                duplicate = list(c(0, 0), c(5, 5), TRUE, FALSE),
                fractional = list(c(0, .5), c(.25, Inf), FALSE, TRUE))
  for (case in cases) {
    g <- age_interval(case[[1]], case[[2]], unit = "year")
    names(g) <- paste0("Band", seq_along(g))
    saved <- serialize(g, NULL)
    out <- summary(g)
    expect_s3_class(out, "agecraft_summary_interval")
    expect_identical(out$Min, min(case[[1]]))
    expect_identical(out$Max, max(case[[2]]))
    expect_identical(out$overlaps, case[[3]])
    expect_identical(out$has_gaps, case[[4]])
    expect_identical(out$open_ended, any(is.infinite(case[[2]])))
    expect_identical(out$unit, "year")
    expect_identical(out$Unique_n, length(unique(g)))
    expect_identical(summary(g[2:1]), out)
    expect_identical(serialize(g, NULL), saved)
  }
  out <- summary(age_interval(c(5, 15), c(10, 20)))
  expect_identical(out$gaps, ivs::iv(10, 15))
  expect_null(out$unit)
  expect_output(print(out), "Internal gaps: TRUE")
  expect_identical(print(out), out)
  expect_error(summary(age_interval(), unused = TRUE), "must be empty")
})

test_that("missing intervals do not create infinite extrema or coverage claims", {
  for (g in list(age_interval(), age_interval(rep(NA_real_, 2), rep(NA_real_, 2)))) {
    out <- summary(g)
    expect_identical(out$n_intervals, length(g))
    expect_equal(out$n_nonmissing, 0)
    expect_true(is.na(out$Min))
    expect_true(is.na(out$Max))
    expect_false(out$overlaps)
    expect_false(out$has_gaps)
    expect_false(out$open_ended)
    expect_length(out$gaps, 0)
  }
  g <- age_interval(c(0, NA, 5), c(5, NA, Inf))
  out <- summary(g)
  expect_identical(out$Min, 0)
  expect_identical(out$Max, Inf)
  expect_equal(out$n_missing, 1)
  expect_equal(out$n_nonmissing, 2)
  raw <- ivs::iv(c(0, 5), c(5, Inf))
  expect_identical(summary(raw), c(Min = 0, Max = Inf, Unique_n = 2))
  expect_true(is.function(getS3method("summary", "agecraft_interval")))
})

test_that("interval summary formatting is bounded and supports data frames", {
  x <- age_interval(c(0, 5, NA), c(1, Inf, NA), unit = "year")
  info <- summary(x, digits = 2, maxsum = 1)
  expect_length(format(info), length(info))
  expect_identical(unname(format(info)["gaps"]), "1 interval(s)")
  expect_s3_class(summary(data.frame(interval = x)), "table")
  expect_error(summary(x, digits = 0))
})
