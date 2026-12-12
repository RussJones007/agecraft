# Run from repository root: Rscript benchmarks/benchmark_shared_scheme.R OUTPUT.csv
pkgload::load_all(quiet = TRUE)
source('benchmarks/benchmark_helpers.R')
set.seed(20261212)
f <- benchmark_fixture(100000L, 20L)
operations <- list(
  construct = function() age_scheme(f$groups, 'benchmark', 'Synthetic benchmark scheme'),
  validate = function() validate_age_scheme(f$scheme),
  coverage = function() age_scheme_coverage(f$groups, NULL),
  modify = function() {s <- f$scheme; s$notes <- 'Local note'; s},
  summary = function() summary(f$scheme),
  classify = function() categorize_age(f$ages, by = f$scheme),
  fused = function() categorize_age_from_dates(f$births, f$reference, by = f$scheme))
rows <- lapply(names(operations), function(n) benchmark_measure('shared_scheme', n,
  100000L, 20L, 'disjoint', operations[[n]], iterations = 15L))
write.csv(do.call(rbind, rows), commandArgs(TRUE)[1], row.names = FALSE)
