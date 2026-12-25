test_that("constructors use package-prefixed classes and preserve external parents", {
  intervals <- age_interval(by = c(0, 5, Inf), unit = "year")
  names(intervals) <- c("Young", "Older")
  objects <- list(
    age = age(c(2.5, 5, NA)),
    interval = intervals,
    group = age_group(c("Young", "Older", NA), intervals),
    scheme = age_scheme(intervals, "prefix_test", "Prefix test")
  )
  expected <- list(
    age = c("agecraft_age", "vctrs_vctr", "double"),
    interval = c("agecraft_interval", "ivs_iv", "vctrs_rcrd", "vctrs_vctr"),
    group = c("agecraft_group", "ordered", "factor"),
    scheme = c("agecraft_scheme", "agecraft_interval_scheme")
  )
  expect_identical(lapply(objects, class), expected)
  predicates <- list(is_age, is_age_interval, is_age_group, is_age_scheme)
  for (i in seq_along(objects)) {
    expect_true(predicates[[i]](objects[[i]]))
    expect_identical(unserialize(serialize(objects[[i]], NULL)), objects[[i]])
    for (j in setdiff(seq_along(objects), i)) {
      expect_false(predicates[[i]](objects[[j]]))
    }
  }
  expect_identical(interval_definitions(objects$group), intervals)
  expect_identical(interval_definitions(objects$scheme), intervals)
  expect_identical(lapply(objects[c("age", "interval", "scheme")],
                          function(x) class(summary(x))),
                   list(age = "agecraft_summary_age", interval = "agecraft_summary_interval",
                        scheme = "agecraft_summary_scheme"))
})

test_that("unrelated objects with old class names are not Agecraft objects", {
  old <- list(
    structure(1, class = "age"),
    structure(list(start = 0, end = 5), class = "age_interval"),
    structure(1L, levels = "Young", class = c("age_group", "ordered", "factor")),
    structure(list(id = "other_package"), class = "age_scheme")
  )
  for (x in old) {
    expect_false(is_age(x))
    expect_false(is_age_interval(x))
    expect_false(is_age_group(x))
    expect_false(is_age_scheme(x))
    expect_error(interval_definitions(x), "x must be an age_interval")
  }
  expect_error(validate_age_scheme(old[[4]]), "age_scheme")
})

test_that("registered dispatch uses only the prefixed Agecraft identifiers", {
  registered <- getNamespaceInfo("agecraft", "S3methods")
  obsolete <- c("age", "age_interval", "age_group", "age_scheme",
                "summary_age", "summary_age_interval", "summary_age_scheme")
  for (column in 1:3) {
    values <- registered[, column]
    # Public generic names remain concise; only class identifiers need prefixes.
    if (column == 1L) {
      values <- vapply(strsplit(values, ".", fixed = TRUE),
                       function(x) paste(x[-1L], collapse = "."), character(1))
    } else if (column == 3L) {
      values <- substring(values, nchar(registered[, 1]) + 2L)
    }
    pieces <- unlist(strsplit(values, ".", fixed = TRUE))
    expect_false(any(pieces %in% obsolete))
  }
  # The arithmetic second dispatch generic also includes the actual class tag.
  expect_true(any(registered[, 1] == "vec_arith.agecraft_age" &
                    registered[, 2] == "agecraft_age"))
  expect_length(getNamespaceExports("agecraft"), 33L)
})
