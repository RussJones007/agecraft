test_that("scheme formatting is concise and does not imply authority or coverage", {
  for (unit in c("day", "week", "month", "year")) {
    for (allow_overlap in c(FALSE, TRUE)) {
      g <- age_interval(c(0, 5), c(5, 10), unit = unit)
      names(g) <- c("Young", "Older")
      s <- age_scheme(
        g,
        "example",
        "Example",
        allow_overlap = allow_overlap,
        domain = c(0, 20),
        warn_incomplete = FALSE
      )
      saved <- serialize(s, NULL)
      text <- format(s)
      expect_type(text, "character")
      expect_length(text, 1)
      expect_match(text, "2 intervals")
      expect_match(text, paste0("allow_overlap=", allow_overlap), fixed = TRUE)
      expect_match(text, unit, fixed = TRUE)
      expect_false(grepl("verified|complete|official", text))
      expect_identical(serialize(s, NULL), saved)
    }
  }
  g <- age_interval(c(0, 2), c(5, Inf), unit = "year")
  names(g) <- c("Young", "Older")
  s <- age_scheme(
    g,
    "test",
    "Test",
    allow_overlap = TRUE,
    warn_overlap = FALSE,
    source = "Source",
    reference = "Reference",
    version = "2026",
    verified = TRUE
  )
  expect_match(format(s), "allow_overlap=TRUE", fixed = TRUE)
  s$name <- paste0("Long\n", strrep("title ", 30))
  expect_false(grepl("\n", format(s)))
  expect_lt(nchar(format(s)), 130)
  s$intervals <- age_interval(c(0, 3), c(5, Inf), unit = "year") |>
    stats::setNames(c("Young", "Older"))
  expect_match(format(s), s$id, fixed = TRUE)
  expect_false(s$verified)
  expect_error(format(s, unused = TRUE), "must be empty")
  raw <- unclass(s)
  raw$intervals <- age_interval(0, Inf)
  class(raw) <- "agecraft_scheme"
  expect_error(format(raw))
  expect_true(is.function(getS3method("format", "agecraft_scheme")))
})
