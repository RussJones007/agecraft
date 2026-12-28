test_that("scheme inspection preserves provenance and interval coordinates", {
  g <- age_interval(c(0, 5.25), c(5, Inf), unit = "year")
  names(g) <- c("Young", "Older")
  s <- age_scheme(
    warn_overlap = FALSE,
    warn_incomplete = FALSE,
    g,
    "test",
    "Example",
    domain = c(0, Inf),
    source = "Example source",
    reference = "Example citation",
    version = "2026",
    verified = TRUE
  )
  expect_output(print(s), "age_scheme: test")
  expect_identical(print(s), s)
  info <- summary(s)
  expect_false(info$complete)
  expect_false(info$overlaps)
  expect_identical(info$source, s$source)
  expect_identical(info$unit, "year")
  expect_identical(info$n_groups, 2L)
  out <- as.data.frame(s)
  expect_identical(out$label, names(g))
  expect_identical(out$start, ivs::iv_start(g))
  expect_identical(out$end, ivs::iv_end(g))
  expect_true(attr(out, "scheme_metadata")$verified)
  unknown <- summary(age_scheme(g, "unknown", "Unknown"))
  expect_length(unknown$gaps, 1)
  expect_false(unknown$complete)
  expect_true(unknown$domain_inferred)
  altered <- unclass(s)
  altered$intervals <- age_interval(0, 10, unit = "year")
  class(altered) <- "agecraft_scheme"
  expect_error(print(altered), "names")
  expect_error(summary(altered), "names")
  expect_error(as.data.frame(altered), "names")
})

test_that("scheme data frames contain only documented group columns", {
  g <- age_interval(by = c(0, 5, Inf), unit = "year")
  names(g) <- c("Young", "Older")
  s <- age_scheme(g, "table", "Table", source = "Illustrative definition")
  columns <- c("scheme_id", "group_index", "label", "start", "end", "unit")
  for (optional in c(FALSE, TRUE)) {
    out <- as.data.frame(s, row.names = c("first", "second"), optional = optional)
    expect_identical(names(out), columns)
    expect_identical(rownames(out), c("first", "second"))
    expect_identical(out$start, c(0, 5))
    expect_identical(out$end, c(5, Inf))
    expect_identical(out$unit, rep("year", 2))
    expect_identical(attr(out, "scheme_metadata"), s[setdiff(names(s), "intervals")])
  }
  wrapped <- data.frame(value = s)
  expect_identical(names(wrapped), paste0("value.", columns))
  expect_identical(wrapped$value.label, names(g))
})

test_that("scheme summaries describe built-in groups without dumping fields", {
  s <- get_age_scheme("cdc_ilinet_2025")
  before <- serialize(s, NULL)
  info <- summary(s)
  text <- paste(capture.output(result <- withVisible(print(info))), collapse = "\n")
  expect_match(text, "CDC ILINet Age Groups", fixed = TRUE)
  expect_match(text, "5 age groups, measured in years", fixed = TRUE)
  expect_match(text, paste(names(s$intervals), collapse = " | "), fixed = TRUE)
  expect_match(text, "Covers all ages from birth onward, with no gaps or overlaps.", fixed = TRUE)
  expect_match(text, "Source verification: Verified", fixed = TRUE)
  expect_false(grepl("domain_inferred:|<iv|allow_overlap:", text))
  expect_identical(info$group_labels, names(s$intervals))
  expect_identical(result$value, info)
  expect_false(result$visible)
  expect_identical(serialize(s, NULL), before)
})

test_that("summary coverage prose distinguishes limited domains, gaps and overlaps", {
  g <- age_interval(c(18, 40), c(30, 65), unit = "year")
  names(g) <- c("Younger adults", "Older adults")
  s <- age_scheme(g, "adults", "Adults", warn_incomplete = FALSE)
  text <- paste(capture.output(print(summary(s))), collapse = "\n")
  expect_match(text, "Partially covers the age domain [18, 65) years", fixed = TRUE)
  expect_match(text, "Uncovered ages: [30, 40) years", fixed = TRUE)
  expect_match(text, "domain is inferred", fixed = TRUE)
  expect_match(text, "Source: Unknown", fixed = TRUE)
  expect_match(text, "Source verification: Not verified", fixed = TRUE)
  expect_false(grepl("birth onward", text, fixed = TRUE))

  g <- age_interval(c(18, 25), c(40, 65), unit = "year")
  names(g) <- c("First", "Second")
  s <- age_scheme(g, "overlap", "Overlap", allow_overlap = TRUE, domain = c(18, 65), warn_overlap = FALSE)
  text <- paste(capture.output(print(summary(s))), collapse = "\n")
  expect_match(text, "Covers the age domain [18, 65) years, with no gaps; groups overlap.", fixed = TRUE)
  expect_false(grepl("domain is inferred", text, fixed = TRUE))
})
