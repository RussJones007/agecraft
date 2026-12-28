capture_group_date_conditions <- function(expr) {
  warnings <- list()
  value <- withCallingHandlers(tryCatch(expr, error = identity), warning = function(w) {
    warnings[[length(warnings) + 1L]] <<- w
    invokeRestart("muffleWarning")
  })
  describe <- function(x) list(class = class(x), text = conditionMessage(x), counts = x$counts)
  list(
    value = if (inherits(value, "error")) describe(value) else value,
    warnings = lapply(warnings, describe),
    conditions = warnings
  )
}

test_that("date group methods retain the date-classification engine's results", {
  old <- options(agecraft.missing_dates = "warn", agecraft.classify.unmatched = "allow")
  on.exit(options(old), add = TRUE)
  births <- as.Date(c("2000-02-29", "2020-01-31", NA))
  reference <- as.Date("2025-02-28")
  for (unit in c("year", "month", "week", "day", "hour", "minute", "second")) {
    bands <- age_interval(by = c(0, 1, 18, Inf), unit = unit, sep = " to ")
    names(bands) <- c("Infant", "Child", "Adult")
    scheme <- age_scheme(bands, "date_groups", "Date groups")
    for (by in list(bands, scheme)) {
      for (leap in c("mar1", "feb28")) {
        for (dates in list(
          list(births, reference),
          list(births[FALSE], reference),
          list(births[1], reference + c(0, 366)),
          list(as.POSIXct(births, tz = "America/Chicago"), as.POSIXct(reference, tz = "UTC"))
        )) {
          actual <- capture_group_date_conditions(age_group(
            dates[[1]],
            by = by,
            reference_date = dates[[2]],
            leap_day = leap
          ))
          expected <- capture_group_date_conditions(categorize_age_from_dates(
            dates[[1]],
            dates[[2]],
            by = by,
            leap_day = leap
          ))
          expect_identical(actual$value, expected$value)
          expect_identical(actual$warnings, expected$warnings)
          expect_s3_class(actual$value, "agecraft_group")
          expect_identical(interval_definitions(actual$value), interval_definitions(expected$value))
        }
      }
    }
  }
})

test_that("date group methods require named references and keep factor output fixed", {
  bands <- age_interval(by = c(0, 18, Inf), unit = "year")
  birth <- as.Date("2000-01-01")
  reference <- as.Date("2025-01-01")
  for (dates in list(
    list(birth, reference),
    list(as.POSIXct(birth, tz = "UTC"), as.POSIXct(reference, tz = "UTC"))
  )) {
    x <- dates[[1]]
    y <- dates[[2]]
    expect_error(age_group(x, by = bands), "Supply reference_date")
    expect_error(age_group(x, bands, y), "must be empty")
    expect_error(age_group(x, by = bands, reference_date = y, typo = TRUE), "must be empty")
    for (output in c("factor", "interval")) {
      expect_error(age_group(x, bands, reference_date = y, output = output), "must be empty")
    }
    actual <- age_group(x, by = bands, reference_date = y)
    expect_identical(class(actual), c("agecraft_group", "ordered", "factor"))
    expect_error(age_group(x, intervals = bands, reference_date = y), "must be empty")
    expect_error(age_group(x, by = bands, intervals = bands, reference_date = y), "must be empty")
    expect_error(age_group(x, bands, reference_date = y, convert_units = "none"), "must be empty")
    expect_error(age_group(x, bands, reference_date = y, allow_approx = TRUE), "must be empty")
  }
  bare <- age_interval(by = c(0, 18, Inf))
  expect_error(age_group(birth, bare, reference_date = reference), "unitless")
  expect_identical(
    age_group(birth, bare, reference_date = reference, unit = "years"),
    categorize_age_from_dates(birth, reference, bare, unit = "year")
  )
  expect_error(age_group(birth, bands, reference_date = reference, unit = "day"), "must match")
  expect_error(age_group(birth, c(0, 18, Inf), reference_date = reference), "by must")
  expect_error(age_group(birth, 5, reference_date = reference), "by must")
  expect_error(age_group(birth, bands, reference_date = "2025-01-01"), "Date or POSIXct")
  expect_error(age_group(as.POSIXct(birth), bands, reference_date = reference), "Date or POSIXct")
  expect_error(age_group(rep(birth, 2), bands, reference_date = rep(reference, 3)), "recycle")
  expect_error(age_group(birth, bands, reference_date = reference, leap_day = "bad"), "arg")
})

