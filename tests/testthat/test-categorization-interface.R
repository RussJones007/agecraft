test_that("default definitions agree across categorization interfaces", {
  default <- age_interval(by = 10, above = " +")
  for (x in list(c(a = 0, b = 9.999, c = 10, d = 80, e = NA_real_),
                 c(0L, 10L, 80L, NA_integer_), numeric(), c(NA_real_, NaN),
                 age(c(0, 10, 80, NA), unit = "month"),
                 units::set_units(c(0, 10, 80, NA), "day"),
                 age_interval(c(0, 10, NA_real_), c(5, 20, NA_real_)))) {
    expected <- categorize_age(x, by = default)
    expect_identical(categorize_age(x), expected)
    expect_identical(age_group(x), expected)
    expect_identical(categorize_age(x, by = 10), expected)
    expect_identical(tail(levels(expected), 1), "80 +")
  }
  expect_identical(age_group(), age_group(character(), by = default))
  expect_identical(as.character(age_group(c("80 +", "0-9", NA))),
                   c("80 +", "0-9", NA))
  expect_identical(age_group(factor("80 +")), age_group("80 +"))
  expect_identical(names(formals(categorize_age)), c("ages", "by"))
  expect_identical(names(formals(age_group)), c("x", "by", "..."))
})

test_that("numeric definitions match explicit constructors including units and attributes", {
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old))
  for (by in list(5, 10L, c(0, 0.5, 18, 65, Inf), c(0, 5, 18))) {
    for (x in list(c(0, 0.499, 0.5, 5, 18, 65, 100, NA),
                   age(c(0, 0.5, 5, 18, 100, NA), unit = "week"))) {
      explicit <- age_interval(by = by, above = " +")
      expect_identical(categorize_age(x, by), categorize_age(x, explicit))
      expect_identical(age_group(x, by), categorize_age(x, explicit))
    }
  }
  custom <- age_interval(by = 5, upper = 85, above = " and older")
  expect_identical(tail(levels(categorize_age(90, custom)), 1), "85 and older")
  expect_identical(as.character(categorize_age(c(4.99, 5), c(0, 5, Inf))),
                   c("0-4", "5 +"))
})

test_that("removed classification arguments and interval alias fail explicitly", {
  for (arg in c("lower", "upper", "sep", "above.char", "multiple",
                 "convert_units", "allow_approx", "output")) {
    expect_error(do.call(categorize_age, c(list(ages = 1), setNames(list(1), arg))),
                 "unused argument")
  }
  for (x in list(1, "0-9", factor("0-9"), age(1), age_interval(0, 1))) {
    expect_error(age_group(x, intervals = age_interval(by = 10)), "must be empty")
    expect_error(age_group(x, output = "interval"), "must be empty")
  }
  for (arg in c("lower", "upper", "sep", "above.char")) {
    expect_error(do.call(age_group, c(list(x = 1), setNames(list(1), arg))),
                 "must be empty")
  }
  for (by in list(NULL, numeric(), TRUE, "5", list(5), matrix(1:4, 2),
                  age(5), NA_real_, -1, Inf, c(0, 5, 5), c(0, NA, Inf))) {
    expect_error(categorize_age(1, by))
  }
})

test_that("date defaults require a reference and explicit unit", {
  birth <- as.Date("2000-01-01")
  reference <- as.Date("2025-01-01")
  expect_error(age_group(birth), "reference_date")
  expect_error(age_group(birth, reference_date = reference), "unitless")
  expect_identical(age_group(birth, reference_date = reference, unit = "year"),
                   categorize_age_from_dates(birth, reference,
                     age_interval(by = 10, above = " +"), unit = "year"))
})
