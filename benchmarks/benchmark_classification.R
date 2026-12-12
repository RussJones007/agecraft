benchmark_classification <- function(f, n, k, scenario, measure) {
  out <- list(
    measure("classification", "public_interval", n, k, scenario,
      function() categorize_age(f$ages, by = f$groups, multiple = "first")),
    measure("classification", "public_scheme", n, k, scenario,
      function() categorize_age(f$ages, by = f$scheme, multiple = "first")),
    measure("classification", "from_dates", n, k, scenario,
      function() categorize_age_from_dates(f$births, f$reference, f$scheme, multiple = "first")),
    measure("classification", "locations", n, k, scenario,
      function() agecraft:::age_interval_locations(f$ages, f$groups)),
    measure("classification", "ivs_between", n, k, scenario,
      function() ivs::iv_locate_between(f$values, f$groups)))
  if (!scenario %in% c("overlap", "nested")) {
    starts <- ivs::iv_start(f$groups)
    ends <- ivs::iv_end(f$groups)
    out[[length(out) + 1L]] <- measure("classification", "findInterval_checked", n, k, scenario,
      function() {
        index <- findInterval(f$values, starts)
        index[index == 0L] <- NA_integer_
        index[which(!is.na(index) & f$values >= ends[index])] <- NA_integer_
        index
      })
  }
  # Dense all-membership output is O(n*k); cap it explicitly.
  if (n * k <= 1e6) out[[length(out) + 1L]] <- measure(
    "classification", "all_memberships", n, k, scenario,
    function() classify_age_scheme(f$ages, f$scheme))
  out
}
