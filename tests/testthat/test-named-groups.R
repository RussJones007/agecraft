test_that("named fractional groups retain labels in factor and interval outputs", {
  # These fixtures intentionally exercise unmatched results, not diagnostics.
  previous <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(previous), add = TRUE)
  groups <- age_interval(c(1, 0, 0.077), c(3, 0.077, 1), unit = "year")
  names(groups) <- c("Toddler", "Neonate", "Infant")
  ages <- units::set_units(c(0, 0.077, 1, 3, NA, 0.5), "year")
  expected <- c("Neonate", "Infant", "Toddler", NA, NA, "Infant")
  main <- categorize_age(ages, by = groups)
  expect_true(is.ordered(main))
  expect_identical(as.character(main), expected)
  expect_identical(levels(main), c("Neonate", "Infant", "Toddler"))
  intervals <- age_classify_internal(ages = ages, by = groups, output = "interval")
  expect_identical(names(intervals), expected)
  expect_identical(attr(intervals, "unit"), "year")
  expect_identical(as.character(intervals), c("[0, 0.077)", "[0.077, 1)", "1-2", NA, NA, "[0.077, 1)"))
  expect_identical(
    as.character(age_group(
      x = age_interval(0.1, 0.2, unit = "year"),
      by = as_age_interval(groups, unit = "year"),
      convert_units = "none"
    )),
    "Infant"
  )
})

test_that("names follow observations without changing interval identity", {
  x <- age_interval(c(1, 0), c(3, 1))
  names(x) <- c("Toddler", "Infant")
  expect_identical(names(x[c(2, NA, 1, 2)]), c("Infant", NA, "Toddler", "Infant"))
  expect_identical(names(sort(x)), c("Infant", "Toddler"))
  expect_identical(names(vctrs::vec_c(x, x)), rep(names(x), 2))
  expect_identical(names(c(x, x)), rep(names(x), 2))
  expect_identical(names(rep(x, 2)), rep(names(x), 2))
  expect_identical(names(as_age_interval(x)), names(x))
  expect_identical(names(vctrs::vec_cast(x, x[0])), names(x))
  frame <- data.frame(row.names = seq_along(x))
  frame$group <- x
  bound <- vctrs::vec_rbind(frame, frame)
  expect_identical(names(bound$group), rep(names(x), 2))
  plain <- x
  names(plain) <- NULL
  expect_null(names(plain))
  expect_identical(vctrs::vec_equal(x, plain), c(TRUE, TRUE))
  expect_identical(order(x), order(plain))
  x[1] <- x[2]
  expect_identical(names(x), c("Infant", "Infant"))
  expect_null(names(ivs::iv_set_union(x, x)))
  names(x) <- NA_character_
  expect_identical(names(x[1]), NA_character_)
  expect_error(names(x) <- letters[1:3], "Too many")
})

test_that("factor labels fall back and cannot silently merge distinct categories", {
  groups <- age_interval(c(0, 1, 3, 6), c(1, 3, 6, 10))
  names(groups) <- c("Infant", "", NA, "  ")
  expected <- c("Infant", "1-2", "3-5", "6-9")
  expect_identical(levels(categorize_age(c(0, 1), by = groups)), expected)
  expect_identical(as.character(generics::as.factor(groups)), expected)
  expect_identical(as.character(generics::as.ordered(groups)), expected)
  expect_true(is.ordered(generics::as.ordered(groups)))
  names(groups) <- c("Infant", "Infant", "Child", "Older")
  expect_error(categorize_age(0, by = groups), "unique factor labels")
  expect_error(categorize_age(0, by = groups), "unique factor labels")
  expect_error(generics::as.ordered(groups), "unique factor labels")
  names(groups) <- c("1-2", "", "Child", "Older")
  expect_error(categorize_age(0, by = groups), "unique factor labels")
  names(groups) <- NULL
  expect_identical(levels(categorize_age(numeric(), by = groups)), as.character(groups))
  expect_length(categorize_age(numeric(), by = groups[0]), 0)
})
