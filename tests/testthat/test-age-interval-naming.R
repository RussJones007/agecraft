test_that("renamed classes reproduce captured classification and interval definitions", {
  old <- readRDS(test_path("fixtures", "age-class-naming", "baseline.rds"))
  # Read primitive components without dispatching methods on old class tags.
  bounds <- unclass(old$intervals)
  g <- age_interval(bounds$start, bounds$end,
                    unit = attr(old$intervals, "unit"))
  names(g) <- attr(old$intervals, "group_names")
  s <- age_scheme(intervals = g, id = "naming_baseline", name = "Naming baseline")
  old$ages <- age(unclass(old$ages), unit = attr(old$ages, "unit"))
  x <- categorize_age(old$ages, by = s)
  expect_identical(class(g), c("agecraft_interval", "ivs_iv", "vctrs_rcrd", "vctrs_vctr"))
  expect_false(inherits(g, "agecraft_group"))
  expect_identical(class(x), c("agecraft_group", "ordered", "factor"))
  expect_identical(as.character(x), old$labels)
  expect_identical(as.integer(x), old$codes)
  expect_identical(levels(x), levels(old$assignments))
  expect_identical(interval_definitions(x), g)
  expect_identical(interval_definitions(s), g)
  expect_identical(unclass(age_classify_internal(ages = old$ages, by = s, output = "interval")),
                   unclass(old$matched))
  expect_identical(attr(x, "units"), attr(old$assignments, "units"))
  expect_null(attr(x, "groups", exact = TRUE))
  expect_false("groups" %in% names(s))
  # Constructor completeness is now calculated, while historical metadata stays
  # comparable independently of the class naming migration.
  old_scheme <- interval_scheme_current(unclass(old$scheme))
  names(old_scheme)[names(old_scheme) == "organization"] <- "provenance"
  old_scheme <- append(old_scheme, list(publication_date = NULL),
                       after = match("version", names(old_scheme)))
  expect_identical(unclass(s)[setdiff(names(s), c("intervals", "complete"))],
                   old_scheme[setdiff(names(old_scheme), c("groups", "complete"))])
  expect_identical(s$complete, summary(s)$complete)
  expect_null(s$derived_from)

})

test_that("final API exposes interval names and keeps factor assignments separate", {
  exports <- getNamespaceExports("agecraft")
  expect_true(all(c("age_interval", "as_age_interval", "is_age_interval",
                    "compare_age_intervals", "interval_definitions",
                    "age_group", "is_age_group") %in% exports))
  expect_false(any(c("age_category", "category_intervals", "as.age_group", "is.age_group", "compare_age_groups",
                     "category_groups", "scheme_groups", "group_intervals", "scheme_intervals") %in% exports))
  expect_identical(names(formals(age_scheme))[1], "intervals")
  expect_identical(names(formals(age_group)), c("x", "by", "..."))
  expect_s3_class(categorize_age(age(c(0, 5)), by = age_interval(c(0, 5), c(5, Inf))),
                  "agecraft_group")
  expect_s3_class(as_age_interval(c("0-4", "5+")), "agecraft_interval")
  expect_true(is_age_interval(age_interval(0, 5)))
  expect_false(is_age_interval(age_group("0-4", age_interval(0, 5))))
})

test_that("old stored schemas require explicit reconstruction", {
  old <- readRDS(test_path("fixtures", "age-class-naming", "baseline.rds"))
  expect_false(is_age_interval(old$intervals))
  expect_error(interval_definitions(old$scheme), "age_scheme")
  expect_error(interval_definitions(old$assignments), "x must be an age_interval",
               class = "agecraft_error")
})
