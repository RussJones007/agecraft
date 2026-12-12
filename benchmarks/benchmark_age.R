benchmark_age <- function(f, n, k, scenario, measure) {
  refs <- f$reference + rep(0:365, length.out = n)
  kernel_refs <- rep(f$reference, n)
  out <- lapply(c("year", "month", "week", "day", "hour", "minute", "second"), function(u)
    measure("age", paste0("calculate_", u), n, k, scenario,
      function() calculate_age(f$births, f$reference, unit = u)))
  out[[length(out) + 1L]] <- measure("age", "year_vector_reference", n, k, scenario,
    function() calculate_age(f$births, refs))
  out[[length(out) + 1L]] <- measure("age", "year_feb28", n, k, scenario,
    function() calculate_age(f$births, refs, leap_day = "feb28"))
  out[[length(out) + 1L]] <- measure("age", "calendar_kernel", n, k, scenario,
    function() agecraft:::calendar_age_cpp(f$births, kernel_refs, TRUE, TRUE, TRUE))
  out
}
