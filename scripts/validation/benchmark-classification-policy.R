# Supplemental complete-coverage workload with real default diagnostics enabled.
# Run after the main benchmark, without other benchmark/check processes:
# Rscript scripts/validation/benchmark-classification-policy.R OUTPUT_CSV
devtools::load_all(quiet = TRUE)
stopifnot(requireNamespace("bench", quietly = TRUE))
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
set.seed(20261210)
n <- 1000000L
birth <- as.Date("1920-01-01") + sample.int(37000L, n, replace = TRUE) - 1L
birth[seq.int(1L, n, by = 101L)] <- NA
reference <- as.Date("2026-02-28")
g <- age_interval(by = c(seq(0, 100, 5), Inf), unit = "year")
names(g) <- paste0("Band ", seq_along(g))
s <- age_scheme(g, "benchmark", "Benchmark")
a <- calculate_age(birth, reference)
rows <- list()
reference_result <- NULL
for (policy in c("allow", "warn")) {
  options(agecraft.classify.unmatched = policy)
  for (task in c("numeric_factor", "date_factor")) {
    f <- if (task == "numeric_factor") {
      function() categorize_age(a, by = s)
    } else {
      function() categorize_age_from_dates(birth, reference, by = s)
    }
    result <- f()
    if (is.null(reference_result)) {
      reference_result <- result
    }
    stopifnot(identical(result, reference_result))
    gc()
    measured <- bench::mark(f(), iterations = 5L, check = FALSE, filter_gc = FALSE)
    rows[[length(rows) + 1L]] <- data.frame(
      task = task,
      n = n,
      policy = policy,
      median_ms = as.numeric(measured$median) * 1000,
      allocated_bytes = as.numeric(measured$mem_alloc),
      iterations = measured$n_itr,
      garbage_collections = measured$n_gc
    )
  }
}
write.csv(do.call(rbind, rows), args[1], row.names = FALSE)
print(do.call(rbind, rows), row.names = FALSE)
