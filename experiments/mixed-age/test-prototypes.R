library(testthat)
source("prototypes.R")

test_that("constructors validate and preserve reporting units", {
  for (f in list(attr_age, record_age, adaptive_age)) {
    expect_equal(mixed_values(f(c(0, NA, .5), "year")), c(0, NA, .5))
    expect_equal(mixed_codes(f(c(0, NA), c("day", "year"))), c(4L, 7L))
    expect_length(mixed_values(f()), 0)
    expect_error(f(-1))
    expect_error(f(Inf))
    expect_error(f(1, "fortnight"))
    expect_error(f(double(), "invalid"))
    expect_error(f(double(), NA_character_))
    expect_error(f(1, NA_character_))
    expect_error(f(1:3, c("day", "year")))
  }
})
test_that("attribute operations synchronize units", {
  x <- attr_age(c(1, 2, 3), c("day", "week", "year"))
  expect_equal(mixed_codes(x[c(3, 1)]), c(7L, 4L))
  expect_equal(mixed_codes(c(x, x)), rep(c(4L, 5L, 7L), 2))
  x[1:2] <- attr_age(9, "hour")
  expect_equal(mixed_values(x), c(9, 9, 3))
  expect_equal(mixed_codes(x), c(3L, 3L, 7L))
  expect_true(is.na(mixed_values(x[NA_integer_])))
})
test_that("record operations preserve fields and report identity", {
  for (storage in c("raw", "integer")) {
    x <- record_age(c(1, 7, NA), c("week", "day", "day"), storage)
    expect_equal(mixed_codes(vctrs::vec_slice(x, c(2, 1))), c(4L, 5L))
    expect_length(vctrs::vec_c(x, x), 6)
    y <- vctrs::vec_assign(x, 1:2, vctrs::vec_slice(x, 2:1))
    expect_equal(mixed_codes(y), c(4L, 5L, 4L))
    expect_length(vctrs::vec_recycle(x[1], 10), 10)
    expect_false(vctrs::vec_equal(x[1], x[2]))
    expect_equal(is.na(x), c(FALSE, FALSE, TRUE))
    expect_true(vctrs::vec_equal(x[3], record_age(NA_real_, "year", storage), na_equal = TRUE))
    expect_error(vctrs::vec_order(x), "context")
    expect_equal(
      mixed_columns(from_columns(mixed_columns(x), function(v, u) record_age(v, u, storage))),
      mixed_columns(x)
    )
  }
})
test_that("adaptive storage expands and reslices correctly", {
  expect_equal(attr(adaptive_age(1:1000, "year"), "mode"), "scalar")
  x <- adaptive_age(1:1000, rep(c("day", "year"), each = 500))
  expect_equal(attr(x, "mode"), "rle")
  expect_equal(mixed_codes(x[c(501, 1)]), c(7L, 4L))
  expect_equal(attr(adaptive_age(1:1000, rep(c("day", "year"), 500)), "mode"), "raw")
})
test_that("exact fixed comparison and calendar ambiguity stay distinct", {
  expect_equal(mixed_compare(record_age(c(7, 28), "day"), record_age(c(1, 4), "week")), c(0L, 0L))
  for (pair in list(c(30, 1), c(365, 1))) {
    expect_error(mixed_compare(record_age(pair[1], "day"), record_age(pair[2], "month")), "context")
  }
  expect_error(mixed_compare(record_age(12, "month"), record_age(1, "year")), "context")
  expect_error(mixed_compare(record_age(6, "month"), record_age(.5, "year")), "context")
  expect_error(normalize_mixed(record_age(365, "day"), "year"))
  expect_s3_class(normalize_mixed(record_age(365, "day"), "year", TRUE), "agecraft_age")
  set.seed(2)
  d <- sample(0:100000, 1000, TRUE)
  expect_equal(mixed_compare(record_age(d, "week"), record_age(d * 7, "day")), rep(0L, 1000))
  x <- record_age(d, "day")
  expect_equal(
    as.numeric(normalize_mixed(record_age(as.numeric(normalize_mixed(x, "hour")), "hour"), "day")),
    as.double(d)
  )
  expect_true(.1 + .2 != .3) # representation error, not calendar ambiguity
})
test_that("context intervals and direct engine agree on boundaries", {
  s <- mixed_scheme()
  for (policy in c("mar1", "feb28")) {
    for (date in c("2020-02-29", "2021-01-31", "2019-12-31")) {
      birth <- as.Date(date)
      boundaries <- unlist(boundary_days(s, birth, policy))
      refs <- as.Date(c(boundaries[1:8] - 1, boundaries[1:8], boundaries[1:8] + 1, NA), origin = "1970-01-01")
      r <- classify_dates_r(birth, refs, s, policy)
      cpp <- mixed_classify_cpp(
        rep(as.numeric(birth), length(refs)),
        as.numeric(refs),
        s$value,
        s$code,
        policy == "mar1"
      )
      expect_equal(cpp, r)
      expect_equal(suppressWarnings(classify_staged(birth, refs, s, policy)), r)
      iv <- context_intervals(s, birth, policy)
      expect_equal(ivs::iv_end(iv[-length(iv)]), ivs::iv_start(iv[-1]))
      expect_length(ivs::iv_groups(iv), 1)
    }
  }
  expect_error(context_intervals(mixed_scheme(c(30, 1), c("day", "month")), as.Date("2021-02-01")), "ordered")
  expect_error(mixed_scheme(c(-1, Inf), "day"))
  expect_error(mixed_scheme(c(0, .5, Inf), "year"))
  expect_equal(unserialize(serialize(s, NULL)), s)
  expect_equal(classify_dates_r(as.Date(character()), as.Date("2020-01-01")), integer())
  set.seed(3)
  b <- as.Date("1980-01-01") + sample(0:15000, 1000, TRUE)
  r <- b + sample(0:40000, 1000, TRUE)
  expect_equal(mixed_classify_cpp(as.numeric(b), as.numeric(r), s$value, s$code), classify_dates_r(b, r))
  expect_equal(classify_staged(b, r), classify_dates_r(b, r))
})

