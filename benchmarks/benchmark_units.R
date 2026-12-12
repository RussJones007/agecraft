benchmark_units <- function(f, n, k, scenario, measure) {
  days <- age(f$values, "day")
  offsets <- age(f$values, "hour")
  hours <- age_interval(breaks = c(0, 24, 240, Inf), unit = "hour")
  list(
    measure("arithmetic", "same_unit_addition", n, k, scenario,
      function() days + days),
    measure("arithmetic", "elapsed_unit_addition", n, k, scenario,
      function() days + offsets),
    measure("units", "days_to_hours", n, k, scenario,
      function() as_age(days, "hour")),
    measure("units", "years_to_months_approx", n, k, scenario,
      function() as_age(f$ages, "month", allow_approx = TRUE)),
    measure("units", "classify_age_to_group", n, 3L, scenario,
      function() categorize_age(days, by = hours)),
    measure("units", "classify_group_to_age", n, 3L, scenario,
      function() categorize_age(days, by = hours, convert_units = "group_to_age")))
}
