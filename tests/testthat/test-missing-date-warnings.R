capture_date_warnings <- function(expr) {
  warnings <- list()
  value <- withCallingHandlers(expr, warning = function(w) {
    warnings[[length(warnings) + 1L]] <<- w
    invokeRestart("muffleWarning")
  })
  list(value = value, warnings = warnings)
}

test_that("date warnings count missing pairs once and put reasons on separate lines", {
  old <- options(agecraft.end_before_start = "warn", cli.num_colors = 1L)
  on.exit(options(old), add = TRUE)
  start <- as.Date(c("2024-01-02", NA, "2024-01-01", NA, "2024-01-01"))
  end <- as.Date(c("2024-01-01", "2024-01-01", NA, NA, "2025-01-01"))
  for (unit in c("year", "month", "week", "day", "hour", "minute", "second")) {
    for (output in c("age", "numeric", "units")) {
      result <- capture_date_warnings(calculate_age(start, end, unit, output))
      expect_length(result$warnings, 1L)
      warning <- result$warnings[[1]]
      expect_s3_class(warning, "agecraft_warning_missing_dates")
      expect_identical(warning$counts, c(reversed_dates = 1L, missing_dates = 3L))
      lines <- strsplit(conditionMessage(warning), "\n", fixed = TRUE)[[1]]
      expect_match(lines[1], "1 entry where `end` occurs before `start`", fixed = TRUE)
      expect_match(lines[2], "3 entries where `start` or `end` is missing", fixed = TRUE)
      expect_identical(warning$call[[1]], quote(calculate_age))
      expect_identical(is.na(result$value), c(TRUE, TRUE, TRUE, TRUE, FALSE))
      expect_identical(as.numeric(result$value)[5],
                       as.numeric(calculate_age(start[5], end[5], unit, output)))
    }
  }
})

test_that("missing diagnostics cover scalar recycling, date-times and empty inputs", {
  birth <- as.Date("2024-01-01")
  for (kind in c("Date", "POSIXct")) {
    start <- if (kind == "Date") birth else as.POSIXct(birth, tz = "UTC")
    for (dates in list(list(start, start + c(1, NA, NA)),
                       list(start + c(NA, NA), start), list(start + NA, start + NA))) {
      result <- capture_date_warnings(calculate_age(dates[[1]], dates[[2]], "day"))
      expect_length(result$warnings, 1L)
      expect_equal(result$warnings[[1]]$counts[["missing_dates"]], sum(is.na(result$value)))
      expect_identical(result$warnings[[1]]$counts[["reversed_dates"]], 0L)
    }
    expect_no_warning(calculate_age(start[FALSE], start))
    expect_no_warning(calculate_age(start, start))
  }
  old <- options(agecraft.end_before_start = "error")
  on.exit(options(old), add = TRUE)
  expect_warning(calculate_age(birth, birth + NA), class = "agecraft_warning_missing_dates")
  expect_error(calculate_age(birth, birth + c(-1, NA)), class = "agecraft_error_invalid_age")
})

test_that("date constructors and automatic units diagnose each input pair only once", {
  birth <- as.Date("2024-01-01")
  end <- birth + c(-1, 6, 40, 366, NA)
  calls <- list(function() age(birth, end),
                function() calc_age(birth, end),
                function() age_auto_unit(birth, end))
  for (fun in calls) {
    result <- capture_date_warnings(suppressMessages(fun()))
    expect_length(result$warnings, 1L)
    expect_identical(result$warnings[[1]]$counts, c(reversed_dates = 1L, missing_dates = 1L))
    expect_identical(unname(is.na(result$value)), c(TRUE, FALSE, FALSE, FALSE, TRUE))
  }
  for (allowed in list(c("day", "month", "year"), c("day", "week", "month", "year"))) {
    result <- capture_date_warnings(age_auto_unit(birth, end, allowed))
    expected <- age_auto_unit(birth, end[2:4], allowed)
    expect_identical(unname(result$value)[2:4], unname(expected))
    expect_identical(names(result$value)[c(1,5)], c("", ""))
  }
  expect_no_warning(age_auto_unit(birth[FALSE], birth))
})

test_that("fused and staged classification each issue one missing-date warning", {
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old), add = TRUE)
  birth <- as.Date(c("2020-01-01", NA, NA))
  end <- as.Date(c("2025-01-01", "2025-01-01", NA))
  groups <- age_interval(by = c(0, 18, Inf), unit = "year")
  for (unit in c("year", "month", "day")) for (output in c("factor", "interval")) {
    attr(groups, "unit") <- unit
    result <- capture_date_warnings(categorize_age_from_dates(birth, end, groups, output = output))
    expect_length(result$warnings, 1L)
    expect_identical(result$warnings[[1]]$counts, c(reversed_dates = 0L, missing_dates = 2L))
    expect_identical(result$warnings[[1]]$call[[1]], quote(categorize_age_from_dates))
    expected <- categorize_age_from_dates(birth[1], end[1], groups, output = output)
    expect_identical(result$value[1], expected)
    expect_identical(is.na(result$value), c(FALSE, TRUE, TRUE))
  }
})


test_that("missing-date error policy stops construction and classification", {
  old <- options(agecraft.missing_dates = "error", agecraft.end_before_start = "warn")
  on.exit(options(old), add = TRUE)
  birth <- as.Date("2024-01-01")
  groups <- age_interval(by = c(0, 18, Inf), unit = "year")
  for (dates in list(list(birth, birth + NA), list(birth + NA, birth),
                     list(birth + NA, birth + NA))) {
    for (fun in list(function() calculate_age(dates[[1]], dates[[2]]),
                     function() age(dates[[1]], dates[[2]]),
                     function() age_auto_unit(dates[[1]], dates[[2]]),
                     function() categorize_age_from_dates(dates[[1]], dates[[2]], groups))) {
      result <- capture_date_warnings(tryCatch(fun(), error = identity))
      expect_length(result$warnings, 0L)
      expect_s3_class(result$value, "agecraft_error_invalid_age")
      expect_match(conditionMessage(result$value), "both be present")
      expect_identical(result$value$counts[["missing_dates"]], 1L)
    }
  }
  for (unit in c("year", "month", "day", "second")) for (output in c("age", "numeric", "units")) {
    expect_error(calculate_age(birth, birth + NA, unit, output), class = "agecraft_error_invalid_age")
  }
  expect_warning(calculate_age(birth, birth - 1), "before `start`", fixed = TRUE)
  expect_no_warning(calculate_age(birth, birth))
  expect_no_warning(calculate_age(birth[FALSE], birth))
  for (bad in list(NA_character_, "allow", "bad", TRUE, character(), c("warn", "error"))) {
    options(agecraft.missing_dates = bad)
    expect_error(calculate_age(birth, birth), "agecraft.missing_dates", fixed = TRUE)
    expect_error(categorize_age_from_dates(birth, birth, groups), "agecraft.missing_dates", fixed = TRUE)
    expect_error(age_auto_unit(birth, birth), "agecraft.missing_dates", fixed = TRUE)
  }
  options(agecraft.missing_dates = "error", agecraft.end_before_start = "error")
  result <- capture_date_warnings(tryCatch(calculate_age(birth, birth + c(-1, NA)), error = identity))
  expect_length(result$warnings, 0L)
  expect_match(conditionMessage(result$value), "end must not precede")
  expect_match(conditionMessage(result$value), "1 entry has a missing")
  expect_identical(result$value$counts, c(reversed_dates = 1L, missing_dates = 1L))
})
