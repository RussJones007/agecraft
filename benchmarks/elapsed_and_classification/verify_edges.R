args <- commandArgs(TRUE)
.libPaths(c(args[2], .libPaths()))
library(agecraft)
set.seed(12015)
results <- list()
record <- function(key, expr) {
  warnings <- list()
  value <- tryCatch(
    withCallingHandlers(expr, warning = function(w) {
      warnings[[length(warnings) + 1L]] <<- list(
        class = class(w),
        message = conditionMessage(w),
        counts = w$counts
      )
      invokeRestart("muffleWarning")
    }),
    error = function(e) list(error = class(e), message = conditionMessage(e), counts = e$counts)
  )
  results[[key]] <<- list(value = value, warnings = warnings)
}
for (policy in c("allow", "warn", "error", "invalid")) {
  options(agecraft.classify.unmatched = policy)
  for (case in c("regular", "gap", "overlap", "missing", "empty", "duplicate", "labels")) {
    g <- age_interval(breaks = c(0, 1, 5, 18, 65, Inf), unit = "year")
    if (case == "gap") {
      g <- g[-3]
    }
    if (case == "overlap") {
      g <- c(g, age_interval(3, 7, unit = "year"))
    }
    if (case == "missing") {
      g <- c(g, age_interval(NA_real_, NA_real_, unit = "year"))
    }
    if (case == "empty") {
      g <- g[0]
    }
    if (case == "duplicate") {
      g <- c(g, g[1])
    }
    if (case == "labels") {
      names(g) <- c("first", "second", "third", "fourth", "fifth")
    }
    for (input in c("numeric", "age", "units", "interval")) {
      x <- c(0, 1 - 1e-15, 1, 1 + 1e-15, 5, 5 + 1e-14, 18, 64.99, 65, 140, NA_real_)
      if (input == "numeric") {
        attr(x, "units") <- "year"
      }
      if (input == "age") {
        x <- age(x, "year")
      }
      if (input == "units") {
        x <- units::set_units(x, "year", mode = "standard")
      }
      if (input == "interval") {
        x <- age_interval(x, x + .5, unit = "year")
      }
      for (direction in c("age_to_group", "group_to_age", "none")) {
        for (multiple in c("error", "first", "last")) {
          record(
            paste(policy, case, input, direction, multiple),
            age_group(x = x, by = g, convert_units = direction, multiple = multiple)
          )
        }
      }
    }
  }
}
options(agecraft.classify.unmatched = "allow")
for (from in c("day", "hour", "month", "year")) {
  for (to in c("day", "hour", "month", "year")) {
    for (approx in c(TRUE, FALSE)) {
      for (direction in c("age_to_group", "group_to_age", "none")) {
        g <- age_interval(breaks = c(0, 1, 5, 18, 65, Inf), unit = to)
        x <- age(c(runif(100, 0, 140), 0, 1, 5, NA), from)
        record(
          paste(from, to, approx, direction),
          age_group(x = x, by = g, allow_approx = approx, convert_units = direction)
        )
      }
    }
  }
}
for (u in c("second", "minute", "hour", "day", "week")) {
  for (o in c("age", "numeric", "units")) {
    for (case in c("scalar", "names", "integer", "mixed", "subclass", "empty", "reverse", "extreme")) {
      b <- as.Date("2000-01-01") + c(0, .1, 1, 7, NA)
      e <- b + c(0, .25, 7, 14, 1)
      if (case == "scalar") {
        e <- as.Date("2020-01-01")
      }
      if (case == "names") {
        names(b) <- letters[1:5]
      }
      if (case == "integer") {
        b <- structure(as.integer(b), class = "Date")
        e <- structure(as.integer(e), class = "Date")
      }
      if (case == "mixed") {
        e <- as.POSIXct(e, tz = "America/Chicago")
      }
      if (case == "subclass") {
        class(b) <- c("study_date", "Date")
      }
      if (case == "empty") {
        b <- b[0]
      }
      if (case == "reverse") {
        e <- b - 1
      }
      if (case == "extreme") {
        b <- structure(c(-1e100, 0, 1e100, NA), class = "Date")
        e <- b + 1e90
      }
      record(paste(u, o, case), calculate_age(b, e, u, o))
    }
  }
}
path <- "benchmarks/elapsed_and_classification/results/reference_edges.rds"
if (args[1] == "baseline") {
  saveRDS(results, path)
} else {
  old <- readRDS(path)
  bad <- names(results)[!vapply(names(results), function(k) identical(results[[k]], old[[k]]), logical(1))]
  writeLines(
    c(
      paste(length(results), "complete edge results and diagnostics compared"),
      paste("Differences:", length(bad)),
      bad
    ),
    "benchmarks/elapsed_and_classification/results/differential_edges.txt"
  )
  stopifnot(!length(bad))
}
