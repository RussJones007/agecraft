test_that("age invariants are enforced through construction, restore and cast", {
  expect_identical(age(0), age(0L))
  expect_identical(as.numeric(age(NA_real_)), NA_real_)
  for (value in c(-1, -0.001, Inf, -Inf)) {
    expect_error(age(value), "nonnegative and finite")
    expect_error(vctrs::vec_restore(value, age()), "nonnegative and finite")
    corrupt <- vctrs::new_vctr(value, unit = "year", class = "agecraft_age")
    expect_error(vctrs::vec_cast(corrupt, age()), "nonnegative and finite")
  }
  expect_identical(vctrs::vec_restore(c(0, 0.25, NA), age(unit = "day")),
                   age(c(0, 0.25, NA), unit = "day"))
})


test_that("numeric offsets preserve age semantics and vector sizes", {
  x <- age(c(a = 25.25, b = NA_real_), unit = "year")
  expect_identical(x + 1, age(c(a = 26.25, b = NA_real_)))
  expect_identical(1L + x, x + 1)
  expect_identical(x - 25.25, age(c(a = 0, b = NA_real_)))
  expect_identical(x + (-1), x - 1)
  expect_identical(age(25) + 1, age(26))
  expect_error(age(0) - 1, "nonnegative")
  expect_error(age(0) + (-1), "nonnegative")
  expect_identical(age() + 1, age())
  expect_identical(1 + age(), age())
  expect_identical(age(1) - numeric(), age())
  expect_identical(age(1) + c(1L, 2L), age(c(2, 3)))
  expect_error(age(1:2) + 1:3, class = "vctrs_error_incompatible_size")
  expect_identical(age(NA_real_) + NA_real_, age(NA_real_))
  for (offset in c(Inf, -Inf)) expect_error(x + offset, "finite")
  expect_error(x + TRUE, class = "vctrs_error_incompatible_op")
  expect_error(vctrs::vec_arith("+", x, units::set_units(1, "day")),
               class = "vctrs_error_incompatible_op")
  expect_error(x + matrix(1), class = "vctrs_error_incompatible_op")
})

test_that("age addition converts only exact right-hand units automatically", {
  expect_identical(age(2, unit = "week") + age(3.5, unit = "day"), age(2.5, unit = "week"))
  expect_identical(age(3.5, unit = "day") + age(2, unit = "week"), age(17.5, unit = "day"))
  expect_identical(age(c(a = 1, b = NA), unit = "hour") + age(30, unit = "minute"),
                   age(c(a = 1.5, b = NA), unit = "hour"))
  expect_identical(age(unit = "day") + age(1, unit = "week"), age(unit = "day"))
  expect_error(age(2, unit = "year") + age(6, unit = "month"), "approximate")
  expect_error(age(6, unit = "month") + age(2, unit = "year"), "approximate")
  expect_equal(age(2, unit = "year") + as_age(age(6, unit = "month"), "year", allow_approx = TRUE), age(2.5))
  expect_equal(age(6, unit = "month") + as_age(age(2, unit = "year"), "month", allow_approx = TRUE), age(30, unit = "month"))
  expect_error(age(1, unit = "day") + age(1, unit = "month"), "approximate")
  expect_error(age(1) - age(2), class = "vctrs_error_incompatible_op")
  expect_error(age(2) - age(1), class = "vctrs_error_incompatible_op")
  expect_error(2 - age(1), class = "vctrs_error_incompatible_op")
  for (op in c("*", "/", "^", "%%", "%/%")) {
    expect_error(do.call(op, list(age(2), 2)), class = "vctrs_error_incompatible_op")
  }
  expect_error(age(1, unit = "day") < age(1, unit = "week"), "incompatible units")
  expect_error(vctrs::vec_c(age(1, unit = "day"), age(1, unit = "week")), "incompatible units")
})


test_that("supported transformations and summaries preserve class and units", {
  x <- age(c(1.25, 2.75, NA), unit = "day")
  for (fn in c("round", "floor", "ceiling", "trunc", "abs")) {
    expected <- do.call(fn, list(c(1.25, 2.75, NA)))
    expect_identical(do.call(fn, list(x)), age(expected, unit = "day"))
    expect_identical(do.call(fn, list(age(unit = "day"))), age(unit = "day"))
  }
  for (fn in c("mean", "median", "min", "max", "range")) {
    expected <- do.call(fn, list(c(1.25, 2.75, NA), na.rm = TRUE))
    expect_identical(do.call(fn, list(x, na.rm = TRUE)), age(expected, unit = "day"))
    expect_identical(do.call(fn, list(x)),
                     age(do.call(fn, list(c(1.25, 2.75, NA))), unit = "day"))
  }
  expect_identical(median(age(unit = "day")), age(NA_real_, unit = "day"))
  expect_true(is.nan(as.numeric(mean(age()))))
  for (fn in c("min", "max", "range")) {
    expect_error(suppressWarnings(do.call(fn, list(age()))), "nonnegative and finite")
    expect_error(suppressWarnings(do.call(fn, list(age(NA_real_), na.rm = TRUE))), "nonnegative and finite")
  }
  for (fn in c("sum", "prod", "log", "exp", "sqrt")) {
    expect_error(do.call(fn, list(x)), "not defined for ages")
  }
})


test_that("arithmetic preserves exact half-open classification boundaries", {
  groups <- age_interval(c(5, 10), c(10, Inf), unit = "year")
  names(groups) <- c("5 to under 10", "10 plus")
  x <- age(c(4, 8.5, 9, NA)) + c(1, 1, 1, 1)
  expect_identical(as.character(categorize_age(x, by = groups)),
                   c("5 to under 10", "5 to under 10", "10 plus", NA))
  expect_identical(x >= age(5), c(TRUE, TRUE, TRUE, NA))
  expect_identical(x < age(10), c(TRUE, TRUE, FALSE, NA))
  weeks <- age_interval(c(1, 2), c(2, Inf), unit = "week")
  names(weeks) <- c("one week", "two plus")
  days <- age(c(0, 7), unit = "day") + age(1, unit = "week")
  expect_identical(as.character(categorize_age(days, by = weeks)), c("one week", "two plus"))
  expect_identical(as.numeric(ivs::iv_end(groups)), c(10, Inf))
  expect_error(groups + 1)
  scheme <- age_scheme(groups, id = "arithmetic_test", name = "Arithmetic test")
  expect_identical(as.character(categorize_age(x, by = scheme)),
                   as.character(categorize_age(x, by = groups)))
  expect_error(scheme + 1)
})
