test_that("endpoint tables preserve original interval definitions and labels", {
  starts <- c(5.25, 0, 3, 3, NA_real_)
  ends <- c(Inf, 1, 6, 6, NA_real_)
  x <- age_interval(starts, ends, unit = "year", sep = " through ")
  names(x) <- c("Older", "", "Overlap", "Duplicate", NA_character_)
  saved <- serialize(x, NULL)
  out <- as.data.frame(x)
  expect_identical(class(out), "data.frame")
  expect_identical(names(out), c("start", "end", "unit", "label"))
  expect_identical(out$start, starts)
  expect_identical(out$end, ends)
  expect_identical(out$unit, rep("year", 5))
  expect_identical(out$label, names(x))
  rebuilt <- age_interval(out$start, out$end, unit = out$unit[1])
  names(rebuilt) <- out$label
  expect_identical(ivs::iv_start(rebuilt), ivs::iv_start(x))
  expect_identical(ivs::iv_end(rebuilt), ivs::iv_end(x))
  expect_identical(names(rebuilt), names(x))
  expect_identical(serialize(x, NULL), saved)
})

test_that("empty, unnamed and unitless endpoint tables have stable types", {
  for (x in list(age_interval(), age_interval(unit = "month"))) {
    out <- as.data.frame(x)
    expect_identical(nrow(out), 0L)
    expect_identical(out$start, double())
    expect_identical(out$end, double())
    expect_identical(out$unit, character())
    expect_identical(out$label, character())
  }
  x <- age_interval(c(0, NA_real_), c(1, NA_real_))
  out <- as.data.frame(x)
  expect_identical(out$label, rep(NA_character_, 2))
  expect_identical(out$unit, rep(NA_character_, 2))
  expect_identical(out$start, c(0, NA_real_))
  expect_identical(out$end, c(1, NA_real_))
  custom <- age_interval(0, 1, unit = "custom")
  expect_identical(as.data.frame(custom)$unit, "custom")
})

test_that("endpoint conversion validates and honors data-frame arguments", {
  x <- age_interval(c(0, 5), c(1, Inf), unit = "day")
  expect_identical(rownames(as.data.frame(x, row.names = c("a", "b"))), c("a", "b"))
  expect_identical(as.data.frame(x, optional = TRUE), as.data.frame(x))
  expect_identical(as.data.frame(x, stringsAsFactors = TRUE), as.data.frame(x))
  expect_error(as.data.frame(x, unused = TRUE), "must be empty")
  malformed <- x
  attr(malformed, "group_names") <- "wrong length"
  expect_error(as.data.frame(malformed), "names|structure")
  # Standard data.frame construction expands the four endpoint columns.
  expect_identical(ncol(data.frame(interval = x)), 4L)
  # Explicit assignment retains a native interval vector column.
  tab <- data.frame(id = seq_along(x))
  tab$interval <- x
  expect_identical(tab$interval, x)
})


test_that("endpoint conversion accepts R-devel data-frame forwarding", {
  x <- age_interval(c(0, 5), c(1, Inf), unit = "year")
  names(x) <- c("Infant", "Older")
  expected <- as.data.frame(x)
  expect_identical(as.data.frame(x, optional = TRUE, validRN = FALSE,
                                stringsAsFactors = FALSE), expected)
  expect_identical(as.data.frame(x, validRN = TRUE), expected)
  expect_identical(rownames(as.data.frame(x, row.names = c("a", "b"),
                                        validRN = FALSE)), c("a", "b"))
  expect_error(as.data.frame(x, row.names = c(NA_character_, "b"),
                            validRN = FALSE), "missing")
  expect_identical(as.data.frame(age_interval(), validRN = FALSE),
                   as.data.frame(age_interval()))
})
