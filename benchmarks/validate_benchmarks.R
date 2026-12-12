# Independent exact membership oracle for benchmark fixtures, outside timings.
pkgload::load_all(quiet = TRUE)
source("benchmarks/benchmark_helpers.R")
options(agecraft.classify.unmatched = "allow")
set.seed(20261212)
checks <- 0L
for (scenario in c("equal", "unequal", "gaps", "overlap", "nested", "sorted")) {
  f <- benchmark_fixture(1000L, 20L, scenario)
  starts <- ivs::iv_start(f$groups); ends <- ivs::iv_end(f$groups)
  locations <- agecraft:::age_interval_locations(f$ages, f$groups)
  for (i in seq_along(f$values)) {
    expected <- which(!is.na(f$values[i]) & starts <= f$values[i] & f$values[i] < ends)
    actual <- locations$haystack[locations$needles == i]
    actual <- actual[!is.na(actual)]
    stopifnot(identical(sort(as.integer(actual)), as.integer(expected)))
    checks <- checks + 1L
  }
  direct <- categorize_age_from_dates(f$births, f$reference, f$scheme, multiple = "first")
  staged <- categorize_age(calculate_age(f$births, f$reference), by = f$scheme, multiple = "first")
  stopifnot(identical(direct, staged))
}
cat(checks, "exact membership comparisons and six date-workflow equivalence checks passed\n")
