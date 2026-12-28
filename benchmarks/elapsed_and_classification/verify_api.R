args <- commandArgs(TRUE)
.libPaths(c(args[2], .libPaths()))
library(agecraft)
ns <- asNamespace("agecraft")
exports <- sort(getNamespaceExports(ns))
api <- list(
  exports = exports,
  formals = lapply(setNames(exports, exports), function(name) {
    obj <- getExportedValue("agecraft", name)
    if (is.function(obj)) formals(obj) else NULL
  }),
  methods = getNamespaceInfo(ns, "S3methods")
)
path <- "benchmarks/elapsed_and_classification/results/reference_api.rds"
if (args[1] == "baseline") {
  saveRDS(api, path)
} else {
  stopifnot(identical(readRDS(path), api))
  writeLines(
    paste(length(exports), "exports, public formals and S3 registrations identical"),
    "benchmarks/elapsed_and_classification/results/api.txt"
  )
}
