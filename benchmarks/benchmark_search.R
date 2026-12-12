# Raw search alternatives, separate from the fused end-to-end comparison.
pkgload::load_all(quiet = TRUE)
source("benchmarks/benchmark_helpers.R")
Rcpp::sourceCpp("benchmarks/search_algorithms.cpp")
set.seed(20261212)
rows <- list()
for (k in c(5L, 10L, 20L, 100L, 1000L)) {
  f <- benchmark_fixture(100000L, k)
  starts <- ivs::iv_start(f$groups); ends <- ivs::iv_end(f$groups)
  base <- function() {
    index <- findInterval(f$values, starts)
    index[index == 0L] <- NA_integer_
    index[which(!is.na(index) & f$values >= ends[index])] <- NA_integer_
    index
  }
  funcs <- list(linear = function() benchmark_search(f$values, starts, ends, TRUE),
                binary = function() benchmark_search(f$values, starts, ends, FALSE),
                findInterval = base)
  stopifnot(identical(funcs$linear(), base()), identical(funcs$binary(), base()))
  for (name in names(funcs)) rows[[length(rows) + 1L]] <-
    benchmark_measure("search", name, 100000L, k, "equal", funcs[[name]], 10L)
}
write.csv(do.call(rbind, rows), "benchmarks/results/search_algorithms.csv", row.names = FALSE)
