benchmark_validation <- function(f, n, k, scenario, measure) {
  codes <- rep.int(1L, n)
  labels <- agecraft:::age_interval_labels(f$groups)
  list(
    measure("validation", "scheme", n, k, scenario,
      function() validate_age_scheme(f$scheme)),
    measure("validation", "interval", n, k, scenario,
      function() agecraft:::validate_age_interval(f$groups)),
    measure("validation", "coverage", n, k, scenario,
      function() agecraft:::age_scheme_coverage(f$groups, c(0, Inf))),
    measure("construction", "age", n, k, scenario,
      function() age(f$values, "year")),
    measure("construction", "group_kernel", n, k, scenario,
      function() agecraft:::new_age_group(codes, f$groups, labels)),
    measure("metadata", "scheme_intervals", n, k, scenario,
      function() interval_definitions(f$scheme)))
}
