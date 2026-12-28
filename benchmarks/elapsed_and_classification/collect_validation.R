root <- "benchmarks/elapsed_and_classification/results"
logs <- c(
  full_tests = "/tmp/agecraft-elapsed-full-tests.log",
  package_check = "/tmp/agecraft-elapsed-check.log"
)
for (name in names(logs)) {
  file.copy(logs[[name]], file.path(root, paste0(name, ".txt")), overwrite = TRUE)
}
tests <- readLines(logs[["full_tests"]], warn = FALSE)
check <- readLines(logs[["package_check"]], warn = FALSE)
summary <- c(
  "Full development test suite:",
  tail(grep("FAIL|PASS|SKIP|WARN", tests, value = TRUE), 2),
  "",
  "Established devtools::check(document=FALSE) workflow:",
  tail(grep("errors|warnings|notes|Status:", check, value = TRUE), 6),
  "",
  "Check notes and warnings (see package_check.txt for full context):",
  grep("NOTE|WARNING|ERROR", check, value = TRUE)
)
writeLines(summary, file.path(root, "validation.txt"))
stopifnot(!any(grepl("FAIL [1-9]", tail(tests, 30))))
