# Run after benchmark, memory audit, native refresh and report generation.
p <- "experiments/mixed-age/results"
t <- read.csv(file.path(p, "timings.csv"))
m <- read.csv(file.path(p, "objects-audited.csv"))
stopifnot(isTRUE(all.equal(sort(unique(t$n)), 10^(1:7))))
stopifnot(nrow(m) == 7L * 6L * 9L)
stopifnot(!anyDuplicated(m[c("n", "distribution", "representation")]))
construct <- subset(t, operation == "validated_constructor")
stopifnot(nrow(construct) == 7L * 6L * 9L)
stopifnot(all(is.finite(t$seconds)), all(t$seconds > 0), all(t$allocated_bytes >= 0))
stopifnot(!anyDuplicated(t[c("n", "distribution", "representation", "operation")]))
errors <- read.csv(file.path(p, "benchmark-errors.csv"))
stopifnot(all(errors$representation %in% c("B_raw", "B_integer")), all(errors$operation == "group_summarise"))
# All measurements successful or explicitly unsupported, no swallowed crashes.
stopifnot(nrow(errors) == 6L * 6L * 2L)
raw <- subset(m, n == 1e6 & representation == "B_raw")
integer <- subset(m, n == 1e6 & representation == "B_integer")
stopifnot(all(abs(integer$bytes - raw$bytes - 3e6) < 1000))
writeLines(
  c(
    sprintf("timing rows: %d", nrow(t)),
    sprintf("audited object rows: %d", nrow(m)),
    sprintf("expected unsupported grouping rows: %d", nrow(errors)),
    "All seven sizes, six distributions, nine constructors and uniqueness checks passed."
  ),
  file.path(p, "grid-verification.txt")
)
