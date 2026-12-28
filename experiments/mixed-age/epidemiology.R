# Synthetic shape: neonatal/infant minority plus a broad adult age distribution.
# No claim of representativeness for any particular population.
devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
Rcpp::sourceCpp("experiments/mixed-age/mixed-classify.cpp")
set.seed(14)
out <- list()
for (n in c(1000, 100000, 1000000)) {
  codes <- sample(c(4L, 5L, 6L, 7L), n, TRUE, prob = c(.005, .005, .04, .95))
  values <- numeric(n)
  values[codes == 4] <- sample(0:27, sum(codes == 4), TRUE)
  values[codes == 5] <- sample(1:7, sum(codes == 5), TRUE)
  values[codes == 6] <- sample(1:11, sum(codes == 6), TRUE)
  values[codes == 7] <- pmin(100, 1 + rgamma(sum(codes == 7), shape = 2.5, scale = 16))
  reference <- as.Date("2026-01-01")
  # Approximate durations here generate synthetic birthdays, never classify them.
  elapsed <- round(values * c(NA, NA, NA, 1, 7, 30, 365)[codes])
  birth <- reference - elapsed
  s <- mixed_scheme()
  for (mode in c("D_native", "staged", "materialized_record")) {
    f <- switch(
      mode,
      D_native = function() mixed_classify_cpp(as.numeric(birth), as.numeric(reference), s$value, s$code),
      staged = function() classify_staged(birth, reference),
      materialized_record = function() classify_mixed_staged(birth, reference)
    )
    z <- bench::mark(f(), iterations = 3, min_time = 0, check = FALSE, filter_gc = FALSE)
    out[[length(out) + 1L]] <- data.frame(
      n,
      representation = mode,
      seconds = as.double(z$median),
      allocated_bytes = as.double(z$mem_alloc),
      gc = z$n_gc
    )
  }
  if (n == 1000000) {
    write.csv(
      as.data.frame(table(unit = unit_dictionary[codes])),
      "experiments/mixed-age/results/epidemiologic-counts.csv",
      row.names = FALSE
    )
  }
}
write.csv(do.call(rbind, out), "experiments/mixed-age/results/epidemiology.csv", row.names = FALSE)
