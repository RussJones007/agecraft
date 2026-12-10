warning_groups <- function(start = c(0, 4), end = c(6, 10)) {
  g <- age_interval(start, end, unit = "year")
  names(g) <- paste0("G", seq_along(start))
  g
}

test_that("construction warns independently and permits intentional opt-outs", {
  g <- warning_groups()
  expect_warning(s <- age_scheme(g, "x", "X", type = "classification"),
                 class = "agecraft_overlap_warning")
  expect_no_warning(age_scheme(g, "x", "X", type = "classification", warn_overlap = FALSE))
  expect_error(age_scheme(g, "x", "X", warn_overlap = FALSE), "must not overlap")
  adult <- warning_groups(c(18, 40), c(40, 65))
  expect_no_warning(age_scheme(adult, "x", "X"))
  expect_warning(age_scheme(adult, "x", "X", domain = c(0, Inf)),
                 "\\[0, 18\\).*\\[65, Inf\\)", class = "agecraft_incomplete_warning")
  expect_no_warning(age_scheme(adult, "x", "X", domain = c(0, Inf), warn_incomplete = FALSE))
  expect_error(age_scheme(adult, "x", "X", domain = c(20, 60), warn_incomplete = FALSE),
               "within domain")
  seen <- character()
  withCallingHandlers(age_scheme(g, "x", "X", type = "classification", domain = c(0, Inf)),
    warning = function(w) {
      seen <<- c(seen, class(w)[1])
      invokeRestart("muffleWarning")
    })
  expect_identical(seen, c("agecraft_overlap_warning", "agecraft_incomplete_warning"))
  for (arg in c("warn_overlap", "warn_incomplete")) {
    for (value in list(NA, NULL, 1, "FALSE", c(TRUE, FALSE))) {
      args <- list(adult, "x", "X")
      args[arg] <- list(value)
      expect_error(do.call(age_scheme, args), "must be TRUE or FALSE")
    }
  }
})

test_that("diagnostics belong to meaningful edits and preferences survive", {
  g <- warning_groups(c(0, 5), c(5, 10))
  s <- age_scheme(g, "x", "X", type = "classification", domain = c(0, 10))
  expect_warning(s$intervals <- warning_groups(), class = "agecraft_overlap_warning")
  expect_no_warning(s$notes <- "Descriptive edit")
  expect_no_warning(s$intervals <- s$intervals)
  expect_no_warning(summary(s))
  expect_no_warning(validate_age_scheme(s))
  expect_no_warning(capture.output(print(s)))
  expect_no_warning(has_overlaps(s))
  expect_warning(s$domain <- c(0, Inf), class = "agecraft_incomplete_warning")
  expect_warning(s$intervals <- warning_groups(c(0, 6), c(5, 10)),
                 class = "agecraft_incomplete_warning")
  expect_no_warning(s$notes <- "Still intentionally incomplete")
  quiet <- age_scheme(g, "quiet", "Quiet", type = "classification",
                       domain = c(0, Inf), warn_overlap = FALSE, warn_incomplete = FALSE)
  quiet <- unserialize(serialize(quiet, NULL))
  expect_no_warning(quiet$intervals <- warning_groups())
  expect_no_warning(quiet$domain <- c(0, 20))
  expect_true(has_overlaps(quiet))
  expect_false(summary(quiet)$complete)
  expect_identical(quiet$derived_from$id, "quiet")
  broken <- quiet
  attr(broken, "warn_overlap") <- NA
  expect_error(validate_age_scheme(broken), "warn_overlap must be TRUE or FALSE")
})
