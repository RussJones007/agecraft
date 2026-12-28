devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
Rcpp::sourceCpp("experiments/mixed-age/mixed-classify.cpp")
set.seed(13)
rows <- list()
measure <- function(f, n, operation, representation) {
  b <- bench::mark(f(), iterations = 3, min_time = 0, check = FALSE, filter_gc = FALSE)
  rows[[length(rows) + 1L]] <<- data.frame(
    n,
    operation,
    representation,
    seconds = as.double(b$median),
    allocated_bytes = as.double(b$mem_alloc),
    gc = b$n_gc
  )
}
for (n in 10^(1:6)) {
  message(n)
  for (storage in c("raw", "integer")) {
    x <- record_age(runif(n, 0, 100), "week", storage)
    y <- record_age(mixed_values(x) * 7, "day", storage)
    measure(function() mixed_compare(x, y), n, "cross_fixed_comparison", storage)
    measure(function() normalize_mixed(x, "day"), n, "exact_fixed_conversion", storage)
    measure(function() normalize_mixed(x, "year", TRUE), n, "approx_calendar_conversion", storage)
    measure(
      function() normalize_mixed(record_age(mixed_values(x), "year", storage), "year"),
      n,
      "mixed_to_homogeneous",
      storage
    )
  }
  b <- as.Date("1980-01-01") + sample(0:16000, n, TRUE)
  r <- as.Date("2026-01-01")
  s <- mixed_scheme()
  measure(function() classify_mixed_staged(b, r), n, "materialized_mixed_classification", "B_raw")
  # Calendar-aware comparisons use exact anniversary dates resolved from births.
  measure(
    function() {
      d <- boundary_days(s, b)
      d[[5]] < d[[6]]
    },
    n,
    "calendar_anniversary_comparison",
    "D_R"
  )
  measure(
    function() agecraft::age_interval(by = c(0, 1, 5, 18, 65, Inf), unit = "year"),
    n,
    "interval_validation",
    "baseline"
  )
  measure(
    function() {
      iv <- agecraft::age_interval(by = c(0, 1, 5, 18, 65, Inf), unit = "year")
      names(iv) <- letters[1:5]
      agecraft::age_scheme(iv, id = "experiment", name = "Experiment")
    },
    n,
    "scheme_validation",
    "baseline"
  )
}
write.csv(do.call(rbind, rows), "experiments/mixed-age/results/supplement.csv", row.names = FALSE)
# Repeated conversion and distinguishable error sources.
v <- c(1, 7, 28, 365, 366, 10000, .1, .3)
x <- agecraft::age(v, "day")
for (i in 1:100) {
  x <- agecraft::as_age(agecraft::as_age(x, "year", allow_approx = TRUE), "day", allow_approx = TRUE)
}
write.csv(
  data.frame(days = v, after_100_roundtrips = as.numeric(x), absolute_error = abs(v - as.numeric(x))),
  "experiments/mixed-age/results/precision.csv",
  row.names = FALSE
)