test_that("date group methods retain overlaps, duration schemes and date boundaries", {
  birth <- as.Date("2000-01-01")
  reference <- as.Date("2025-01-01")
  overlap <- age_interval(c(0, 20), c(30, Inf), unit = "year")
  expect_error(age_group(birth, overlap, reference_date = reference), class = "agecraft_multiple_match_error")
  for (policy in c("first", "last")) {
    expect_identical(
      age_group(birth, overlap, reference_date = reference, multiple = policy),
      categorize_age_from_dates(birth, reference, overlap, multiple = policy)
    )
  }
  mixed <- mixed_age_scheme(
    data.frame(
      start = c(0, 1),
      end = c(1, Inf),
      start_unit = c("month", "year"),
      end_unit = c("year", "year"),
      label = c("young", "older")
    ),
    "mixed_dates",
    "Mixed dates"
  )
  expect_identical(
    age_group(birth, mixed, reference_date = reference),
    categorize_age_from_dates(birth, reference, mixed)
  )
  leap <- as.Date("2020-02-29")
  bands <- age_interval(by = c(0, 1, Inf), unit = "year")
  expect_identical(as.integer(age_group(leap, bands, reference_date = as.Date("2021-02-28"))), 1L)
  expect_identical(
    as.integer(age_group(leap, bands, reference_date = as.Date("2021-02-28"), leap_day = "feb28")),
    2L
  )
})

test_that("date group methods preserve warnings and errors at the public call", {
  old <- options(
    agecraft.missing_dates = "warn",
    agecraft.end_before_start = "warn",
    agecraft.classify.unmatched = "warn"
  )
  on.exit(options(old), add = TRUE)
  birth <- as.Date("2024-01-01")
  bands <- age_interval(by = c(0, 18, Inf), unit = "year")
  actual <- capture_group_date_conditions(age_group(birth, bands, reference_date = birth + c(-1, NA, 366)))
  expect_length(actual$warnings, 1L)
  expect_identical(actual$warnings[[1]]$counts, c(reversed_dates = 1L, missing_dates = 1L))
  expect_identical(actual$conditions[[1]]$call[[1]], quote(age_group))
  expect_identical(is.na(actual$value), c(TRUE, TRUE, FALSE))
  options(agecraft.missing_dates = "error")
  expect_error(age_group(birth, bands, reference_date = birth + NA), class = "agecraft_error_invalid_age")
  options(agecraft.missing_dates = "warn", agecraft.end_before_start = "error")
  expect_error(age_group(birth, bands, reference_date = birth - 1), class = "agecraft_error_invalid_age")
  options(agecraft.end_before_start = "warn", agecraft.classify.unmatched = "error")
  expect_error(
    age_group(birth, bands[1], reference_date = birth + 20 * 366),
    class = "agecraft_unmatched_error"
  )
  options(agecraft.classify.unmatched = "allow")
  expect_no_warning(out <- age_group(birth, bands[1], reference_date = birth + 20 * 366))
  expect_true(is.na(out))
})

test_that("date methods retain fused dispatch and legacy interval output", {
  birth <- as.Date("2020-01-01")
  reference <- as.Date("2025-01-01")
  bands <- age_interval(by = c(0, 18, Inf), unit = "year")
  expected <- categorize_age_from_dates(birth, reference, bands)
  local_mocked_bindings(calculate_age = function(...) stop("staged path"))
  expect_identical(age_group(birth, bands, reference_date = reference), expected)
  expect_s3_class(
    categorize_age_from_dates(birth, reference, bands, output = "interval"),
    "agecraft_interval"
  )
})
