args <- commandArgs(TRUE)
if (length(args) > 1) {
  .libPaths(c(args[2], .libPaths()))
}
library(agecraft)
source("benchmarks/benchmark_helpers.R")
phase <- args[1]
root <- "benchmarks/elapsed_and_classification/profiling"
set.seed(20261214)
f <- benchmark_fixture(1000000L, 22)
ns <- asNamespace("agecraft")
options(agecraft.classify.unmatched = "allow")
funcs <- list(
  classification = function() categorize_age(f$ages, by = f$scheme),
  elapsed = function() calculate_age(f$births, f$reference, "week", "numeric"),
  scheme_validation = function() interval_definitions(f$scheme),
  alignment = function() ns$age_align_units(f$ages, f$groups),
  locations = function() ns$age_interval_locations(f$ages, f$groups)
)
locations <- funcs$locations()
idx <- ns$age_match_indices(locations, length(f$ages))
funcs$indices <- function() ns$age_match_indices(locations, length(f$ages))
funcs$construction <- function() {
  ret <- factor(idx, levels = seq_along(f$groups), labels = ns$age_interval_labels(f$groups), ordered = TRUE)
  age_group(as.character(ret), f$groups)
}
rows <- list()
for (name in names(funcs)) {
  fun <- funcs[[name]]
  fun()
  Rprof(file.path(root, paste0(phase, "_", name, ".out")), interval = .01, memory.profiling = TRUE)
  for (i in 1:20) {
    invisible(fun())
  }
  Rprof(NULL)
  writeLines(
    capture.output(summaryRprof(file.path(root, paste0(phase, "_", name, ".out")), memory = "both")),
    file.path(root, paste0(phase, "_", name, ".txt"))
  )
  rows[[name]] <- benchmark_measure(phase, name, 1e6, 22, "stages", fun, 15L)
}
write.csv(do.call(rbind, rows), file.path(root, paste0(phase, "_stages.csv")), row.names = FALSE)
