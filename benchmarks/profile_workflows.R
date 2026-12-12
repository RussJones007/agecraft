# Run from the repository root. Sampling and allocations are separate runs.
pkgload::load_all(quiet = TRUE)
source("benchmarks/benchmark_helpers.R")
set.seed(20261212)
f <- benchmark_fixture(100000L, 20L)
options(agecraft.classify.unmatched = "allow")
for (i in seq_len(3L)) invisible(categorize_age_from_dates(f$births, f$reference, f$scheme))
Rprof("benchmarks/profiling/date_classification.out", interval = .01)
for (i in seq_len(30L)) categorize_age_from_dates(f$births, f$reference, f$scheme)
Rprof(NULL)
capture.output(summaryRprof("benchmarks/profiling/date_classification.out"),
               file = "benchmarks/profiling/date_classification.txt")
Rprofmem("benchmarks/profiling/date_classification_allocations.out")
invisible(categorize_age_from_dates(f$births, f$reference, f$scheme))
Rprofmem(NULL)

# Profile the measured conversion bottleneck independently of the date workflow.
days <- age(f$values, "day")
invisible(as_age(days, "hour"))
Rprof("benchmarks/profiling/unit_conversion.out", interval = .01)
for (i in seq_len(5L)) invisible(as_age(days, "hour"))
Rprof(NULL)
capture.output(summaryRprof("benchmarks/profiling/unit_conversion.out"),
               file = "benchmarks/profiling/unit_conversion.txt")
