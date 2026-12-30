test_that("age stores fractional precision with one validated time unit", {
  x <- age(c(0.02, 0.5, 2.75, NA_real_), unit = "years")
  expect_s3_class(x, "agecraft_age")
  expect_s3_class(x, "vctrs_vctr")
  expect_true(is_age(x))
  expect_true(is.numeric(x))
  expect_identical(attr(x, "unit"), "year")
  expect_identical(as.numeric(x), c(0.02, 0.5, 2.75, NA_real_))
  expect_identical(as.integer(x), c(0L, 0L, 2L, NA_integer_))
  expect_identical(format(x), c("0", "0", "2", NA_character_))
  expect_identical(format(x, fractional = TRUE), c("0.02", "0.50", "2.75", NA_character_))
  expect_output(print(x), "<age \\(year\\) ?\\[4\\]>")
  expect_length(age(), 0)
  expect_identical(as.numeric(age(1:3)), c(1, 2, 3))
  expect_false(is_age(2.5))
  expect_error(age(-1), "nonnegative")
  expect_error(age(Inf), "finite")
  expect_error(age("2.5"), "numeric")
  expect_error(age(matrix(1:4, 2)), "numeric")
  expect_error(age(1, unit = NULL), "one time-unit")
  expect_error(age(1, unit = c("day", "year")), "one time-unit")
  expect_error(age(1, unit = NA_character_), "one time-unit")
  expect_error(age(1, unit = "metre"), "Unsupported")
  expect_error(format(x, fractional = NA), "TRUE or FALSE")
})

test_that("age formatting accepts viewer and glimpse formatting arguments", {
  x <- age(c(child = 1.75, adult = 12.5, missing = NA_real_))
  original <- x
  for (trim in c(TRUE, FALSE)) {
    expected <- format(c(1, 12, NA_real_), trim = trim)
    expected[3] <- NA_character_
    names(expected) <- names(x)
    expect_identical(format(x, trim = trim), expected)
    expect_identical(as.character(x, trim = trim), expected)
    expect_identical(
      format(x, trim = trim, fractional = TRUE, digits = 3),
      setNames(c(format(c(1.75, 12.5), trim = trim, digits = 3), NA_character_), names(x))
    )
  }
  expect_identical(format(age(numeric()), trim = TRUE), character())
  df <- data.frame(num_chr = c("1.75", "12.5", NA_character_),
                   int_chr = c("1", "12", NA_character_))
  df <- dplyr::mutate(df, num_age = age(as.numeric(num_chr)),
                     int_age = age(as.integer(int_chr)))
  expect_no_error(format(df))
  expect_output(dplyr::glimpse(df), "num_age")
  expect_identical(x, original)
})

test_that("character coercion follows age display and preserves missingness", {
  for (unit in c("second", "minute", "hour", "day", "week", "month", "year")) {
    x <- age(c(child = 2.75, infant = 0.5, missing = NA, nan = NaN), unit = unit)
    original <- x
    expect_identical(
      as.character(x),
      c(child = "2", infant = "0", missing = NA_character_, nan = NA_character_)
    )
    expect_identical(
      as.character(x, fractional = TRUE),
      c(child = "2.75", infant = "0.50", missing = NA_character_, nan = NA_character_)
    )
    expect_identical(x, original)
    expect_identical(as.character(age(numeric(), unit = unit)), character())
    expect_identical(as.character(age(c(NA, NaN), unit = unit)), rep(NA_character_, 2))
  }
  expect_identical(as.character(age(c(0, 1, 12))), c("0", "1", "12"))
  expect_identical(as.character(age(2), nsmall = 2), "2.00")
  expect_identical(as.character(age(2.75), fractional = TRUE, digits = 2), "2.8")
  expect_identical(as.character(age(1000), scientific = FALSE), "1000")
  for (invalid in list(NA, logical(), c(TRUE, FALSE), 1, "TRUE")) {
    expect_error(as.character(age(1), fractional = invalid), "TRUE or FALSE")
  }
})

test_that("vctrs operations retain units, precision and names", {
  x <- age(c(older = 2.75, younger = 0.5), unit = "year")
  expect_identical(as.numeric(sort(x)), c(0.5, 2.75))
  expect_identical(names(sort(x)), c("younger", "older"))
  expect_identical(names(x[2:1]), c("younger", "older"))
  expect_identical(attr(x[c(1, NA)], "unit"), "year")
  expect_identical(as.numeric(x[c(1, NA)]), c(2.75, NA_real_))
  expect_identical(vctrs::vec_c(x, x), rep(x, 2))
  expect_identical(vctrs::vec_cast(x, age()), x)
  expect_identical(vctrs::vec_cast(x, double()), vctrs::vec_data(x))
  bound <- vctrs::vec_rbind(data.frame(a = x), data.frame(a = x))
  expect_identical(as.numeric(bound$a), rep(c(2.75, 0.5), 2))
  expect_identical(attr(bound$a, "unit"), "year")
  expect_identical(x < age(1), c(FALSE, TRUE))
  expect_identical(as.numeric(mean(x)), mean(c(2.75, 0.5)))
  expect_identical(as.numeric(floor(x)), c(2, 0))
  expect_error(vctrs::vec_c(x, age(1, unit = "day")), "incompatible units")
  expect_error(vctrs::vec_cast(x, age(unit = "day")), "incompatible units")
  expect_error(x < age(1, unit = "day"), "incompatible units")
  expect_error(vctrs::vec_c(x, 1), class = "vctrs_error_incompatible_type")
  expect_identical(x + 1, age(c(older = 3.75, younger = 1.5)))
  expect_error(log(x), "not defined for ages")
  expect_error(sum(x), "not defined for ages")
})

