# Inputs are prepared before timed expressions. No packages are installed here.
benchmark_measure <- function(suite, operation, n, k, scenario, fun, iterations) {
  for (i in seq_len(3L)) fun() # Warm dispatch, JIT and lazy initialization.
  result <- bench::mark(fun(), iterations = iterations, check = FALSE,
                        filter_gc = FALSE, memory = TRUE)
  times <- as.numeric(result$time[[1]])
  data.frame(suite, operation, n, k, scenario,
    median_seconds = as.numeric(result$median),
    q25_seconds = unname(quantile(times, .25)),
    q75_seconds = unname(quantile(times, .75)),
    min_seconds = min(times), max_seconds = max(times),
    iterations_per_second = as.numeric(result$`itr/sec`),
    allocated_bytes = as.numeric(result$mem_alloc),
    gc_per_second = as.numeric(result$`gc/sec`),
    iterations = result$n_itr, garbage_collections = result$n_gc)
}

benchmark_fixture <- function(n, k, scenario = "equal") {
  cuts <- seq(0, 100, length.out = k + 1L)
  if (scenario == "unequal") cuts <- 100 * (cuts / 100)^2
  starts <- head(cuts, -1L)
  ends <- tail(cuts, -1L)
  ends[k] <- Inf
  if (scenario == "gaps") ends[-k] <- ends[-k] - 20 / k
  if (scenario == "overlap") ends[-k] <- ends[-k] + 50 / k
  if (scenario == "nested") { starts <- seq(0, 40, length.out = k); ends <- 100 - starts }
  groups <- age_interval(starts, ends, unit = "year")
  names(groups) <- paste0("band", seq_len(k))
  scheme <- age_scheme(groups, "benchmark", "Synthetic benchmark scheme",
    type = if (scenario %in% c("overlap", "nested")) "classification" else "partition",
    domain = c(0, Inf), warn_overlap = FALSE, warn_incomplete = FALSE)
  values <- runif(n, 0, 100)
  # Inject exact boundaries and missingness in every fixture.
  take <- seq_len(min(n, k))
  values[take] <- starts[take]
  values[seq.int(1L, n, by = 97L)] <- NA_real_
  if (scenario == "sorted") values <- sort(values, na.last = TRUE)
  births <- as.Date("2025-03-01") - sample.int(36525L, n, replace = TRUE)
  births[seq.int(1L, n, by = 97L)] <- NA
  births[seq.int(2L, n, by = 101L)] <- as.Date("2000-02-29")
  list(values = values, ages = age(values, "year"), groups = groups,
       scheme = scheme, births = births, reference = as.Date("2025-03-01"))
}
