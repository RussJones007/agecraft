path <- "/tmp/agecraft-integration-evidence"
read_output <- function(stem) readRDS(file.path(path, paste0(stem, ".rds")))
base <- read_output("main-1")
for (stem in c("main-2", "integrated-1", "integrated-2")) {
  x <- read_output(stem)
  stopifnot(identical(base, x[names(base)]))
  rm(x)
  gc()
}
mapping <- read_output("integrated-1")$exact_mapping
for (stem in c("integrated-2", "revision-1", "revision-2")) {
  stopifnot(identical(mapping, read_output(stem)$exact_mapping))
}
cat("Complete outputs identical across starting main and integration for all eight workloads.\n")
cat("Mapping outputs identical across revision and integration.\n")
files <- file.path(path, paste0(c("main-1", "main-2", "integrated-1", "integrated-2", "revision-1", "revision-2"), ".csv"))
data <- do.call(rbind, lapply(files, read.csv))
summary <- aggregate(cbind(median_seconds, allocated_bytes) ~ suite + operation + n, data, median)
base <- subset(summary, suite != "integrated")
current <- subset(summary, suite == "integrated")
comparison <- merge(base, current, by = c("operation", "n"), suffixes = c("_baseline", "_integrated"))
comparison$baseline_ms <- comparison$median_seconds_baseline * 1000
comparison$integrated_ms <- comparison$median_seconds_integrated * 1000
comparison$time_ratio <- comparison$median_seconds_integrated / comparison$median_seconds_baseline
comparison$allocation_ratio <- comparison$allocated_bytes_integrated / comparison$allocated_bytes_baseline
write.csv(comparison, file.path(path, "comparison.csv"), row.names = FALSE)
print(comparison[, c("operation", "baseline_ms", "integrated_ms", "time_ratio", "allocation_ratio")], row.names = FALSE)
