# Run from the checkout root: Rscript benchmarks/mixed-unit-scheme/benchmark.R
# Synthetic inputs; paired workloads share identical normalized coordinates.
devtools::load_all(quiet = TRUE)
stopifnot(requireNamespace("bench", quietly = TRUE))
path <- "benchmarks/mixed-unit-scheme"
bands <- data.frame(
  start = c(0, 7, 28, 6, 1),
  end = c(7, 28, 6, 1, Inf),
  start_unit = c("day", "day", "day", "month", "year"),
  end_unit = c("day", "day", "month", "year", "year"),
  label = c("early", "late", "young", "older", "year_plus")
)
mixed <- mixed_age_scheme(bands, "mixed", "Mixed bands", domain = c(0, Inf))
ordinary <- age_scheme(interval_definitions(mixed), "ordinary", "Normalized day bands", domain = c(0, Inf))
ordinary_intervals <- interval_definitions(ordinary)
results <- list()
record <- function(result, n, operation) {
  data.frame(
    n = n,
    operation = operation,
    implementation = as.character(result$expression),
    median_ms = as.numeric(result$median) * 1000,
    min_ms = as.numeric(result$min) * 1000,
    allocated_bytes = as.numeric(result$mem_alloc),
    iterations = result$n_itr,
    gc = result$n_gc
  )
}
set.seed(20261215)
for (n in c(10L, 1000L, 100000L, 1000000L)) {
  days <- age(runif(n, 0, 800), "day")
  months <- age(as.numeric(days) / mixed$conversion_rules$factors[["month"]], "month")
  birth <- as.Date("2020-01-01")
  reference <- birth + floor(as.numeric(days))
  stopifnot(identical(categorize_age(days, by = mixed), categorize_age(days, by = ordinary)))
  a <- categorize_age(months, by = mixed)
  b <- age_group(x = months, by = ordinary, allow_approx = TRUE)
  stopifnot(identical(a, b))
  stopifnot(identical(
    categorize_age_from_dates(birth, reference, mixed),
    categorize_age_from_dates(birth, reference, ordinary)
  ))
  it <- if (n < 100000L) 20L else 7L
  results[[length(results) + 1L]] <- record(
    bench::mark(
      mixed = categorize_age(days, by = mixed),
      ordinary = categorize_age(days, by = ordinary),
      iterations = it,
      check = FALSE
    ),
    n,
    "day classification"
  )
  results[[length(results) + 1L]] <- record(
    bench::mark(
      mixed = categorize_age(months, by = mixed),
      ordinary = age_group(x = months, by = ordinary, allow_approx = TRUE),
      iterations = it,
      check = FALSE
    ),
    n,
    "month conversion and classification"
  )
  results[[length(results) + 1L]] <- record(
    bench::mark(
      mixed = categorize_age_from_dates(birth, reference, mixed),
      ordinary = categorize_age_from_dates(birth, reference, ordinary),
      iterations = it,
      check = FALSE
    ),
    n,
    "elapsed-date classification"
  )
  results[[length(results) + 1L]] <- record(
    bench::mark(
      mixed = classify_age_scheme(days, mixed),
      ordinary = classify_age_scheme(days, ordinary),
      iterations = it,
      check = FALSE
    ),
    n,
    "all memberships"
  )
}
results[[length(results) + 1L]] <- record(
  bench::mark(
    mixed = mixed_age_scheme(bands, "mixed", "Mixed bands", domain = c(0, Inf)),
    ordinary = age_scheme(ordinary_intervals, "ordinary", "Normalized day bands", domain = c(0, Inf)),
    iterations = 30,
    check = FALSE
  ),
  5,
  "construct five bands"
)
results[[length(results) + 1L]] <- record(
  bench::mark(
    mixed = agecraft:::validate_age_scheme(mixed),
    ordinary = agecraft:::validate_age_scheme(ordinary),
    iterations = 30,
    check = FALSE
  ),
  5,
  "validate five bands"
)
write.csv(do.call(rbind, results), file.path(path, "results.csv"), row.names = FALSE)
write.csv(
  data.frame(
    implementation = c("mixed", "ordinary"),
    object_bytes = c(as.numeric(object.size(mixed)), as.numeric(object.size(ordinary)))
  ),
  file.path(path, "object-sizes.csv"),
  row.names = FALSE
)
capture.output(sessionInfo(), file = file.path(path, "session-info.txt"))
dput(mixed$conversion_rules, file = file.path(path, "conversion-rules.R"))
for (file in c("session-info.txt", "conversion-rules.R")) {
  target <- file.path(path, file)
  writeLines(trimws(readLines(target), which = "right"), target)
}
cat("Paired output equality checks passed at every size. Results saved.\n")
