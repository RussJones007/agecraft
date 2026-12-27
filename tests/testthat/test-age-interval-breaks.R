test_that("explicit cut points construct adjacent intervals without an appended boundary", {
  cuts <- c(0, 0.077, 1, 5, Inf)
  bands <- age_interval(by = cuts, unit = "years", sep = " to ")
  expect_identical(bands, age_interval(head(cuts, -1), tail(cuts, -1),
                                      unit = "year", sep = " to "))
  expect_identical(age_interval(by = 0:2), age_interval(c(0, 1), c(1, 2)))
  expect_length(age_interval(by = c(5, Inf)), 1)
  finite <- age_interval(by = c(0, 5, 18))
  expect_identical(ivs::iv_end(finite), c(5, 18))
  expect_identical(as_age_interval(c(0, 5, 18)), finite)
  expect_null(names(age_interval(by = c(a = 0, b = 5, c = 18))))
})

test_that("explicit cut points and direct numeric classification agree at boundaries", {
  # These fixtures intentionally exercise unmatched results, not diagnostics.
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  cuts <- c(0, 0.5, 5, 18)
  ages <- c(NA, 0, 0.49, 0.5, 5, 17.9, 18, 25, 5)
  bands <- age_interval(by = cuts)
  expect_identical(categorize_age(ages, by = bands), age_group(x = ages, by = age_interval(by = cuts, above = "+")))
  expect_identical(age_classify_internal(ages = ages, by = bands, output = "interval"),
                   age_classify_internal(ages = ages, by = age_interval(by = cuts, above = "+"), output = "interval"))
  expect_identical(is.na(categorize_age(ages, by = bands)),
                   c(TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE, TRUE, FALSE))
  named <- age_interval(by = c(0, 5, Inf), unit = "year")
  names(named) <- c("Under 5", "5 and older")
  result <- categorize_age(age(c(0, 5, NA), unit = "year"), by = named)
  expect_identical(interval_definitions(result), named)
  expect_identical(as.character(result), c("Under 5", "5 and older", NA_character_))
})

test_that("by rejects invalid cut points and conflicting bounds", {
  invalid <- list(numeric(), c(0, NA), c(0, NaN), c(-1, 5),
                  c(-Inf, 5), c(0, Inf, Inf), c(0, 5, 5), c(0, 5, 4),
                  c("0", "5"), c(FALSE, TRUE), list(0, 5), matrix(0:3, 2),
                  age(c(0, 5), unit = "year"), c(0 + 0i, 5 + 0i))
  for (cuts in invalid) expect_error(age_interval(by = cuts), "`by` must")
  expect_error(age_interval(start = 0, by = c(0, 5)), "without `start` or `end`")
  expect_error(age_interval(end = 5, by = c(0, 5)), "without `start` or `end`")
  expect_error(age_interval(start = double(), by = c(0, 5)), "without")
})

test_that("existing constructor calls retain their behavior", {
  expect_length(age_interval(), 0)
  expect_identical(age_interval(0, 5, "year", "<", " to ", " plus"),
                   age_interval(by = c(0, 5), unit = "year",
                                below = "<", sep = " to ", above = " plus"))
  expect_identical(age_interval(c(0, 5), 10), age_interval(c(0, 5), c(10, 10)))
  expect_identical(age_interval(0, 5, by = NULL), age_interval(0, 5))
  expect_true(is.na(age_interval(NA_real_, NA_real_)))
})

test_that("scalar by creates regular intervals and an open-ended final band", {
  for (width in c(2, 5, 10)) {
    bands <- age_interval(by = width, unit = "year")
    cuts <- c(seq(0, 80, by = width), Inf)
    expect_identical(bands, age_interval(by = cuts, unit = "year"))
    expect_identical(ivs::iv_start(bands), head(cuts, -1))
    expect_identical(ivs::iv_end(bands), tail(cuts, -1))
  }
  expect_identical(age_interval(by = 5, upper = 85, unit = "year"),
                   age_interval(by = c(seq(0, 85, 5), Inf), unit = "year"))
  expect_identical(age_interval(by = 5, lower = 18, upper = 31),
                   age_interval(by = c(18, 23, 28, Inf)))
  expect_identical(age_interval(by = 5, lower = 17, upper = 17),
                   age_interval(17, Inf))
  expect_identical(age_interval(by = 5, lower = 17, upper = 19),
                   age_interval(17, Inf))
  expect_identical(age_interval(by = 0.5, lower = 0.5, upper = 2, unit = "month"),
                   age_interval(by = c(0.5, 1, 1.5, 2, Inf), unit = "month"))
  expect_identical(age_interval(by = c(0, 5, 18), lower = 10, upper = 15),
                   age_interval(by = c(0, 5, 18)))
})

test_that("widths and scalar limits are validated", {
  for (width in list(0, -1, Inf, -Inf, NA_real_, NaN)) {
    expect_error(age_interval(by = width), "positive finite width")
  }
  for (bound in list(-1, Inf, NA_real_, "5", numeric(), c(1, 2))) {
    expect_error(age_interval(by = 5, lower = bound), "finite bounds")
    expect_error(age_interval(by = 5, upper = bound), "finite bounds")
  }
  expect_error(age_interval(by = 5, lower = 10, upper = 5), "finite bounds")
  expect_error(age_interval(start = 0, by = 5), "without")
  expect_error(age_interval(end = 5, by = 5), "without")
  expect_error(age_interval(breaks = c(0, 5)), "unused argument")
})

test_that("regular interval definitions and direct classification agree", {
  ages <- age(c(0, 1.9, 2, 4.99, 5, 10, 69.99, 70, 72, 100, NA), unit = "year")
  for (width in c(2, 5, 10, 0.5)) {
    bands <- age_interval(by = width, upper = 72, unit = "year")
    expect_identical(categorize_age(ages, by = bands),
                     age_group(x = ages, by = age_interval(by = width, upper = 72, above = "+")))
    expect_identical(age_classify_internal(ages = ages, by = bands, output = "interval"),
                     age_classify_internal(ages = ages, by = age_interval(by = width, upper = 72, above = "+"), output = "interval"))
  }
  expect_identical(as.character(age_group(x = age(c(70, 72, 85), unit = "year"), by = age_interval(by = 5, upper = 72, above = "+"))), rep("70+", 3))
})

test_that("regular categorization defaults to an 80+ terminal band", {
  ages <- age(c(69, 70, 79.9, 80, 95), unit = "year")
  result <- age_group(x = ages, by = age_interval(by = 10, above = "+"))
  expect_identical(as.character(result), c("60-69", "70-79", "70-79", "80+", "80+"))
  expect_identical(interval_definitions(result), age_interval(by = 10, unit = "year"))
  expect_identical(as.character(age_group(x = ages, by = age_interval(by = 10, upper = 70, above = "+"))),
                   c("60-69", "70+", "70+", "70+", "70+"))
  # Deprecated wrappers keep their names but follow the new default.
  expect_identical(formals(age_cat)$upper, 80)
  expect_identical(formals(age.cat)$.upper, 80)
})
