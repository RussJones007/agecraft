legacy_interval <- function() {
  readRDS(test_path("fixtures", "age-class-naming", "baseline.rds"))$intervals
}

test_that("phase-two assignments match the committed phase-one results", {
  old <- readRDS(test_path("fixtures", "age-class-naming", "phase1.rds"))
  # Rebuild historical inputs through constructors; keep the fixture unchanged.
  rebuild <- function(g) {
    fields <- unclass(g)
    symbols <- attr(g, "symbols")
    out <- age_interval(
      fields$start,
      fields$end,
      unit = attr(g, "unit"),
      below = symbols$below,
      sep = symbols$sep,
      above = symbols$above
    )
    names(out) <- attr(g, "group_names")
    out
  }
  old$intervals <- rebuild(old$intervals)
  old$matched <- rebuild(old$matched)
  old$ages <- age(unclass(old$ages), unit = attr(old$ages, "unit"))
  fields <- interval_scheme_current(unclass(old$scheme))
  names(fields)[names(fields) == "organization"] <- "provenance"
  fields <- append(fields, list(publication_date = NULL), after = match("version", names(fields)))
  fields$intervals <- old$intervals
  fields$complete <- NULL # Constructor calculates coverage.
  fields$derived_from <- NULL
  old$memberships$group <- rebuild(old$memberships$group)
  old$scheme <- do.call(age_scheme, fields)
  x <- categorize_age(old$ages, by = old$scheme)
  expect_identical(class(x), c("agecraft_group", "ordered", "factor"))
  expect_true(is_age_group(x))
  expect_false(is_age_interval(x))
  expect_identical(as.character(x), old$labels)
  expect_identical(as.integer(x), old$codes)
  expect_identical(levels(x), old$levels)
  expect_identical(names(x), old$names)
  expect_identical(attr(x, "units"), old$units)
  expect_identical(interval_definitions(x), old$intervals)
  expect_identical(age_classify_internal(ages = old$ages, by = old$scheme, output = "interval"), old$matched)
  expect_identical(classify_age_scheme(old$ages, old$scheme), old$memberships)
  expect_identical(interval_definitions(x[0]), old$intervals)
  expect_identical(interval_definitions(droplevels(x)), old$intervals[1:3])
  expect_identical(as.character(c(x, x)), rep(old$labels, 2))
  expect_identical(as.character(vctrs::vec_c(x, x)), rep(old$labels, 2))
  # Explicitly reconstruct the captured assignment representation.
  expected <- age_group(old$labels, old$intervals)
  names(expected) <- old$names
  attr(expected, "units") <- old$units
  expect_identical(x, expected)
  expected_exports <- sort(sub(
    "category_intervals",
    "group_intervals",
    gsub("age_category", "age_group", old$exports, fixed = TRUE),
    fixed = TRUE
  ))
  # Account for reviewed additions and removal alongside the historical baseline.
  expect_identical(
    sort(getNamespaceExports("agecraft")),
    sort(c(
      setdiff(
        expected_exports,
        c("age_cat_iv", "list_age_schemes", "group_intervals", "scheme_intervals", "validate_age_scheme")
      ),
      "has_overlaps",
      "categorize_age_from_dates",
      "interval_definitions",
      "mixed_age_scheme",
      "is_mixed_age_scheme",
      "map_age_intervals",
      "list_age_schemes"
    ))
  )
})

test_that("legacy interval records are not identified as assignments", {
  old <- legacy_interval()
  g <- age_interval(0, 5)
  x <- age_group("0-4", g)
  expect_false(is_age_group(old))
  expect_false(is_age_group(g))
  expect_false(is_age_group(factor("0-4", ordered = TRUE)))
  expect_true(is_age_group(x))
  expect_true(is_age_group(x[0]))
  expect_true(is_age_group(x[NA_integer_]))
  expect_false(is_age_interval(old))
  expect_identical(class(g), c("agecraft_interval", "ivs_iv", "vctrs_rcrd", "vctrs_vctr"))
})

test_that("old interval tags do not register current assignment methods", {
  old <- legacy_interval()
  original <- serialize(old, NULL)
  expect_error(age_group(old, age_interval(0, 5)), "Legacy age_group interval object")
  expect_error(interval_definitions(old), "x must be an age_interval", class = "agecraft_error")
  methods <- getNamespaceInfo("agecraft", "S3methods")
  expect_false(any(methods[, 2] == "age_group"))
  expect_false(is_age_group(old))
  expect_identical(serialize(old, NULL), original)
})

test_that("guarded coercion and formatting preserve ordinary factor results", {
  x <- age_group(c(first = "5+", second = NA, third = "0-4"), age_interval(c(0, 5), c(5, Inf)))
  ordinary <- generics::as.ordered(x)
  expect_identical(as.character(x), as.character(ordinary))
  expect_identical(as.integer(x), as.integer(ordinary))
  expect_identical(format(x), format(ordinary))
  expect_identical(format(x, justify = "right"), format(ordinary, justify = "right"))
  expect_identical(interval_definitions(vctrs::vec_slice(x, 2:1)), interval_definitions(x))
  bound <- vctrs::vec_rbind(data.frame(x = x), data.frame(x = x))$x
  expect_identical(as.character(bound), rep(as.character(x), 2))
  expect_identical(ivs::iv_start(interval_definitions(bound)), ivs::iv_start(interval_definitions(x)))
  expect_identical(ivs::iv_end(interval_definitions(bound)), ivs::iv_end(interval_definitions(x)))
  expect_identical(names(interval_definitions(bound)), levels(x))
})
