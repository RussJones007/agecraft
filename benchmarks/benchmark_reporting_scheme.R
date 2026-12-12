# Supplement the stress grid with illustrative reporting bands.
# Run after the main runner, without concurrent profiling or benchmarking.
pkgload::load_all(quiet = TRUE)
source("benchmarks/benchmark_helpers.R")
source("benchmarks/benchmark_classification.R")
set.seed(20261212)
options(agecraft.classify.unmatched = "allow")
f <- benchmark_fixture(10000L, 5L)
f$groups <- age_interval(breaks = c(0, 1, 5, 18, 65, Inf), unit = "year")
names(f$groups) <- c("Infant", "Preschool", "School", "Adult", "Older adult")
f$scheme <- age_scheme(f$groups, "illustrative", "Illustrative reporting bands")
measure <- function(...) benchmark_measure(..., iterations = 5L)
rows <- benchmark_classification(f, 10000L, 5L, "illustrative_reporting", measure)
utils::write.csv(do.call(rbind, rows), "benchmarks/results/reporting_scheme.csv", row.names = FALSE)
