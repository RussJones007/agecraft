benchmark_intervals <- function(f, n, k, scenario, measure) {
  observations <- age_interval(f$values, f$values + .01, unit = "year")
  out <- list(
    measure("intervals", "containment_locations", n, k, scenario,
      function() agecraft:::age_interval_locations(observations, f$groups)),
    measure("intervals", "has_overlaps", n, k, scenario,
      function() has_overlaps(f$groups)))
  for (op in c("intersection", "union", "difference", "membership", "ordering", "crosswalk")) {
    # Pairwise APIs necessarily emit k^2 rows. Do not confuse this with n scaling.
    out[[length(out) + 1L]] <- local({
      operation <- op
      measure("intervals", operation, n, k, scenario,
        function() compare_age_intervals(f$groups, f$groups, operation = operation))
    })
  }
  out
}
