reference_time_conversion <- function(values, from, to) {
  from <- normalize_age_unit(from)
  to <- normalize_age_unit(to)
  if (identical(from, to)) {
    return(as.numeric(values))
  }
  x <- units::set_units(as.numeric(values), from, mode = "standard")
  as.numeric(units::set_units(x, to, mode = "standard"))
}

test_that("bulk time conversions match dependency results bit for bit", {
  set.seed(20261212)
  values <- c(
    0,
    -0,
    NA_real_,
    NaN,
    Inf,
    -Inf,
    .Machine$double.xmin,
    .Machine$double.xmin / 2,
    .Machine$double.xmax,
    runif(2000, -1, 1) * 2^runif(2000, -1000, 1000)
  )
  all_units <- c("second", "minute", "hour", "day", "week", "month", "year")
  for (from in all_units) {
    for (to in all_units) {
      expected <- reference_time_conversion(values, from, to)
      actual <- age_convert_values(values, from, to)
      expect_identical(actual, expected)
      expect_identical(writeBin(actual, raw()), writeBin(expected, raw()))
    }
  }
})

test_that("scalar, empty, alias and nonstandard conversions retain their contracts", {
  for (values in list(numeric(), 0, NA_real_, NaN, c(1, 2, NA))) {
    for (pair in list(c("days", "hours"), c("s", "min"), c("fortnight", "day"))) {
      expect_identical(
        age_convert_values(values, pair[1], pair[2]),
        reference_time_conversion(values, pair[1], pair[2])
      )
    }
  }
  for (values in list(numeric(), 1, c(1, 2))) {
    error <- function(fun) tryCatch(fun(), error = function(e) list(class(e), conditionMessage(e)))
    expect_identical(
      error(function() age_convert_values(values, "invalid_unit", "day")),
      error(function() reference_time_conversion(values, "invalid_unit", "day"))
    )
  }
})

test_that("bulk conversion preserves public objects, interval membership and arithmetic", {
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old))
  x <- age(c(0, 1 / 24, 11 / 86400, 1, 2.5, NA), unit = "day")
  names(x) <- letters[seq_along(x)]
  groups <- age_interval(by = c(0, 1, 24, Inf), unit = "hour")
  names(groups) <- c("first", "second", "third")
  scheme <- age_scheme(groups, "conversion", "Conversion")
  intervals <- age_interval(c(0, 1, 24, NA), c(1, 24, Inf, NA), unit = "hour")
  day_groups <- age_interval(by = c(0, 1, Inf), unit = "day")
  names(day_groups) <- c("first day", "later")
  target <- age_scheme(day_groups, "days", "Days")
  expressions <- list(
    quote(as_age(x, "hour")),
    quote(categorize_age(x, by = groups)),
    quote(age_classify_internal(ages = x, by = groups, output = "interval")),
    quote(age_group(x = x, by = groups, convert_units = "group_to_age")),
    quote(classify_age_scheme(x, scheme)),
    quote(classify_age_scheme(intervals, target)),
    quote(x + age(c(1, 2, 3, 4, 5, NA), unit = "hour"))
  )
  for (expr in expressions) {
    expected <- with_mocked_bindings(
      eval(expr),
      age_convert_values = reference_time_conversion,
      .package = "agecraft"
    )
    expect_identical(eval(expr), expected)
  }
  expect_error(as_age(age(numeric(), unit = "year"), "month"), "approximate")
  expect_error(as_age(age(c(1, 2), unit = "month"), "day"), "approximate")
  expect_identical(
    as_age(age(c(1, 2), unit = "month"), "year", allow_approx = TRUE),
    with_mocked_bindings(
      as_age(age(c(1, 2), unit = "month"), "year", allow_approx = TRUE),
      age_convert_values = reference_time_conversion,
      .package = "agecraft"
    )
  )
})
