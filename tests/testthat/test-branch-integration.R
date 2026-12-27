test_that("regular grouping reaches the compiled path with the shared boundaries", {
  for (width in c(5, 10, 7.5)) {
    cuts <- c(seq(0, 80, by = width), Inf)
    values <- c(0, cuts[is.finite(cuts)], 79.999, 80, 120, NA_real_)
    groups <- age_interval(by = width, unit = "year")
    expect_identical(ivs::iv_start(groups), head(cuts, -1L))
    expect_identical(ivs::iv_end(groups), tail(cuts, -1L))
    expected <- findInterval(values, cuts)
    out <- age_group(x = age(values, unit = "year"), by = age_interval(by = width, above = "+"))
    expect_identical(as.integer(out), expected)
    expect_identical(interval_definitions(out), groups)
    expect_identical(categorize_age(age(values, unit = "year"), by = groups), out)
    empty <- age_group(x = age(numeric(), unit = "year"), by = age_interval(by = width, above = "+"))
    expect_identical(interval_definitions(empty), groups)
  }
})

test_that("mixed schemes map their saved day intervals without conversion", {
  bands <- data.frame(start = c(0, 7, 1), end = c(7, 1, Inf),
                      start_unit = c("day", "day", "month"),
                      end_unit = c("day", "month", "month"),
                      label = c("early", "later", "older"))
  initial <- mixed_age_scheme(bands, "integration", "Integration bands")
  rules <- initial$conversion_rules
  rules$factors[c("month", "year")] <- c(30, 360)
  rules$provider <- "Explicit integration example"
  mixed <- mixed_age_scheme(bands, "integration", "Integration bands", rules)
  saved <- unserialize(serialize(mixed, NULL))
  target <- age_interval(by = c(0, 30, Inf), unit = "day")
  mapped <- map_age_intervals(saved, target)
  expect_identical(mapped$source, interval_definitions(saved))
  expect_identical(mapped$mapping$status, c("unique", "unique"))
  expect_identical(mapped$mapping$source_indices, list(1:2, 3L))
  expect_identical(map_age_intervals(target, saved)$mapping$status,
                   c("not_derivable", "not_derivable", "unique"))
  expect_identical(as.integer(categorize_age(age(c(0, 7, 30, NA), unit = "day"), by = saved)),
                   c(1L, 2L, 3L, NA_integer_))
  expect_identical(as.integer(categorize_age(age(c(0, 1, NA), unit = "month"), by = saved)),
                   c(1L, 3L, NA_integer_))
  expect_warning(dated <- categorize_age_from_dates(as.Date("2024-01-01"),
                                            as.Date("2024-01-01") + c(0, 7, 30, NA), saved),
                 class = "agecraft_warning_missing_dates")
  expect_identical(dated,
                   categorize_age(age(c(0, 7, 30, NA), unit = "day"), by = saved))
  expect_error(map_age_intervals(saved, age_interval(by = c(0, 1, Inf), unit = "month")),
               "incompatible units", class = "agecraft_error")
  expect_error(map_age_intervals(saved, target, unit = "month"),
               class = "agecraft_error_unit_conversion")
  ordinary <- age_scheme(interval_definitions(saved), "ordinary", "Ordinary days")
  expect_error(categorize_age(age(1, unit = "month"), by = ordinary), "approximate")
  corrupt <- unclass(saved)
  corrupt$conversion_rules$factors[["month"]] <- 31
  class(corrupt) <- class(saved)
  expect_error(map_age_intervals(corrupt, target), "do not agree")
})

test_that("mapping does not assert compatibility of mixed duration policies", {
  bands <- data.frame(start = c(0, 30), end = c(30, Inf),
                      start_unit = c("day", "day"), end_unit = c("day", "day"),
                      label = c("under30", "30plus"))
  first <- mixed_age_scheme(bands, "first", "First policy")
  rules <- first$conversion_rules
  rules$factors[c("month", "year")] <- c(30, 360)
  rules$provider <- "Alternative policy"
  second <- mixed_age_scheme(bands, "second", "Second policy", rules)
  expect_false(identical(first$conversion_rules, second$conversion_rules))
  expect_identical(map_age_intervals(first, second)$mapping$source_indices,
                   list(1L, 2L))
  expect_identical(map_age_intervals(first, second)$mapping$status,
                   c("unique", "unique"))
})

test_that("catalog mapping retains the explicit cut-point and aggregation contract", {
  scheme <- get_age_scheme("cdc_wonder_population_5yr_county_v2024")
  target <- age_interval(by = c(0, 10, 18, Inf), unit = "year")
  mapping <- map_age_intervals(scheme, target)$mapping
  expect_identical(mapping$status, c("unique", "not_derivable", "not_derivable"))
  expect_identical(mapping$source_indices[[1]], 1:2)
  expect_length(mapping$partial_indices[[2]], 1L)
  groups <- categorize_age(age(c(0, 5, 10, 18, NA), unit = "year"), by = scheme)
  expect_identical(map_age_intervals(groups, target)$mapping, mapping)
})

test_that("shared RDS registries retain mixed rules, metadata and endpoint tables", {
  exercise <- function() {
    bands <- data.frame(start = c(0, 7, 1), end = c(7, 1, Inf),
      start_unit = c("day", "day", "month"), end_unit = c("day", "month", "month"),
      label = c("early", "later", "older"))
    initial <- mixed_age_scheme(bands, "shared_mixed", "Shared duration bands")
    rules <- initial$conversion_rules
    rules$factors[c("month", "year")] <- c(30, 360)
    rules$provider <- "Explicit integration example"
    mixed <- mixed_age_scheme(bands, "shared_mixed", "Shared duration bands", rules,
      provenance = "Example County, USA", source = "Example reporting specification",
      reference = "https://example.org/age-bands", version = "1",
      publication_date = "2026-12", verified = TRUE)
    file <- tempfile(fileext = ".rds")
    on.exit(unlink(file), add = TRUE)
    previous <- options(agecraft.schemes_file = file)
    on.exit(options(previous), add = TRUE)
    saveRDS(list(shared_mixed = mixed), file)
    loaded <- get_age_scheme("shared_mixed")
    expect_identical(loaded, mixed)
    expect_identical(list_age_schemes()$shared_mixed$conversion_rules, rules)
    catalog <- summary(loaded)
    expect_identical(catalog$unit, "day")
    expect_identical(catalog$n_groups, 3L)
    expect_identical(catalog$publication_date, "2026-12")
    expect_true(catalog$verified)
    expect_identical(as.integer(categorize_age(age(c(0, 7, 30), unit = "day"), by = loaded)), 1:3)
    expect_identical(as.integer(categorize_age(age(c(0, 1, NA), unit = "month"), by = loaded)),
                     c(1L, 3L, NA_integer_))
    endpoints <- as.data.frame(interval_definitions(loaded))
    expect_identical(endpoints$start, c(0, 7, 30))
    expect_identical(endpoints$end, c(7, 30, Inf))
    expect_identical(endpoints$label, bands$label)
    expect_identical(as.data.frame(loaded)$original_start_unit, bands$start_unit)
    loaded$publication_date <- "2026-12-23"
    expect_false(loaded$verified)
    expect_identical(loaded$derived_from$publication_date, "2026-12")
    expect_identical(loaded$conversion_rules, rules)
    expect_identical(get_age_scheme("shared_mixed"), mixed)
  }
  exercise()
})
