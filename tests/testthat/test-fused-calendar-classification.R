fused_reference <- function(
  birth,
  reference,
  groups,
  unit = "year",
  leap_day = "mar1",
  output = "factor",
  multiple = "error"
) {
  age_classify_internal(
    ages = calculate_age(birth, reference, unit = unit, leap_day = leap_day),
    by = groups,
    output = output,
    multiple = multiple,
    convert_units = "none"
  )
}

test_that("fused calendar assignments preserve complete objects across random schemes", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      old <- options(agecraft.classify.unmatched = "allow")
      on.exit(options(old))
      set.seed(20261213)
      for (trial in seq_len(20)) {
        births <- as.Date("1900-01-01") + sample.int(40000, 250, replace = TRUE)
        refs <- births + sample.int(15000, 250, replace = TRUE)
        births[c(1, 77)] <- NA
        refs[25] <- NA
        names(births) <- paste0("person", seq_along(births))
        cuts <- c(0, sort(runif(15, 0, 40)), Inf)
        for (unit in c("year", "month")) {
          groups <- age_interval(by = cuts, unit = unit)
          if (trial %% 2 == 0) {
            groups <- groups[-c(2, 5)]
          }
          if (trial %% 3 == 0) {
            names(groups) <- paste0("group", seq_along(groups))
          }
          groups <- groups[sample.int(length(groups))]
          for (policy in c("mar1", "feb28")) {
            for (output in c("factor", "interval")) {
              expect_identical(
                categorize_age_from_dates(births, refs, groups, leap_day = policy, output = output),
                fused_reference(births, refs, groups, unit, policy, output)
              )
            }
          }
        }
      }
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("fused scalar arithmetic agrees with R calendar anniversaries", {
  set.seed(20261213)
  birth <- as.Date("1900-01-01") + sample.int(40000, 500, replace = TRUE)
  reference <- birth + sample.int(15000, 500, replace = TRUE)
  birth[1:4] <- as.Date(c("2000-02-29", "2020-01-31", "2021-01-31", NA))
  reference[1:4] <- as.Date(c("2001-02-28", "2020-02-29", "2021-02-28", NA))
  for (yearly in c(TRUE, FALSE)) {
    for (fractional in c(TRUE, FALSE)) {
      for (policy in c("mar1", "feb28")) {
        native <- calendar_age_cpp(birth, reference, yearly, fractional, policy == "mar1")
        fallback <- calendar_age_r(birth, reference, yearly, fractional, policy)
        expect_identical(native, as.numeric(fallback))
      }
    }
  }
})

test_that("fused boundaries retain adjacent double precision and leap rules", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      old <- options(agecraft.classify.unmatched = "allow")
      on.exit(options(old))
      birth <- as.Date(c("2000-02-29", "2000-02-29", "2020-01-31", "2021-01-31", NA))
      refs <- as.Date(c("2001-02-28", "2001-03-01", "2020-02-29", "2021-02-28", "2021-01-01"))
      for (unit in c("year", "month")) {
        for (policy in c("mar1", "feb28")) {
          values <- as.numeric(calculate_age(birth, refs, unit = unit, leap_day = policy))
          for (boundary in unique(values[!is.na(values)])) {
            for (offset in c(-.Machine$double.eps, 0, .Machine$double.eps)) {
              cut <- boundary + offset
              if (cut <= 0) {
                next
              }
              groups <- age_interval(by = c(0, cut, Inf), unit = unit)
              expect_identical(
                categorize_age_from_dates(birth, refs, groups, leap_day = policy),
                fused_reference(birth, refs, groups, unit, policy)
              )
            }
          }
        }
      }
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("fused outputs preserve units, custom symbols, missingness and recycling", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      old <- options(agecraft.classify.unmatched = "allow")
      on.exit(options(old))
      birth <- as.Date(c("2000-01-01", NA))
      ref <- as.Date("2025-01-01")
      for (unit in c("year", "month", "week", "day", "hour", "minute", "second")) {
        groups <- age_interval(by = c(0, 1, 5, Inf), unit = unit, sep = " to ")
        names(groups) <- c("a", "b", "c")
        scheme <- age_scheme(groups, "fused", "Fused test")
        for (definition in list(groups, scheme)) {
          for (output in c("factor", "interval")) {
            for (dates in list(
              list(birth, ref),
              list(ref - 500, c(ref, ref + 366)),
              list(as.Date(character()), ref),
              list(as.Date(c(NA, NA)), ref)
            )) {
              expect_identical(
                categorize_age_from_dates(dates[[1]], dates[[2]], definition, output = output),
                fused_reference(dates[[1]], dates[[2]], definition, unit, output = output)
              )
            }
          }
        }
      }
      bare <- age_interval(by = c(0, 18, Inf))
      expect_identical(
        categorize_age_from_dates(birth, ref, bare, unit = "years"),
        fused_reference(birth, ref, bare)
      )
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("fused path is used and unsupported definitions keep the staged path", {
  old <- options(agecraft.classify.unmatched = "allow")
  on.exit(options(old))
  groups <- age_interval(by = c(0, 1, Inf), unit = "year")
  local_mocked_bindings(calculate_age = function(...) stop("staged path"))
  expect_s3_class(
    categorize_age_from_dates(as.Date("2000-01-01"), as.Date("2025-01-01"), groups),
    "agecraft_group"
  )
  for (definition in list(
    groups[FALSE],
    age_interval(NA_real_, NA_real_, unit = "year"),
    age_interval(c(0, 1), c(3, Inf), unit = "year")
  )) {
    expect_error(
      categorize_age_from_dates(as.Date("2000-01-01"), as.Date("2025-01-01"), definition),
      "staged path"
    )
  }
  expect_error(
    categorize_age_from_dates(as.Date(0.5, origin = "1970-01-01"), as.Date("2025-01-01"), groups),
    "staged path"
  )
  expect_null(calendar_classify_cpp(
    as.Date(-2e7, origin = "1970-01-01"),
    as.Date("2025-01-01"),
    TRUE,
    TRUE,
    0,
    Inf
  ))
})

test_that("diagnostic fallback preserves counts, warning multiplicity and errors", {
  capture <- function(fun) {
    warnings <- list()
    result <- withCallingHandlers(tryCatch(fun(), error = identity), warning = function(w) {
      warnings[[length(warnings) + 1L]] <<- list(
        class = class(w),
        text = conditionMessage(w),
        counts = w$counts
      )
      invokeRestart("muffleWarning")
    })
    if (inherits(result, "error")) {
      result <- list(class = class(result), text = conditionMessage(result), counts = result$counts)
    }
    list(result = result, warnings = warnings)
  }
  old <- options(agecraft.end_before_start = "warn")
  on.exit(options(old))
  birth <- as.Date(c("2000-01-01", "2020-01-01", "2024-01-01", NA))
  ref <- as.Date("2025-01-01")
  groups <- age_interval(c(0, 20), c(1, 30), unit = "year")
  names(groups) <- c("infant", "adult")
  scheme <- age_scheme(groups, "diagnostic", "Diagnostic", domain = c(0, 100), warn_incomplete = FALSE)
  for (policy in c("allow", "warn", "error")) {
    options(agecraft.classify.unmatched = policy)
    expect_identical(
      capture(function() categorize_age_from_dates(birth, ref, scheme)),
      capture(function() fused_reference(birth, ref, scheme))
    )
    expect_identical(
      capture(function() categorize_age_from_dates(c(birth, ref + 1), ref, scheme)),
      capture(function() fused_reference(c(birth, ref + 1), ref, scheme))
    )
  }
  for (option in c("agecraft.classify.unmatched", "agecraft.end_before_start")) {
    options(setNames(list("invalid"), option))
    expect_identical(
      capture(function() categorize_age_from_dates(birth, ref, scheme)),
      capture(function() fused_reference(birth, ref, scheme))
    )
    options(setNames(list("warn"), option))
  }
})

test_that("calendar date-time fusion retains start-zone and daylight-saving semantics", {
  # Missing-date diagnostics are asserted in test-missing-date-warnings.R.
  suppressWarnings(
    {
      birth <- as.POSIXct(c("2020-02-29 23:30:00", "2021-03-14 01:30:00", NA), tz = "America/Chicago")
      ref <- as.POSIXct(c("2021-03-01 01:00:00", "2022-03-14 03:30:00", NA), tz = "UTC")
      for (unit in c("year", "month")) {
        for (output in c("factor", "interval")) {
          groups <- age_interval(by = c(0, .5, 1, 12, Inf), unit = unit)
          expect_identical(
            categorize_age_from_dates(birth, ref, groups, output = output),
            fused_reference(birth, ref, groups, unit, output = output)
          )
        }
      }
    },
    classes = "agecraft_warning_missing_dates"
  )
})

test_that("fused dispatch preserves label errors and date-recycling call attribution", {
  groups <- age_interval(by = c(0, 1, Inf), unit = "year")
  names(groups) <- c("same", "same")
  birth <- as.Date("2000-01-01")
  ref <- as.Date("2025-01-01")
  expect_error(categorize_age_from_dates(birth, ref, groups), "unique factor labels")
  expect_identical(
    categorize_age_from_dates(birth, ref, groups, output = "interval"),
    fused_reference(birth, ref, groups, output = "interval")
  )
  names(groups) <- NULL
  error <- tryCatch(categorize_age_from_dates(rep(birth, 2), rep(ref, 3), groups), error = identity)
  expect_s3_class(error, "vctrs_error_incompatible_size")
  expect_match(paste(deparse(conditionCall(error)), collapse = " "), "calculate_age")
  warning <- NULL
  withCallingHandlers(categorize_age_from_dates(birth, ref, groups[1]), warning = function(w) {
    warning <<- w
    invokeRestart("muffleWarning")
  })
  expect_match(paste(deparse(conditionCall(warning)), collapse = " "), "categorize_age_from_dates")
  expect_null(calendar_classify_cpp(
    as.Date(2e7, origin = "1970-01-01"),
    as.Date(2e7 + 1, origin = "1970-01-01"),
    TRUE,
    TRUE,
    0,
    Inf
  ))
  expect_error(calendar_classify_cpp(birth, rep(ref, 2), TRUE, TRUE, 0, Inf), "equal-length")
})


test_that("possible unmatched diagnostics fall back before processing observations", {
  old <- options(agecraft.classify.unmatched = "warn")
  on.exit(options(old))
  local_mocked_bindings(calendar_classify_cpp = function(...) stop("native called"))
  birth <- as.Date("2000-01-01")
  reference <- as.Date("2025-01-01")
  groups <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
  # A gapped definition can still classify this observation without a warning.
  expect_identical(
    categorize_age_from_dates(birth, reference, groups[-2]),
    fused_reference(birth, reference, groups[-2])
  )
  options(agecraft.classify.unmatched = "allow")
  expect_error(categorize_age_from_dates(birth, reference, groups[-2]), "native called")
})
