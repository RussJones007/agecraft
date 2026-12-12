#!/usr/bin/env Rscript
# Run from the repository root; compilation/loading is outside timed expressions.
if (!file.exists("DESCRIPTION") || !dir.exists("benchmarks")) stop("Run from repository root")
for (pkg in c("bench", "pkgload", "pkgbuild")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Install development package: ", pkg)
}
build_log <- capture.output({
  pkgbuild::clean_dll()
  pkgbuild::compile_dll(debug = FALSE, force = TRUE, compile_attributes = FALSE)
})
pkgload::load_all(quiet = TRUE)
for (file in c("helpers", "age", "classification", "intervals", "validation", "units"))
  source(file.path("benchmarks", paste0("benchmark_", file, ".R")))
parse_numbers <- function(name, default) as.integer(strsplit(Sys.getenv(name, default), ",", fixed = TRUE)[[1]])
ns <- parse_numbers("AGECRAFT_BENCH_N", "100,1000,10000,100000,1000000")
ks <- parse_numbers("AGECRAFT_BENCH_K", "5,10,20,50,100,1000")
iterations <- parse_numbers("AGECRAFT_BENCH_ITERATIONS", "5")
if (anyNA(c(ns, ks, iterations)) || any(c(ns, ks) < 2L) || length(iterations) != 1L || iterations < 3L)
  stop("Positive sizes >= 2 and at least three iterations required")
scenarios <- strsplit(Sys.getenv("AGECRAFT_BENCH_SCENARIOS", "equal,unequal,gaps,overlap,nested,sorted"), ",", fixed = TRUE)[[1]]
if (any(!scenarios %in% c("equal", "unequal", "gaps", "overlap", "nested", "sorted"))) stop("Unknown scenario")
out <- Sys.getenv("AGECRAFT_BENCH_OUT", "benchmarks/results/baseline")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
options(agecraft.classify.unmatched = "allow")
writeLines(build_log, file.path(out, "build.txt"))
set.seed(20261212)
metadata <- list(commit = system("git rev-parse HEAD", intern = TRUE),
  status = system("git status --short", intern = TRUE), seed = 20261212,
  started = Sys.time(), ns = ns, ks = ks, scenarios = scenarios, iterations = iterations,
  shared_library_bytes = file.info(list.files("src", pattern = "[.](so|dll|dylib)$", full.names = TRUE))$size,
  session = sessionInfo(), system = Sys.info(),
  cpu = if (file.exists("/proc/cpuinfo")) readLines("/proc/cpuinfo")[1:8] else NA,
  memory = if (file.exists("/proc/meminfo")) head(readLines("/proc/meminfo")) else NA,
  compiler = system("R CMD config CXX", intern = TRUE),
  compiler_flags = system("R CMD config CXXFLAGS", intern = TRUE),
  compiler_version = system("c++ --version", intern = TRUE),
  packages = vapply(c("agecraft", "bench", "ivs", "vctrs", "Rcpp", "RcppDate", "units", "lubridate", "checkmate"),
    function(x) as.character(utils::packageVersion(x)), character(1)))
saveRDS(metadata, file.path(out, "environment.rds"))
capture.output(str(metadata), file = file.path(out, "environment.txt"))
measure <- function(...) benchmark_measure(..., iterations = iterations)
rows <- list()
# Separate n and k scaling axes, avoiding a costly full Cartesian product.
grid <- unique(rbind(expand.grid(n = ns, k = 20L), expand.grid(n = min(10000L, max(ns)), k = ks)))
for (i in seq_len(nrow(grid))) for (scenario in scenarios) {
  n <- grid$n[i]; k <- grid$k[i]
  # Dense overlap may produce n*k native and R allocations even for first-match output.
  if (scenario %in% c("overlap", "nested") && n * k > 1e6) next
  message("n=", n, " k=", k, " ", scenario)
  f <- benchmark_fixture(n, k, scenario)
  for (suite in c("age", "classification", "intervals", "validation", "units")) {
    if (suite == "age" && (k != 20L || scenario != "equal")) next
    if (suite %in% c("intervals", "validation") && n != min(10000L, max(ns))) next
    if (suite == "units" && (k != 20L || scenario != "equal")) next
    rows <- c(rows, get(paste0("benchmark_", suite))(f, n, k, scenario, measure))
  }
  utils::write.csv(do.call(rbind, rows), file.path(out, "measurements.csv"), row.names = FALSE)
}
metadata$finished <- Sys.time()
saveRDS(metadata, file.path(out, "environment.rds"))
capture.output(str(metadata), file = file.path(out, "environment.txt"))
message("Saved ", length(rows), " measurements in ", out)