test_that("illustrative scheme is ordered through a full Gregorian cycle", {
  birth <- seq(as.Date("2000-01-01"), as.Date("2399-12-31"), by = "day")
  s <- mixed_scheme()
  # Native engine validates every boundary, even when reference is birth.
  expect_equal(
    mixed_classify_cpp(as.numeric(birth), as.numeric(birth), s$value, s$code),
    rep(1L, length(birth))
  )
  expect_equal(
    mixed_classify_cpp(as.numeric(birth), as.numeric(birth), s$value, s$code, FALSE),
    rep(1L, length(birth))
  )
})
test_that("context coverage, combination and domains reuse ivs", {
  iv <- context_intervals(mixed_scheme(), as.Date("2020-02-29"))
  expect_equal(ivs::iv_start(ivs::iv_span(iv)), as.numeric(as.Date("2020-02-29")))
  expect_equal(ivs::iv_end(ivs::iv_span(iv)), Inf)
  expect_length(ivs::iv_set_complement(iv), 0)
  expect_equal(ivs::iv_set_union(iv[1:4], iv[5:8]), ivs::iv_groups(iv))
})

test_that("materialized mixed staging matches direct dates", {
  b <- as.Date(c("2020-02-29", "2021-01-31", "2000-01-01", NA))
  r <- as.Date(c("2021-02-28", "2021-07-31", "2026-01-01", "2020-01-01"))
  expect_equal(classify_mixed_staged(b, r), classify_dates_r(b, r))
})

test_that("fixed schemes normalize exactly and ambiguous schemes reject implicit ordering", {
  s <- mixed_scheme(c(0, 7, 4, Inf), c("day", "day", "week", "day"))
  iv <- fixed_scheme_intervals(s)
  expect_equal(ivs::iv_start(iv), c(0, 604800, 2419200))
  expect_error(fixed_scheme_intervals(mixed_scheme()), "context")
  expect_error(mixed_compare(record_age(365, "day"), record_age(1, "year")), "context")
  expect_equal(mixed_compare(record_age(NA_real_, "day"), record_age(1, "year")), NA_integer_)
  # Calendar ambiguity persists even where a nominal factor is rational.
  b <- as.Date("2020-02-29")
  twelve <- unlist(boundary_days(mixed_scheme(c(12, Inf), "month"), b))[1]
  one <- unlist(boundary_days(mixed_scheme(c(1, Inf), "year"), b))[1]
  expect_equal(one - twelve, 1)
  expect_error(mixed_compare(record_age(30, "day"), record_age(1, "month")), "context")
})


test_that("native mixed boundaries reject calendar overflow", {
  s <- mixed_scheme(c(0, 70000, Inf), "year")
  expect_error(
    mixed_classify_cpp(as.numeric(as.Date("2020-01-01")), as.numeric(as.Date("2020-01-01")), s$value, s$code),
    "calendar range"
  )
})

test_that("fixed membership retains sub-boundary fractional precision", {
  s <- mixed_scheme(c(0, 7, 28, Inf), "day")
  iv <- fixed_scheme_intervals(s)
  x <- record_age(c(7 - 1e-10, 7, 7 + 1e-10, 28), "day")
  result <- agecraft::categorize_age(normalize_mixed(x, "second"), by = iv)
  expect_equal(as.integer(result), c(1L, 2L, 2L, 3L))
})

test_that("context coordinates support ivs sorting and internal gaps", {
  iv <- context_intervals(mixed_scheme(), as.Date("2020-02-29"))
  expect_equal(vctrs::vec_sort(iv[8:1]), iv)
  gap <- ivs::iv_set_complement(iv[-2])
  expect_length(gap, 1)
  expect_equal(ivs::iv_start(gap), ivs::iv_start(iv[2]))
  expect_equal(ivs::iv_end(gap), ivs::iv_end(iv[2]))
})
