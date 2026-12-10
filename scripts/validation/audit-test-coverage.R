# Run from the repository root:
# Rscript scripts/validation/audit-test-coverage.R OUTPUT_DIR [COVERAGE_RDS]
# Requires development packages covr and devtools; neither is a runtime import.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% 1:2)
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)
loadNamespace("covr")
coverage <- if (length(args) == 2L) readRDS(args[2]) else
  covr::package_coverage(type = "tests", quiet = FALSE)
lines <- as.data.frame(coverage)
write.csv(lines, file.path(args[1], "coverage-lines.csv"), row.names = FALSE)
summary <- aggregate(cbind(covered = as.integer(lines$value > 0),
                           measured = rep(1L, nrow(lines))),
                     list(file = lines$filename), sum)
summary$percent <- 100 * summary$covered / summary$measured
write.csv(summary, file.path(args[1], "coverage-files.csv"), row.names = FALSE)
write.csv(covr::zero_coverage(coverage), file.path(args[1], "uncovered-lines.csv"),
          row.names = FALSE)
devtools::load_all(quiet = TRUE)
exports <- sort(getNamespaceExports("agecraft"), method = "radix")
methods <- getNamespaceInfo("agecraft", "S3methods")
symbols <- sort(unique(c(exports, methods[, 3])), method = "radix")
inventory <- do.call(rbind, lapply(symbols, function(symbol) {
  hits <- lines[lines$functions == symbol & !is.na(lines$functions), , drop = FALSE]
  data.frame(symbol = symbol, exported = symbol %in% exports,
             registered_method = symbol %in% methods[, 3],
             measured = nrow(hits), covered = sum(hits$value > 0),
             executed = any(hits$value > 0))
}))
write.csv(inventory, file.path(args[1], "coverage-api.csv"), row.names = FALSE)
writeLines(trimws(capture.output(sessionInfo()), which = "right"),
           file.path(args[1], "sessionInfo.txt"))
writeLines(sprintf("Overall measured line coverage: %.6f%%", covr::percent_coverage(coverage)),
           file.path(args[1], "coverage-total.txt"))
print(summary, row.names = FALSE)
cat(readLines(file.path(args[1], "coverage-total.txt")), "\n")
