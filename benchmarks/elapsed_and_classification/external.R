args <- commandArgs(TRUE)
if (length(args) > 1) {
  .libPaths(c(args[2], .libPaths()))
}
library(agecraft)
source("benchmarks/benchmark_helpers.R")
options(agecraft.classify.unmatched = "allow")
set.seed(20261214)
rows <- list()
add <- function(name, n, k, scenario, fun) {
  rows[[length(rows) + 1L]] <<- benchmark_measure("external", name, n, k, scenario, fun, 20L)
}
n <- 100000L
b <- as.Date("2000-01-01") + sample.int(7000, n, TRUE)
e <- as.Date("2025-01-01")
for (u in c("day", "week")) {
  divisor <- if (u == "day") 1 else 7
  expected <- floor(as.numeric(e - b) / divisor)
  funcs <- list(
    agecraft = function() calculate_age(b, e, u, "numeric"),
    base = function() floor((as.numeric(e) - as.numeric(b)) / divisor),
    timeplyr = function() floor(timeplyr::time_diff(b, e, timespan = u)),
    lubridate = function() {
      floor(as.numeric(lubridate::as.duration(lubridate::interval(b, e))) / (86400 * divisor))
    },
    clock = function() {
      floor(
        as.numeric(clock::duration_cast(clock::as_sys_time(e) - clock::as_sys_time(b), "second")) /
          (86400 * divisor)
      )
    }
  )
  for (name in sample(names(funcs))) {
    message(name)
    value <- funcs[[name]]()
    stopifnot(isTRUE(all.equal(as.numeric(value), expected)))
    add(name, n, 0, paste0(u, "_completed_numeric"), funcs[[name]])
  }
}
n <- 1000000L
x <- runif(n, 0, 115)
cuts <- c(seq(0, 110, 5), Inf)
g <- age_interval(breaks = cuts)
expected <- findInterval(x, cuts)
funcs <- list(
  agecraft = function() categorize_age(x, by = g),
  findInterval = function() findInterval(x, cuts),
  cut = function() cut(x, cuts, right = FALSE, ordered_result = TRUE),
  ageutils = function() ageutils::cut_ages(x, seq(0, 110, 5)),
  AMR = function() AMR::age_groups(x, split_at = seq(0, 110, 5)),
  ivs = function() ivs::iv_locate_between(x, g)
)
for (name in sample(names(funcs))) {
  message(name)
  value <- funcs[[name]]()
  ids <- if (name == "ivs") {
    value$haystack
  } else if (name == "ageutils") {
    as.integer(value$interval)
  } else if (is.factor(value)) {
    as.integer(value)
  } else {
    value
  }
  stopifnot(identical(as.integer(ids), expected))
  add(name, n, 23, "existing_age_membership", funcs[[name]])
}
write.csv(
  do.call(rbind, rows),
  paste0("benchmarks/elapsed_and_classification/results/external_", args[1], ".csv"),
  row.names = FALSE
)
writeLines(
  capture.output(sessionInfo()),
  paste0("benchmarks/elapsed_and_classification/results/external_", args[1], "_environment.txt")
)
