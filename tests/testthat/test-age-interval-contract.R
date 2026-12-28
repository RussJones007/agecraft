test_that("constructor recycles only end and validates endpoints", {
  x <- new_age_interval(c(0L, 5L, 10L), 20L)
  expect_identical(ivs::iv_end(x), rep(20, 3))
  expect_identical(ivs::iv_start(x), c(0, 5, 10))
  expect_length(new_age_interval(double(), Inf), 0)
  expect_error(new_age_interval(0, c(5, 10)), "recycle")
  expect_error(new_age_interval(c(0, 5, 10), c(5, 10)), "recycle")
  expect_error(new_age_interval(5, 5), "start < end")
  expect_error(new_age_interval(10, 5), "start < end")
  expect_error(new_age_interval(-1, 5), "nonnegative")
  expect_error(new_age_interval(Inf, Inf), "only.*end")
  expect_identical(ivs::iv_start(new_age_interval(0.5, 5)), 0.5)
  expect_identical(ivs::iv_end(new_age_interval(0, 5.5)), 5.5)
  expect_error(new_age_interval(NA_real_, 5), "both endpoints")
  expect_error(new_age_interval(0, 5, list(a = "a", b = "b", c = "c")), "symbols")
  expect_error(new_age_interval(0, 5, unit = NA_character_), "unit")
  expect_error(new_age_interval(0, 5, unit = ""), "unit")
})

test_that("numeric helper handles empty scalar and invalid cuts", {
  expect_length(as_age_interval(), 0)
  expect_length(as_age_interval(double()), 0)
  expect_length(as_age_interval(integer()), 0)
  expect_error(as_age_interval(5), "at least two boundaries")
  expect_error(as_age_interval(5L), "at least two boundaries")
  expect_identical(as.character(as_age_interval(c(0, 5, Inf))), c("0-4", "5+"))
  expect_error(as_age_interval(c(5, 0, Inf)), "strictly increasing")
  expect_error(as_age_interval(c(0, 5, 5)), "strictly increasing")
  expect_error(as_age_interval(Inf), "at least two boundaries")
  expect_error(as_age_interval(c(0, NA_real_, 5)), "nonmissing")
  expect_identical(ivs::iv_start(as_age_interval(c(0, 5.5, Inf))), c(0, 5.5))
  expect_identical(ivs::iv_end(as_age_interval(ivs::iv(0, 0.5))), 0.5)
  expect_identical(ivs::iv_end(vctrs::vec_cast(ivs::iv(0, 0.5), as_age_interval())), 0.5)
  expect_error(as_age_interval("0-4.5"), "malformed")
  expect_error(as_age_interval("-5"), "malformed")
})

test_that("conversion and formatting preserve missing observations and metadata", {
  x <- as_age_interval(c("0 to 4", NA, "5+"), unit = "years")
  expect_length(x, 3)
  expect_identical(as.character(x), c("0 to 4", NA_character_, "5+"))
  expect_identical(format(x), c("0 to 4", NA_character_, "5+"))
  expect_identical(as_age_interval(x), x)
  expect_identical(attr(as_age_interval(x, sep = "-"), "symbols")$sep, "-")
  expect_error(as_age_interval(x, unit = "day"), "explicit conversion")
  y <- as_age_interval(ivs::iv(c(0, NA_real_), c(5, NA_real_)))
  expect_identical(as.character(y), c("0-4", NA_character_))
  expect_identical(as.character(as_age_interval(factor(c("0-4", NA)))), c("0-4", NA_character_))
  expect_true(is.na(as.character(vctrs::vec_c(x[1], NA)))[2])
  x[1] <- x[3]
  expect_identical(as.character(x), c("5+", NA_character_, "5+"))
})

test_that("full type includes units and documented plus spelling parses", {
  expect_identical(vctrs::vec_ptype_full(as_age_interval()), "age_interval")
  expect_identical(vctrs::vec_ptype_full(as_age_interval(unit = "days")), "age_interval [day]")
  expect_identical(as.character(as_age_interval("65 plus")), "65 plus")
})

test_that("character parsing retains complete large numeric boundaries", {
  labels <- c(
    "12345678+",
    "12345678-12345679",
    "12345678",
    "<12345678",
    "00012345678 through 00012345679",
    NA
  )
  x <- as_age_interval(labels, unit = "second")
  expect_identical(ivs::iv_start(x), c(rep(12345678, 3), 0, 12345678, NA))
  expect_identical(ivs::iv_end(x), c(Inf, 12345680, 12345679, 12345678, 12345680, NA))
  expect_identical(attr(x, "unit"), "second")
  expect_identical(as_age_interval(factor(labels), unit = "second"), x)
  expect_true(valid_age_interval_symbol("12345678"))
  expect_length(as_age_interval(character()), 0)
  expect_true(is.na(as_age_interval(NA_character_)))
  expect_error(as_age_interval("5:9"), class = "agecraft_error_invalid_interval")
})

test_that("character bounds cannot silently round or overflow double precision", {
  x <- as_age_interval("9007199254740991")
  expect_identical(ivs::iv_start(x), 2^53 - 1)
  expect_identical(ivs::iv_end(x), 2^53)
  for (label in c(
    "9007199254740992+",
    "0-9007199254740993",
    "<9007199254740992",
    paste0("1", strrep("0", 400), "+")
  )) {
    expect_error(as_age_interval(label), class = "agecraft_error_invalid_interval")
  }
})

test_that("temporary unit conversions keep fractional boundaries out of age groups", {
  groups <- as_age_interval(c(0, 5, Inf), unit = "year")
  ages <- units::set_units(c(365, 365 * 8), "day")
  expect_identical(
    as.character(age_group(x = ages, by = groups, convert_units = "group_to_age", allow_approx = TRUE)),
    c("0-4", "5+")
  )
  intervals <- as_age_interval(c("0", "8"), unit = "year")
  days <- as_age_interval(c(0, 1000, Inf), unit = "day")
  expect_identical(
    as.character(age_group(x = intervals, by = days, allow_approx = TRUE)),
    c("0-999", "1000+")
  )
})


test_that("intersection requires matching classes and explains conversion", {
  groups <- as_age_interval("0-9", unit = "year")
  intervals <- ivs::iv(5, 15)
  message <- paste0(
    "Arguments must have the same class. Convert bare intervals with ",
    "as_age_interval() before combining or calling ivs::iv_set_intersect()"
  )

  expect_error(ivs::iv_set_intersect(groups, intervals), message, fixed = TRUE)
  expect_error(ivs::iv_set_intersect(intervals, groups), message, fixed = TRUE)
  expect_error(ivs::iv_set_intersect(groups[FALSE], intervals), message, fixed = TRUE)
  expect_error(ivs::iv_set_intersect(intervals, groups[FALSE]), message, fixed = TRUE)

  converted <- as_age_interval(intervals, unit = "year")
  expected <- as_age_interval("5-9", unit = "year")
  expect_identical(ivs::iv_set_intersect(groups, converted), expected)
  expect_identical(ivs::iv_set_intersect(converted, groups), expected)
  expect_error(
    ivs::iv_set_intersect(groups, as_age_interval(intervals, unit = "day")),
    "incompatible units"
  )
})
