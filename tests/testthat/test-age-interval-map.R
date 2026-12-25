test_that("mapping distinguishes exact aggregation from boundary crossings", {
  result <- map_age_intervals(c("0-4", "5-9", "10-14", "15-19"),
                              c("0-9", "10-17", "15-19"), unit = "year")
  m <- result$mapping
  expect_named(result, c("source", "target", "mapping"))
  expect_named(m, c("target_index", "target_label", "source_indices",
                    "contained_indices", "partial_indices", "exact_match_indices",
                    "uncovered", "complete", "overlaps", "exact_derivable", "status"))
  expect_identical(m$target_index, 1:3)
  expect_identical(m$source_indices, list(1:2, integer(), 4L))
  expect_identical(m$contained_indices, list(1:2, 3L, 4L))
  expect_identical(m$partial_indices, list(integer(), 4L, integer()))
  expect_identical(m$exact_match_indices, list(integer(), integer(), 4L))
  expect_identical(m$status, c("unique", "not_derivable", "unique"))
  expect_identical(m$exact_derivable, c(TRUE, FALSE, TRUE))
  expect_identical(m$complete, c(TRUE, FALSE, TRUE))
  expect_identical(m$overlaps, rep(FALSE, 3))
  expect_length(m$uncovered[[1]], 0L)
  expect_identical(m$uncovered[[2]], age_interval(15, 18, unit = "year"))
  expect_identical(result$source, as_age_interval(c("0-4", "5-9", "10-14", "15-19"), unit = "year"))
  expect_identical(result$target, as_age_interval(c("0-9", "10-17", "15-19"), unit = "year"))
})

test_that("overlapping candidates are independent of mapping uniqueness", {
  m <- map_age_intervals(c("0-4", "5-9", "0-9"), "0-9")$mapping
  expect_identical(m$status, "ambiguous")
  expect_true(m$exact_derivable)
  expect_true(m$complete)
  expect_true(m$overlaps)
  expect_identical(m$source_indices[[1]], integer())
  expect_identical(m$exact_match_indices[[1]], 3L)
  m <- map_age_intervals(c("0-4", "5-9", "2-7"), "0-9")$mapping
  expect_identical(m$status, "unique")
  expect_true(m$overlaps)
  expect_identical(m$source_indices[[1]], 1:2)
  m <- map_age_intervals(c("0-5", "4-9"), "0-9")$mapping
  expect_true(m$complete)
  expect_true(m$overlaps)
  expect_false(m$exact_derivable)
  expect_identical(m$status, "not_derivable")
  expect_length(m$uncovered[[1]], 0L)
  m <- map_age_intervals(c("0-4", "5-9", "5-14"), "0-9")$mapping
  expect_identical(m$source_indices[[1]], 1:2)
  expect_identical(m$partial_indices[[1]], 3L)
  expect_identical(m$status, "unique")
  expect_false(m$overlaps)
  m <- map_age_intervals(c("0-9", "0-9"), "0-9")$mapping
  expect_identical(m$status, "ambiguous")
  expect_identical(m$exact_match_indices[[1]], 1:2)
  expect_identical(m$source_indices[[1]], integer())
  # Multiple non-direct tilings, even with a common suffix.
  m <- map_age_intervals(c("0-1", "2-4", "0-2", "3-4", "5-9"), "0-9")$mapping
  expect_identical(m$status, "ambiguous")
  # The direct match is the sole path despite additional candidate overlaps.
  m <- map_age_intervals(c("0-9", "0-5", "4-9"), "0-9")$mapping
  expect_identical(m$source_indices[[1]], 1L)
})

test_that("gaps, open ends, fractional bounds and input ordering are preserved", {
  s <- age_interval(c(5, 0, 3), c(Inf, 2, 5), unit = "year")
  t <- age_interval(c(5, 0, 3), c(Inf, Inf, Inf), unit = "year")
  result <- map_age_intervals(s, t)
  expect_identical(result$source, s)
  expect_identical(result$target, t)
  m <- result$mapping
  expect_identical(m$source_indices, list(1L, integer(), c(1L, 3L)))
  expect_identical(m$uncovered[[2]], age_interval(2, 3, unit = "year"))
  expect_identical(m$status, c("unique", "not_derivable", "unique"))
  m <- map_age_intervals(c(0, 0.25, 0.5, Inf), c(0, 0.5, Inf), "year")$mapping
  expect_identical(m$source_indices, list(1:2, 3L))
  expect_identical(m$status, rep("unique", 2))
  x <- age_interval(c(0, 0.5 + .Machine$double.eps), c(0.5, 1))
  m <- map_age_intervals(x, c(0, 1))$mapping
  expect_false(m$exact_derivable)
  expect_identical(ivs::iv_start(m$uncovered[[1]]), 0.5)
  expect_identical(ivs::iv_end(m$uncovered[[1]]), 0.5 + .Machine$double.eps)
  # Touching intervals are not partial overlaps.
  m <- map_age_intervals(c(0, 5, 10), c(10, 15))$mapping
  expect_identical(m$partial_indices[[1]], integer())
  expect_identical(m$uncovered[[1]], age_interval(10, 15))
  expect_identical(map_age_intervals(c("0-4", "5+", "0+"), "0+")$mapping$status,
                   "ambiguous")
})

