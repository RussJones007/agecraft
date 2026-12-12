# Reference binding is replaced outside timed expressions, then restored.
pkgload::load_all(quiet = TRUE)
source("benchmarks/benchmark_helpers.R")
reference_env <- new.env(parent = asNamespace("agecraft"))
eval(parse(text = system("git show 21ab4e4:R/age-interval-classify.R", intern = TRUE)), reference_env)
reference <- reference_env$age_convert_values
out <- "benchmarks/results/unit_conversion"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
options(agecraft.classify.unmatched = "allow")
set.seed(20261212)
rows <- list()
measure_pair <- function(n, operation, fun, iterations = 10L) {
  message(operation, " n=", n)
  expected <- testthat::with_mocked_bindings(fun(), age_convert_values = reference, .package = "agecraft")
  stopifnot(identical(expected, fun()))
  old <- testthat::with_mocked_bindings(
    benchmark_measure("unit_conversion", "reference", n, 3L, operation, fun, iterations),
    age_convert_values = reference, .package = "agecraft")
  new <- benchmark_measure("unit_conversion", "optimized", n, 3L, operation, fun, iterations)
  rows <<- c(rows, list(old, new))
  write.csv(do.call(rbind, rows), file.path(out, "measurements.csv"), row.names = FALSE)
}
groups <- age_interval(breaks = c(0, 24, 240, Inf), unit = "hour")
for (n in c(100L, 1000L, 10000L, 100000L)) {
  values <- runif(n, 0, 100)
  values[seq.int(1L, n, by = 97L)] <- NA_real_
  ages <- age(values, "day")
  measure_pair(n, "private_day_hour", function() agecraft:::age_convert_values(values, "day", "hour"))
  measure_pair(n, "public_as_age", function() as_age(ages, "hour"))
  measure_pair(n, "public_classification", function() categorize_age(ages, by = groups))
}
# Keep the expensive million-row reference bounded while measuring end-to-end work.
n <- 1000000L
ages <- age(runif(n, 0, 100), "day")
ages[seq.int(1L, n, by = 97L)] <- NA_real_
measure_pair(n, "public_classification", function() categorize_age(ages, by = groups), 3L)
values <- runif(100000L, 0, 100)
measure_pair(100000L, "private_year_month_approx", function()
  agecraft:::age_convert_values(values, "year", "month"))
metadata <- list(commit = system("git rev-parse HEAD", intern = TRUE),
  dirty = system("git status --short", intern = TRUE), reference = "21ab4e4",
  source_md5 = tools::md5sum("R/age-interval-classify.R"), seed = 20261212,
  session = sessionInfo(), system = Sys.info(),
  cpu = if (file.exists("/proc/cpuinfo")) head(readLines("/proc/cpuinfo"),8L) else NA,
  finished = Sys.time())
saveRDS(metadata, file.path(out, "environment.rds"))
capture.output(str(metadata), file = file.path(out, "environment.txt"))
