.libPaths(c("/tmp/agecraft-elapsed-baseline", .libPaths()))
library(agecraft)
source("benchmarks/benchmark_helpers.R")
Rcpp::sourceCpp("benchmarks/search_algorithms.cpp")
Rcpp::sourceCpp("benchmarks/elapsed_and_classification/experiments/elapsed.cpp")
set.seed(20261214)
ns <- asNamespace("agecraft")
rows <- list()
add <- function(name, n, k, fun) {
  rows[[length(rows) + 1L]] <<- benchmark_measure("experiments", name, n, k, "equal", fun, 15L)
}
for (n in c(1000L, 100000L, 1000000L)) {
  f <- benchmark_fixture(n, 22)
  labels <- ns$age_interval_labels(f$groups)
  idx <- findInterval(f$values, ivs::iv_start(f$groups))
  add("label_construction", n, 22, function() age_group(labels[idx], f$groups))
  add("integer_construction", n, 22, function() ns$new_age_group(idx, f$groups, labels, "year"))
  for (k in c(5L, 22L, 111L, 1000L)) {
    g <- benchmark_fixture(n, k)
    starts <- ivs::iv_start(g$groups)
    ends <- ivs::iv_end(g$groups)
    search <- function() {
      i <- findInterval(g$values, starts)
      i[i == 0L] <- NA_integer_
      i[which(!is.na(i) & g$values >= ends[i])] <- NA_integer_
      i
    }
    stopifnot(identical(search(), benchmark_search(g$values, starts, ends, FALSE)))
    add("findInterval", n, k, search)
    add("binary_cpp", n, k, function() benchmark_search(g$values, starts, ends, FALSE))
    add("ivs", n, k, function() ivs::iv_locate_between(g$values, g$groups))
  }
  b <- f$births
  e <- rep(f$reference, n)
  old <- function() as.numeric(difftime(e, b, units = "secs")) / 604800
  direct <- function() (as.numeric(e) * 86400 - as.numeric(b) * 86400) / 604800
  naive <- function() (as.numeric(e) - as.numeric(b)) / 7
  stopifnot(identical(old(), direct()))
  add("elapsed_cpp", n, 0, function() elapsed_experiment(as.numeric(b), as.numeric(e), 86400, 604800, FALSE))
  add("elapsed_difftime", n, 0, old)
  add("elapsed_R_seconds", n, 0, direct)
  add("elapsed_R_days", n, 0, naive)
}
write.csv(
  do.call(rbind, rows),
  "benchmarks/elapsed_and_classification/results/experiments.csv",
  row.names = FALSE
)
