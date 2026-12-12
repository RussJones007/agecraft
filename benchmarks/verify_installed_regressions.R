# Run each variant in a fresh process with an isolated installed library.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L || !args[2L] %in% c("before", "after")) stop("Supply library path and before/after")
shared <- Sys.getenv("AGECRAFT_REFERENCE_RESULTS",
                     file.path(dirname(tempdir()), "agecraft-installed-comparison"))
dir.create(shared, recursive = TRUE, showWarnings = FALSE)
library(agecraft, lib.loc = args[1L])
stopifnot(startsWith(normalizePath(getNamespaceInfo(asNamespace("agecraft"), "path")), normalizePath(args[1L])))
source("benchmarks/benchmark_helpers.R")
options(agecraft.classify.unmatched = "allow")
set.seed(20261212)
cases <- data.frame(operation = c("calculate_second", "calculate_year", "all_memberships", "membership"),
                    n = c(1000000L,1000000L,10000L,10000L), k = c(20L,20L,100L,1000L),
                    scenario = c("equal","equal","nested","equal"))
rows <- list()
for (i in seq_len(nrow(cases))) {
  case <- cases[i, ]
  f <- benchmark_fixture(case$n, case$k, case$scenario)
  fun <- switch(case$operation,
    calculate_second = function() calculate_age(f$births, f$reference, unit = "second"),
    calculate_year = function() calculate_age(f$births, f$reference),
    all_memberships = function() classify_age_scheme(f$ages, f$scheme),
    membership = function() compare_age_intervals(f$groups, f$groups, operation = "membership"))
  path <- file.path(shared, paste0(case$operation, ".rds"))
  if (args[2L] == "before") saveRDS(fun(), path)
  stopifnot(identical(fun(), readRDS(path)))
  for (block in seq_len(3L)) {
    invisible(gc())
    row <- benchmark_measure("installed_regression", args[2L], case$n, case$k,
      paste(case$operation,case$scenario,sep="/"), fun, 10L)
    row$block <- block
    rows[[length(rows) + 1L]] <- row
  }
}
tag <- paste0(args[2L], if (length(args) >= 3L) paste0("_", args[3L]) else "")
write.csv(do.call(rbind, rows), paste0("benchmarks/results/final/installed_", tag, ".csv"), row.names = FALSE)
capture.output(sessionInfo(), file = paste0("benchmarks/results/final/installed_", tag, "_environment.txt"))
