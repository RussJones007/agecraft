registry_test_options <- function(code) {
  previous <- options(agecraft.schemes_file = NULL)
  tryCatch(force(code), finally = options(previous))
}

test_that("shared RDS registries supply all discovery and lookup functions", registry_test_options({
  bundled <- age_schemes()
  s <- bundled$epa_childhood_exposure_2005
  file <- tempfile(fileext = ".rds")
  on.exit(unlink(file))
  shared <- list(epa_childhood_exposure_2005 = s)
  saveRDS(shared, file)
  options(agecraft.schemes_file = file)
  expect_identical(age_schemes(), shared)
  expect_identical(get_age_scheme(s$id), s)
  expect_identical(list_age_schemes()$id, s$id)
  expect_identical(list_age_schemes()$domain_end, 252)
  expect_error(get_age_scheme("cdc_ilinet_2025"), "Unknown scheme id")
  # Every call reads the selected file; an assigned local list is a snapshot.
  snapshot <- age_schemes()
  shared[[1]]$notes <- "Updated shared note"
  saveRDS(shared, file)
  expect_identical(age_schemes(), shared)
  expect_identical(snapshot[[1]]$notes, s$notes)
  snapshot[[1]]$notes <- "A local note"
  expect_identical(readRDS(file), shared)
  options(agecraft.schemes_file = NULL)
  expect_identical(age_schemes(), bundled)
}))

test_that("catalog metadata is derived from objects with their actual policies", registry_test_options({
  g <- age_interval(c(10, 15), c(20, 25), unit = "day")
  names(g) <- c("First", "Second")
  s <- age_scheme(g, "local", "Local overlap", allow_overlap = TRUE,
    domain = c(0, 30), purpose = "Example analysis", provenance = "Example County, USA",
    source = "Author. Example source. Table 1.", reference = "https://example.org",
    version = "2", publication_date = "2024-02", verified = TRUE,
    notes = "Intentionally overlapping and incomplete", warn_overlap = FALSE,
    warn_incomplete = FALSE)
  file <- tempfile(fileext = ".rds")
  on.exit(unlink(file))
  saveRDS(list(local = s), file)
  options(agecraft.schemes_file = file)
  tab <- list_age_schemes()
  expect_identical(tab$provenance, s$provenance)
  expect_identical(tab$publication_date, "2024-02")
  expect_identical(tab$notes, s$notes)
  expect_true(tab$allow_overlap)
  expect_false(tab$complete)
  expect_identical(tab$n_groups, 2L)
  expect_identical(tab$domain_start, 0)
  expect_identical(tab$domain_end, 30)
  expect_identical(tab$unit, "day")
  expect_identical(get_age_scheme("local"), s)
  saveRDS(list(), file)
  expect_identical(age_schemes(), list())
  empty <- list_age_schemes()
  expect_identical(nrow(empty), 0L)
  expect_identical(names(empty), names(tab))
  expect_identical(vapply(empty, typeof, ""), vapply(tab, typeof, ""))
}))

test_that("bad paths and invalid registry contents fail without fallback", registry_test_options({
  file <- tempfile(fileext = ".rds")
  on.exit(unlink(file))
  s <- get_age_scheme("cdc_ilinet_2025")
  for (bad in list(NA_character_, "", "  ", 1, FALSE, character(), c("a", "b"))) {
    options(agecraft.schemes_file = bad)
    expect_error(age_schemes(), "one nonblank file path")
  }
  options(agecraft.schemes_file = file)
  expect_error(age_schemes(), "missing or unreadable")
  options(agecraft.schemes_file = tempdir())
  expect_error(age_schemes(), "missing or unreadable")
  options(agecraft.schemes_file = file)
  writeLines("This is not an RDS registry", file)
  expect_error(age_schemes(), "Cannot read scheme registry")
  invalid <- list(NULL, 1, data.frame(x = 1), list(s),
                  stats::setNames(list(s), ""), stats::setNames(list(s), NA_character_),
                  stats::setNames(list(s, s), rep(s$id, 2)))
  for (bad in invalid) {
    saveRDS(bad, file)
    expect_error(age_schemes(), "named list")
  }
  saveRDS(list(wrong_key = s), file)
  expect_error(age_schemes(), "key must match")
  malformed <- unclass(s)
  malformed$verified <- "yes"
  class(malformed) <- class(s)
  saveRDS(stats::setNames(list(malformed), s$id), file)
  expect_error(age_schemes(), "Invalid scheme.*registry")
  expect_error(list_age_schemes(), "Invalid scheme.*registry")
  expect_error(get_age_scheme(s$id), "Invalid scheme.*registry")
}))

test_that("publication dates retain precision and participate in provenance", registry_test_options({
  g <- age_interval(0, Inf, unit = "year")
  names(g) <- "All"
  make <- function(date) age_scheme(g, "dated", "Dated", provenance = "Example issuer",
    source = "Example citation", reference = "https://example.org", version = "1",
    publication_date = date, verified = TRUE)
  for (date in list(NULL, "2024", "2024-02", "2024-02-29")) {
    s <- make(date)
    expect_identical(s$publication_date, date)
    expect_identical(summary(s)$publication_date, date)
    expect_identical(attr(as.data.frame(s), "scheme_metadata")$publication_date, date)
    expect_identical(unserialize(serialize(s, NULL)), s)
    if (!is.null(date)) {
      expect_match(paste(utils::toBibtex(s), collapse = "\n"), "year = \\{2024\\}")
    }
  }
  for (bad in list(NA_character_, "", "2024-2", "2023-02-29", "2024-02-30",
                   "2024-13", "2024-01-00", c("2024", "2025"), 2024, as.Date("2024-01-01"))) {
    expect_error(make(bad), "publication_date")
  }
  s <- make("2024")
  original <- s
  s$publication_date <- "2025"
  expect_false(s$verified)
  expect_identical(s$derived_from$publication_date, "2024")
  expect_identical(original$publication_date, "2024")
  expect_error(s$publication_date <- "not a date", "publication_date")
  expect_identical(s$publication_date, "2025")
}))