test_that("the unit contract is explicit and does not convert calendar coordinates", {
  s <- age_interval(by = c(0, 5, 10), unit = "years")
  expect_error(map_age_intervals(s, c(0, 10)), "incompatible units")
  expect_error(map_age_intervals(s, age_interval(0, 120, unit = "month")),
               "incompatible units")
  expect_error(map_age_intervals(age_interval(0, 7, unit = "day"),
                                 age_interval(0, 1, unit = "week")), "incompatible units")
  expect_error(map_age_intervals(s, c(0, 10), "month"), "conflicts")
  expect_error(map_age_intervals(s, c(0, 10), c("year", "year")), "one time-unit")
  expect_error(map_age_intervals(age_interval(0, 1, unit = "kg"),
                                 age_interval(0, 1, unit = "kg")), "Unsupported age unit")
  result <- map_age_intervals(s, c(0, 10), "yr")
  expect_identical(result$source, s)
  expect_identical(result$target, age_interval(0, 10, unit = "year"))
  expect_identical(result$mapping$uncovered[[1]], age_interval(unit = "year"))
  expect_identical(map_age_intervals(c(0, 5), c(0, 5))$mapping$status, "unique")
})

test_that("mapping uses interval definitions, including unused group levels", {
  s <- as_age_interval(c("0-4", "5-9"), unit = "year")
  names(s) <- c("First", "Second")
  t <- age_interval(0, 10, unit = "year")
  names(t) <- "Combined"
  ss <- age_scheme(s, "source", "Source scheme")
  tt <- age_scheme(t, "target", "Target scheme")
  result <- map_age_intervals(ss, tt)
  expect_identical(result$source, interval_definitions(ss))
  expect_identical(result$target, interval_definitions(tt))
  expect_identical(result$mapping$target_label, "Combined")
  expect_identical(result$mapping$source_indices[[1]], 1:2)
  g <- categorize_age(age(2, unit = "year"), by = ss)
  expect_length(g, 1L)
  expect_identical(map_age_intervals(g, tt), result)
  expect_identical(map_age_intervals(ss, categorize_age(age(2, unit = "year"), by = tt)),
                   result)
  r <- map_age_intervals(c(first = "0-4", second = "5-9"),
                         c(total = "0-9"), "year")
  expect_identical(names(r$source), c("first", "second"))
  expect_identical(names(r$target), "total")
  expect_identical(r$mapping$target_label, "total")
  # Names are labels, never keys, even for distinct target intervals.
  t <- age_interval(by = c(0, 5, 10))
  names(t) <- c("Repeated", "Repeated")
  m <- map_age_intervals(c(0, 5, 10), t)$mapping
  expect_identical(m$target_label, rep("Repeated", 2))
  expect_identical(m$source_indices, list(1L, 2L))
})

test_that("empty definitions have a typed result and invalid inputs are rejected", {
  r <- map_age_intervals(character(), c("0-9"), "year")
  expect_length(r$source, 0)
  expect_identical(r$mapping$source_indices[[1]], integer())
  expect_identical(r$mapping$uncovered[[1]], age_interval(0, 10, unit = "year"))
  expect_identical(r$mapping$status, "not_derivable")
  r <- map_age_intervals(c(0, 5), numeric())
  expect_equal(nrow(r$mapping), 0)
  expect_identical(r$mapping$source_indices, list())
  expect_identical(r$mapping$status, character())
  expect_equal(nrow(map_age_intervals(numeric(), character())$mapping), 0)
  expect_error(map_age_intervals(c(0, NA_real_), c(0, 5)), "missing")
  expect_error(map_age_intervals(c("0-4", NA_character_), c(0, 5)), "missing")
  expect_error(map_age_intervals(age_interval(NA_real_, NA_real_), c(0, 5)), "missing")
  expect_error(map_age_intervals(c(0, 5), age_interval(NA_real_, NA_real_)), "missing")
  expect_error(map_age_intervals(5, c(0, 5)), "at least two")
  expect_error(map_age_intervals(c(5, 0), c(0, 5)), "increasing")
  expect_error(map_age_intervals(c("invalid"), c(0, 5)), "malformed")
  expect_error(map_age_intervals(NULL, c(0, 5)), "Supply")
  expect_error(map_age_intervals(age(5), c(0, 5)), "Supply")
  expect_error(map_age_intervals(as.Date("2026-01-01"), c(0, 5)), "Supply")
  expect_error(map_age_intervals(matrix(0:3, 2), c(0, 5)), "Supply")
})

test_that("path classification agrees with independent exhaustive subsets", {
  set.seed(4271)
  for (trial in seq_len(120)) {
    n <- sample(1:8, 1)
    starts <- sample(0:6, n, replace = TRUE)
    ends <- starts + sample(1:5, n, replace = TRUE)
    lower <- sample(0:3, 1)
    upper <- lower + sample(1:7, 1)
    valid <- list()
    for (mask in seq_len(2^n - 1L)) {
      indices <- which(as.logical(intToBits(mask)[seq_len(n)]))
      ord <- indices[order(starts[indices], ends[indices])]
      if (starts[ord[1]] == lower && ends[tail(ord, 1)] == upper &&
          all(head(ends[ord], -1) == tail(starts[ord], -1))) {
        valid[[length(valid) + 1L]] <- indices
      }
    }
    m <- map_age_intervals(age_interval(starts, ends), c(lower, upper))$mapping
    expect_identical(m$status, c("not_derivable", "unique", "ambiguous")[min(2L, length(valid)) + 1L])
    expect_identical(m$exact_derivable, length(valid) > 0L)
    expect_identical(m$source_indices[[1]], if (length(valid) == 1L) valid[[1]] else integer())
  }
})
