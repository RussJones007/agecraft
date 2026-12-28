date_groups <- function(unit = "year") {
  g <- age_interval(by = c(0, 0.5, 1, 18, Inf), unit = unit)
  names(g) <- c("Early", "Later", "Child", "Adult")
  g
}

test_that("date classification agrees with calculate then classify", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      birth <- as.Date(c("2020-02-29", "2021-01-31", "2000-01-01", NA))
      for (unit in c("year", "month", "week", "day", "hour", "minute", "second")) {
        g <- date_groups(unit)
        s <- age_scheme(g, "dates", "Dates")
        for (reference in list(
          as.Date("2022-02-28"),
          as.Date(c("2021-02-28", "2021-02-28", "2018-01-01", NA))
        )) {
          for (policy in c("mar1", "feb28")) {
            a <- calculate_age(birth, reference, unit = unit, leap_day = policy)
            for (output in c("factor", "interval")) {
              expected <- age_classify_internal(ages = a, by = s, output = output, convert_units = "none")
              expect_identical(
                categorize_age_from_dates(birth, reference, s, leap_day = policy, output = output),
                expected
              )
              expect_identical(
                categorize_age_from_dates(birth, reference, g, leap_day = policy, output = output),
                expected
              )
            }
          }
        }
      }
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("date boundaries and leap-day policies retain fractional precision", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      g <- date_groups()
      birth <- as.Date("2020-02-29")
      refs <- as.Date(c("2021-02-28", "2021-03-01", NA))
      expect_identical(
        as.character(categorize_age_from_dates(birth, refs, g)),
        c("Later", "Child", NA_character_)
      )
      expect_identical(
        as.character(categorize_age_from_dates(birth, refs, g, leap_day = "feb28")),
        c("Child", "Child", NA_character_)
      )
      d <- date_groups("day")
      expect_identical(
        as.character(categorize_age_from_dates(
          as.Date("2020-01-01"),
          as.Date("2020-01-01") + c(0, 0.5, 1, 18),
          d
        )),
        c("Early", "Later", "Child", "Adult")
      )
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("date-time calculations preserve existing time-zone rules", {
  birth <- as.POSIXct("2020-02-29 18:00:00", tz = "America/Chicago")
  reference <- as.POSIXct("2021-03-01 01:00:00", tz = "UTC")
  for (unit in c("year", "month", "day", "second")) {
    g <- date_groups(unit)
    expect_identical(
      categorize_age_from_dates(birth, reference, g),
      categorize_age(calculate_age(birth, reference, unit = unit), by = g)
    )
  }
})

test_that("unit and input contracts reject ambiguous date workflows", {
  birth <- as.Date("2000-01-01")
  reference <- as.Date("2020-01-01")
  bare <- date_groups(NULL)
  expect_error(categorize_age_from_dates(birth, reference, bare), "unitless")
  expect_identical(
    categorize_age_from_dates(birth, reference, bare, unit = "years"),
    categorize_age_from_dates(birth, reference, date_groups())
  )
  expect_error(categorize_age_from_dates(birth, reference, date_groups(), unit = "day"), "match")
  expect_error(categorize_age_from_dates(birth, reference, bare, unit = "fortnight"), "supported")
  expect_error(categorize_age_from_dates(birth, reference, bare, unit = c("year", "day")), "one")
  expect_error(categorize_age_from_dates("2000-01-01", reference, bare), "Date or POSIXct")
  expect_error(categorize_age_from_dates(birth, reference, c(0, 18, Inf)), "by must")
  expect_error(categorize_age_from_dates(rep(birth, 2), rep(reference, 3), date_groups()), "recycle")
  expect_error(categorize_age_from_dates(birth, by = date_groups()), "reference_date")
  for (output in c("factor", "interval")) {
    expect_identical(
      categorize_age_from_dates(as.Date(character()), reference, date_groups(), output = output),
      age_classify_internal(
        ages = calculate_age(as.Date(character()), reference),
        by = date_groups(),
        output = output
      )
    )
  }
})

test_that("overlap and diagnostic policies are inherited", {
  birth <- as.Date("2000-01-01")
  reference <- as.Date("2020-01-01")
  g <- age_interval(c(0, 10), c(30, Inf), unit = "year")
  names(g) <- c("First", "Last")
  expect_error(categorize_age_from_dates(birth, reference, g), "more than one")
  for (policy in c("first", "last")) {
    expect_identical(
      categorize_age_from_dates(birth, reference, g, multiple = policy),
      age_group(x = calculate_age(birth, reference), by = g, multiple = policy)
    )
  }
  previous <- options(agecraft.end_before_start = "warn", agecraft.classify.unmatched = "warn")
  on.exit(options(previous), add = TRUE)
  expect_warning(categorize_age_from_dates(reference, birth, date_groups()), "before|precede")
  expect_warning(categorize_age_from_dates(birth, reference, date_groups()[1]), "no matching category")
  expect_warning(
    categorize_age_from_dates(as.Date(NA), reference, date_groups()),
    class = "agecraft_warning_missing_dates"
  )
  options(agecraft.end_before_start = "error")
  expect_error(categorize_age_from_dates(reference, birth, date_groups()), "before|precede")
})
