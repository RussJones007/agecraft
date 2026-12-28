coverage_intervals <- function(start, end) {
  g <- age_interval(start, end, unit = "year")
  names(g) <- paste0("G", seq_along(start))
  g
}

test_that("Boolean overlap respects exact half-open endpoints", {
  cases <- list(
    list(c(0, 1), c(1, 2), FALSE),
    list(c(0, 1), c(2, 3), TRUE),
    list(c(0, 1, 3), c(10, 2, 4), TRUE),
    list(c(0, 0), c(1, 1), TRUE),
    list(c(2, 0, 1), c(3, 1, 2), FALSE),
    list(c(0, 0.5 + 2^-50), c(0.5, 1), FALSE),
    list(c(0, 0.5 - 2^-50), c(0.5, 1), TRUE),
    list(c(1, 0), c(Inf, 1), FALSE),
    list(c(0, 2), c(Inf, Inf), TRUE),
    list(0, Inf, FALSE)
  )
  for (case in cases) {
    g <- coverage_intervals(case[[1]], case[[2]])
    before <- g
    assessment <- agecraft:::age_scheme_coverage(g, NULL)
    expect_identical(assessment$overlaps, case[[3]])
    expect_identical(assessment$domain, c(min(case[[1]]), max(case[[2]])))
    expect_identical(assessment$covered, length(assessment$gaps) == 0L)
    expect_identical(g, before)
    if (case[[3]]) {
      expect_error(age_scheme(g, "p", "Partition"), "intervals must not overlap when allow_overlap is FALSE")
    } else {
      expect_s3_class(age_scheme(g, "p", "Partition"), "agecraft_scheme")
    }
    expect_s3_class(
      age_scheme(
        warn_overlap = FALSE,
        warn_incomplete = FALSE,
        g,
        "c",
        "Classification",
        allow_overlap = TRUE
      ),
      "agecraft_scheme"
    )
  }
})

test_that("sorted overlap agrees with an independent pairwise oracle", {
  set.seed(601)
  for (iteration in seq_len(100)) {
    n <- sample.int(12, 1)
    start <- sample(0:30, n, replace = TRUE) / 4
    end <- start + sample(1:40, n, replace = TRUE) / 8
    if (iteration %% 5 == 0) {
      end[sample.int(n, 1)] <- Inf
    }
    expected <- FALSE
    if (n > 1) {
      for (i in seq_len(n - 1L)) {
        for (j in seq.int(i + 1L, n)) {
          expected <- expected || (start[i] < end[j] && start[j] < end[i])
        }
      }
    }
    g <- coverage_intervals(start, end)
    expect_identical(agecraft:::age_scheme_coverage(g, NULL)$overlaps, expected)
  }
})

test_that("coverage and completeness retain exact gaps and infinite domains", {
  g <- coverage_intervals(c(1, 0, 0.5 + 2^-50), c(Inf, 0.5, 1))
  s <- age_scheme(warn_overlap = FALSE, warn_incomplete = FALSE, g, "gapped", "Gapped", domain = c(0, Inf))
  info <- summary(s)
  expect_false(info$complete)
  expect_false(info$overlaps)
  expect_identical(ivs::iv_start(info$gaps), 0.5)
  expect_identical(ivs::iv_end(info$gaps), 0.5 + 2^-50)
  expect_false(s$complete)
  adjacent <- coverage_intervals(c(1, 0), c(Inf, 1))
  complete <- age_scheme(adjacent, "complete", "Complete", domain = c(0, Inf))
  expect_true(summary(complete)$complete)
  expect_length(summary(complete)$gaps, 0)
  expect_error(age_scheme(adjacent, "wrong", "Wrong", domain = c(0, 2)), "intervals must lie within domain")
  expect_true(age_scheme(adjacent, "inferred", "Inferred")$complete)
})

test_that("assessment preserves category order and classification memberships", {
  g <- coverage_intervals(c(2, 0, 1), c(Inf, 1, 2))
  s <- age_scheme(g, "ordered", "Ordered", domain = c(0, Inf))
  a <- age(c(0, 1, 2, NA), unit = "year")
  expect_identical(interval_definitions(s), g)
  expect_identical(classify_age_scheme(a, s)$group_index, c(2L, 3L, 1L, NA_integer_))
  expect_identical(categorize_age(a, by = s), categorize_age(a, by = g))
  overlapping <- coverage_intervals(c(1, 0, 0), c(2, 3, 3))
  s <- age_scheme(
    warn_overlap = FALSE,
    warn_incomplete = FALSE,
    overlapping,
    "overlap",
    "Overlap",
    allow_overlap = TRUE,
    domain = c(0, 3)
  )
  expect_true(summary(s)$overlaps)
  expect_true(summary(s)$complete)
  expect_identical(classify_age_scheme(age(1, unit = "year"), s)$group_index, 1:3)
  expect_identical(interval_definitions(s), overlapping)
  result <- withVisible(validate_age_scheme(s))
  expect_false(result$visible)
  expect_identical(result$value, s)
})

test_that("all four coverage states distinguish partitions from validation policy", {
  cases <- list(
    list(start = c(0, 5), end = c(5, 10), complete = TRUE, overlaps = FALSE),
    list(start = c(0, 6), end = c(5, 10), complete = FALSE, overlaps = FALSE),
    list(start = c(0, 4), end = c(6, 10), complete = TRUE, overlaps = TRUE),
    list(start = c(0, 3, 8), end = c(5, 6, 10), complete = FALSE, overlaps = TRUE)
  )
  for (case in cases) {
    g <- coverage_intervals(case$start, case$end)
    s <- age_scheme(
      warn_overlap = FALSE,
      warn_incomplete = FALSE,
      g,
      "states",
      "Coverage states",
      allow_overlap = TRUE
    )
    info <- summary(s)
    expect_identical(info$domain, c(0, 10))
    expect_true(info$domain_inferred)
    expect_identical(info$complete, case$complete)
    expect_identical(info$complete, case$complete)
    expect_identical(info$overlaps, case$overlaps)
    expect_identical(has_overlaps(s), case$overlaps)
    expect_identical(info$complete && !info$overlaps, case$complete && !case$overlaps)
    expect_false(any(c("overlaps", "partition") %in% names(s)))
    saved <- serialize(s, NULL)
    for (field in c("complete", "overlaps", "partition")) {
      expect_error(s[[field]] <- TRUE, "calculated|known scheme fields")
    }
    expect_identical(serialize(s, NULL), saved)
  }
})

test_that("summary performs one coverage assessment while validating", {
  g <- coverage_intervals(c(0, 1), c(1, 2))
  s <- age_scheme(g, "summary", "Summary", domain = c(0, 2))
  calls <- 0L
  original <- agecraft:::interval_scheme_coverage
  local_mocked_bindings(
    interval_scheme_coverage = function(...) {
      calls <<- calls + 1L
      original(...)
    },
    .package = "agecraft"
  )
  expect_true(summary(s)$complete)
  expect_identical(calls, 1L)
})
