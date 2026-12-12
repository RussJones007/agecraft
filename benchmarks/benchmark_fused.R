#!/usr/bin/env Rscript
# Paired reference uses the pre-optimization public wrapper in the current namespace.
# Compilation, input generation, equivalence checks and warmup are outside timing.
source("benchmarks/benchmark_helpers.R")
build <- capture.output({
  pkgbuild::clean_dll()
  pkgbuild::compile_dll(debug = FALSE, force = TRUE, compile_attributes = FALSE)
})
pkgload::load_all(quiet = TRUE)
reference_env <- new.env(parent = asNamespace("agecraft"))
reference_source <- system("git show bc98382:R/categorize-age-from-dates.R", intern = TRUE)
eval(parse(text = reference_source), reference_env)
reference <- reference_env$categorize_age_from_dates
out <- Sys.getenv("AGECRAFT_FUSED_OUT", "benchmarks/results/fused")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
writeLines(build, file.path(out, "build.txt"))
options(agecraft.classify.unmatched = "allow")
set.seed(20261212)
rows <- list()
measure <- function(operation, n, k, scenario, fun, iterations = 10L) {
  message(operation, " n=", n, " k=", k, " ", scenario)
  benchmark_measure("fused", operation, n, k, scenario, fun, iterations)
}
run_pair <- function(n, k, scenario, unit = "year", iterations = 10L,
                     output = "factor", vector_reference = FALSE, unmatched = "allow") {
  old <- options(agecraft.classify.unmatched = unmatched)
  on.exit(options(old))
  f <- benchmark_fixture(n, k, scenario)
  attr(f$groups, "unit") <- unit
  f$scheme <- age_scheme(f$groups, "fused-benchmark", "Fused benchmark",
    type = if (scenario %in% c("overlap", "nested")) "classification" else "partition",
    warn_overlap = FALSE, warn_incomplete = FALSE)
  if (vector_reference) f$reference <- f$reference + rep(0:365, length.out = n)
  before <- function() suppressWarnings(reference(f$births, f$reference, f$scheme, multiple = "first", output = output))
  after <- function() suppressWarnings(categorize_age_from_dates(f$births, f$reference, f$scheme, multiple = "first", output = output))
  label <- paste(scenario, unit, sep = "/")
  if (output == "interval") label <- paste0(label, "/interval")
  if (vector_reference) label <- paste0(label, "/vector")
  if (unmatched == "warn") label <- paste0(label, "/warn")
  stopifnot(identical(before(), after()))
  # Alternate ordering across dataset sizes to limit systematic warm/cache bias.
  funcs <- if (n %% 3L == 1L) list(staged = before, fused = after) else list(fused = after, staged = before)
  for (name in names(funcs)) rows[[length(rows) + 1L]] <<-
    measure(name, n, k, label, funcs[[name]], iterations)
  utils::write.csv(do.call(rbind, rows), file.path(out, "measurements.csv"), row.names = FALSE)
}
for (n in c(100L, 1000L, 10000L, 100000L, 1000000L)) {
  for (unit in c("year", "month")) run_pair(n, 20L, "equal", unit)
}
for (k in c(5L, 10L, 50L, 100L, 1000L)) run_pair(10000L, k, "equal")
for (scenario in c("unequal", "gaps", "overlap", "nested", "sorted")) run_pair(10000L, 20L, scenario)
for (n in c(100L, 100000L, 1000000L)) run_pair(n, 20L, "equal", output = "interval")
run_pair(100000L, 20L, "equal", vector_reference = TRUE)
run_pair(100000L, 20L, "gaps", unmatched = "warn")
if (identical(Sys.getenv("AGECRAFT_FUSED_LARGE"), "true")) run_pair(10000000L, 20L, "equal", iterations = 3L)
metadata <- list(commit = system("git rev-parse HEAD", intern = TRUE),
  dirty = system("git status --short", intern = TRUE), reference = "bc98382",
  reference_note = "Pre-optimization R wrapper with shared equivalent calendar scalar helper",
  seed = 20261212, session = sessionInfo(), system = Sys.info(),
  library_bytes = file.info("src/agecraft.so")$size,
  source_md5 = tools::md5sum(c("src/calendar-age.cpp", "R/categorize-age-from-dates.R")),
  cpu = if (file.exists("/proc/cpuinfo")) head(readLines("/proc/cpuinfo"), 8L) else NA,
  memory = if (file.exists("/proc/meminfo")) head(readLines("/proc/meminfo")) else NA,
  compiler = system("c++ --version", intern = TRUE), finished = Sys.time())
saveRDS(metadata, file.path(out, "environment.rds"))
capture.output(str(metadata), file = file.path(out, "environment.txt"))
message("Saved ", length(rows), " paired measurements")
