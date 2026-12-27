args <- commandArgs(TRUE)
.libPaths(c(args[2], .libPaths()))
library(agecraft)
source("benchmarks/benchmark_helpers.R")
set.seed(20261222)
results <- list()
outputs <- list()
add <- function(operation, n, fun) {
  outputs[[operation]] <<- fun()
  results[[length(results) + 1L]] <<- benchmark_measure(args[1], operation, n, 22, "integration", fun, 15L)
}
if (args[1] != "revision") {
  f <- benchmark_fixture(1000000L, 22)
  options(agecraft.classify.unmatched = "warn")
  add("existing_age_classification", 1e6, function() categorize_age(f$ages, by = f$scheme))
  add("regular_width_classification", 1e6, function() age_group(x = f$ages, by = age_interval(by = 5, upper = 110, above = " +")))
  f <- benchmark_fixture(100000L, 22)
  add("fixed_day_numeric", 1e5, function() calculate_age(f$births, f$reference, "day", "numeric"))
  add("fixed_week_age", 1e5, function() calculate_age(f$births, f$reference, "week", "age"))
  bands <- data.frame(start = c(0, 7, 28, 6, 1), end = c(7, 28, 6, 1, Inf),
                      start_unit = c("day", "day", "day", "month", "year"),
                      end_unit = c("day", "day", "month", "year", "year"),
                      label = c("early", "late", "young", "older", "year_plus"))
  mixed <- mixed_age_scheme(bands, "mixed", "Mixed bands", domain = c(0, Inf))
  ordinary <- age_scheme(age_intervals(mixed), "ordinary", "Normalized day bands", domain = c(0, Inf))
  days <- age(runif(1000000, 0, 800), "day")
  months <- age(as.numeric(days) / mixed$conversion_rules$factors[["month"]], "month")
  birth <- as.Date("2020-01-01")
  reference <- birth + floor(as.numeric(days))
  stopifnot(identical(categorize_age(days, by = mixed), categorize_age(days, by = ordinary)),
            identical(categorize_age(months, by = mixed), age_group(x = months, by = ordinary, allow_approx = TRUE)),
            identical(categorize_age_from_dates(birth, reference, mixed), categorize_age_from_dates(birth, reference, ordinary)))
  add("mixed_day_classification", 1e6, function() categorize_age(days, by = mixed))
  add("mixed_month_classification", 1e6, function() categorize_age(months, by = mixed))
  add("mixed_elapsed_dates", 1e6, function() categorize_age_from_dates(birth, reference, mixed))
  add("mixed_all_memberships", 1e6, function() classify_age_scheme(days, mixed))
}
if (exists("map_age_intervals")) {
  source <- as_age_interval(0:1000, unit = "year")
  target <- as_age_interval(seq(0, 1000, 10), unit = "year")
  add("exact_mapping", 1000, function() map_age_intervals(source, target))
}
write.csv(do.call(rbind, results), paste0(args[3], ".csv"), row.names = FALSE)
saveRDS(outputs, paste0(args[3], ".rds"))
capture.output(sessionInfo(), file = paste0(args[3], "-session.txt"))
cat(args[1], "benchmarks complete\n")
