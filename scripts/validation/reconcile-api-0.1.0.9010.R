# Reconstruct only the explicitly reviewed integration API baseline.
# Run from the checkout root; requires the two pinned commits.
read_fixture <- function(ref) {
  f <- tempfile()
  on.exit(unlink(f))
  stopifnot(system2("git", c("show", paste0(ref, ":tests/testthat/fixtures/release-api-0.1.0.rds")), stdout = f) == 0)
  readRDS(f)
}
base_ref <- system2("git", c("merge-base", "03d7f7ab686fbe65070890d330ddc5eb31754057", "539d44dfe500ab448368263df1424fa80ebacb9d"), stdout = TRUE)
b <- read_fixture(base_ref)
m <- read_fixture("03d7f7ab686fbe65070890d330ddc5eb31754057")
r <- read_fixture("539d44dfe500ab448368263df1424fa80ebacb9d")
stopifnot(identical(m$target, b$target), identical(r$target, b$target),
          identical(m$class_hierarchy, b$class_hierarchy),
          identical(r$class_hierarchy, b$class_hierarchy),
          setequal(setdiff(m$exports, b$exports), c("mixed_age_scheme", "is_mixed_age_scheme")),
          identical(setdiff(r$exports, b$exports), "map_age_intervals"),
          length(setdiff(b$exports, m$exports)) == 0L,
          length(setdiff(b$exports, r$exports)) == 0L,
          identical(m$formals[b$exports], b$formals),
          identical(r$s3_methods, b$s3_methods),
          identical(r$method_formals, b$method_formals))
expected <- b$formals
names(expected$age_interval)[names(expected$age_interval) == "breaks"] <- "by"
expected$age_interval <- as.pairlist(c(as.list(expected$age_interval), list(lower = 0, upper = 80)))
expected$categorize_age$upper <- 80
expected$age_cat$upper <- 80
expected$age.cat$.upper <- 80
stopifnot(identical(r$formals[b$exports], expected),
          identical(r$formals$map_age_intervals, as.pairlist(alist(source = , target = , unit = NULL))),
          identical(m$formals$mixed_age_scheme, as.pairlist(alist(bands = , id = , name = , conversion_rules = NULL, ... = ))),
          identical(m$formals$is_mixed_age_scheme, as.pairlist(alist(x = ))),
          identical(m$method_formals[names(b$method_formals)], b$method_formals))
extra <- setdiff(m$s3_methods[, 3], b$s3_methods[, 3])
stopifnot(setequal(extra, c("as.data.frame.agecraft_mixed_scheme", "format.agecraft_mixed_scheme", "print.agecraft_mixed_scheme")))
kept <- m$s3_methods[!m$s3_methods[, 3] %in% extra, , drop = FALSE]
stopifnot(identical(unname(kept), b$s3_methods))
combined <- m
combined$exports <- sort(union(m$exports, r$exports), method = "radix")
combined$formals[names(expected)] <- expected
combined$formals$map_age_intervals <- r$formals$map_age_intervals
combined$formals <- combined$formals[combined$exports]
stopifnot(length(combined$exports) == 33L, nrow(combined$s3_methods) == 115L)
saveRDS(combined, "tests/testthat/fixtures/release-api-0.1.0.rds", version = 3)
cat("Historical fixtures audited against explicit approved changes; combined 33 exports, 115 methods.\n")