test_that("explicit age conversions normalize units and guard approximation", {
  expect_identical(as_age(c(1, 2)), age(c(1, 2)))
  expect_identical(as_age(1L, "days"), age(1, unit = "day"))
  x <- age(c(a = 1.5, b = NA_real_), unit = "week")
  expect_identical(as_age(x), x)
  expect_identical(as_age(x, "weeks"), x)
  converted <- as_age(x, "day")
  expect_identical(as.numeric(converted), c(10.5, NA_real_))
  expect_identical(names(converted), names(x))
  expect_identical(attr(converted, "unit"), "day")
  expect_identical(as_age(units::set_units(1.5, "week")), age(1.5, unit = "week"))
  expect_identical(as_age(units::set_units(1.5, "week"), "day"), age(10.5, unit = "day"))
  expect_error(as_age(x, "year"), "approximate")
  expect_identical(attr(as_age(x, "year", allow_approx = TRUE), "unit"), "year")
  expect_error(as_age(units::set_units(1, "kg")), "supported simple time unit")
  expect_error(as_age(as.Date("2024-01-01")), "Cannot convert")
  expect_error(as_age("2.5"), "Cannot convert")
  expect_error(as_age(x, allow_approx = NA), "TRUE or FALSE")
})

test_that("classification uses fractional age values and explicit units", {
  # These fixtures intentionally exercise unmatched results, not diagnostics.
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  groups <- age_interval(c(0, 0.077, 1), c(0.077, 1, 3), unit = "year")
  names(groups) <- c("Neonate", "Infant", "Toddler")
  x <- age(c(0, 0.0769, 0.077, 0.5, 1, 3, NA), unit = "year")
  expected <- c("Neonate", "Neonate", "Infant", "Infant", "Toddler", NA, NA)
  expect_identical(as.character(categorize_age(x, by = groups)), expected)
  expect_identical(as.character(categorize_age(x, by = groups)), expected)
  expect_true(is.ordered(categorize_age(x, by = groups)))
  expect_identical(names(age_classify_internal(ages = x, by = groups, output = "interval")), expected)
  expect_identical(attr(categorize_age(x, by = groups), "units"), "year")
  expect_identical(
    as.character(categorize_age(age(c(0.2, 0.6)), by = c(0, 0.5, 1))),
    c("[0, 0.5)", "[0.5, 1)")
  )
  weeks <- age_interval(c(0, 1), c(1, 2), unit = "week")
  days <- age(c(3.5, 7, 14), unit = "day")
  expect_identical(as.character(categorize_age(days, by = weeks)), c("0", "1", NA))
  expect_identical(as.character(categorize_age(days, by = weeks)), c("0", "1", NA))
  expect_identical(
    as.character(age_group(x = days, by = weeks, convert_units = "group_to_age")),
    c("0", "1", NA)
  )
  expect_error(age_group(x = days, by = weeks, convert_units = "none"), "not compatible")
  expect_error(categorize_age(days, by = groups), "approximate")
  expect_identical(as.character(age_group(x = days, by = groups, allow_approx = TRUE)), rep("Neonate", 3))
  expect_length(categorize_age(age(), by = groups), 0)
})


test_that("age display puts units in headers and leaves values numeric", {
  for (unit in c("second", "minute", "hour", "day", "week", "month", "year")) {
    x <- age(c(a = 10.75, b = 5.25, c = NA_real_), unit = unit)
    expect_identical(format(x), c(a = "10", b = "5", c = NA_character_))
    printed <- capture.output(print(x))
    expect_match(printed[1], paste0("^<age \\(", unit, "\\) ?\\[3\\]>$"))
    expect_false(any(grepl(unit, printed[-1], fixed = TRUE)))
    invisible(capture.output(result <- withVisible(print(x))))
    expect_identical(result$visible, FALSE)
    expect_identical(format(age(numeric(), unit = unit)), character())
    expect_output(print(age(numeric(), unit = unit)), paste0("<age \\(", unit, "\\) ?\\[0\\]>"))
    expect_identical(format(age(NA_real_, unit = unit)), NA_character_)
    expect_identical(as.numeric(x), c(10.75, 5.25, NA_real_))
    expect_identical(attr(x, "unit"), unit)
    expect_identical(vctrs::vec_ptype_abbr(x), paste0("age-", unit))
    expect_identical(vctrs::vec_ptype_full(x), paste0("age (", unit, ")"))
    if (requireNamespace("tibble", quietly = TRUE)) {
      column <- capture.output(print(tibble::tibble(value = x)))
      expect_true(any(grepl(paste0("<age-", unit, ">"), column, fixed = TRUE)))
      expect_false(any(grepl(paste0("[0-9] +", unit), column)))
    }
  }
})
