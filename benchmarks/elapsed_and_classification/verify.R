args <- commandArgs(TRUE)
phase <- args[1]
if (length(args) > 1) {
  .libPaths(c(args[2], .libPaths()))
}
library(agecraft)
options(agecraft.classify.unmatched = "allow")
set.seed(12014)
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
for (i in 1:100) {
  k <- sample(1:40, 1)
  cuts <- sort(c(0, runif(k, 0, 110), Inf))
  g <- age_interval(breaks = cuts, unit = "year")
  names(g) <- paste0("g", seq_along(g))
  a <- age(c(runif(200, 0, 140), cuts[is.finite(cuts)], NA_real_), "year")
  if (i %% 3 == 0) {
    g <- g[-sample(seq_along(g), 1)]
  }
  if (i %% 5 == 0) {
    g <- c(g, g[1])
  }
  for (m in c("error", "first", "last")) {
    for (o in c("factor", "interval")) {
      record(
        paste("class", i, m, o),
        agecraft:::age_classify_internal(ages = a, by = g, multiple = m, output = o)
      )
    }
  }
}
for (unit in c("second", "minute", "hour", "day", "week")) {
  for (output in c("age", "numeric", "units")) {
    for (kind in c("Date", "POSIXct")) {
      for (n in c(0L, 1L, 200L)) {
        b <- as.Date("1999-12-31") + runif(n, 0, 10000)
        r <- b + runif(n, 0, 1000)
        if (kind == "POSIXct") {
          b <- as.POSIXct(b, tz = "America/Chicago")
          r <- as.POSIXct(r, tz = "America/Chicago")
        }
        if (n > 1) {
          b[1] <- NA
          r[2] <- NA
          r[3] <- b[3] - 1
        }
        record(paste(unit, output, kind, n), calculate_age(b, r, unit, output))
      }
    }
  }
}
path <- "benchmarks/elapsed_and_classification/results/reference.rds"
if (phase == "baseline") {
  saveRDS(results, path)
} else {
  old <- readRDS(path)
  bad <- names(results)[!vapply(names(results), function(k) identical(results[[k]], old[[k]]), logical(1))]
  writeLines(
    c(
      paste(length(results), "complete results and diagnostics compared"),
      paste("Differences:", length(bad)),
      bad
    ),
    "benchmarks/elapsed_and_classification/results/differential.txt"
  )
  stopifnot(!length(bad))
}
