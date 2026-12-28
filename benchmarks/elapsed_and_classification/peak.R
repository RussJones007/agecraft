# /usr/bin/time -v Rscript .../peak.R baseline|optimized classification|elapsed library
args <- commandArgs(TRUE)
.libPaths(c(args[3], .libPaths()))
library(agecraft)
options(agecraft.classify.unmatched = "allow")
set.seed(20261214)
n <- 10000000L
if (args[2] == "classification") {
  x <- age(runif(n, 0, 110), "year")
  g <- age_interval(breaks = c(seq(0, 110, 5), Inf), unit = "year")
  invisible(gc())
  result <- categorize_age(x, by = g)
} else {
  x <- as.Date("2020-01-01") - sample.int(10000L, n, TRUE)
  invisible(gc())
  result <- calculate_age(x, as.Date("2025-01-01"), "week", "numeric")
}
stopifnot(length(result) == n)
