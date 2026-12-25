# Run from repository root:
# Rscript scripts/validation/benchmark-release.R OUTPUT_DIR [SIZES] [ITERATIONS]
# Example SIZES: 1000,100000,1000000. Requires development-only bench and Rcpp.
# Outputs contain measured results, correctness checks, and environment metadata.
stopifnot(file.exists("DESCRIPTION"), requireNamespace("bench", quietly = TRUE))
devtools::load_all(quiet = TRUE)
args <- commandArgs(trailingOnly = TRUE)
output_dir <- if (length(args)) args[1] else file.path(tempdir(), "agecraft-phase2")
sizes <- if (length(args) >= 2L) as.integer(strsplit(args[2], ",", fixed = TRUE)[[1]]) else
  c(1000L, 100000L, 1000000L)
iterations <- if (length(args) >= 3L) as.integer(args[3]) else 5L
stopifnot(length(sizes) > 0L, all(!is.na(sizes) & sizes > 0),
          length(iterations) == 1L, !is.na(iterations), iterations >= 3L)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
set.seed(20261210)
options(agecraft.classify.unmatched = "allow")
writeLines(capture.output(sessionInfo()), file.path(output_dir, "sessionInfo.txt"))
sources <- c("scripts/validation/benchmark-release.R",
             "scripts/validation/classification-prototype.cpp", "src/calendar-age.cpp")
dput(list(seed = 20261210, sizes = sizes, iterations = iterations,
          git_head = system2("git", c("rev-parse", "HEAD"), stdout = TRUE),
          source_md5 = tools::md5sum(sources), system = Sys.info(),
          bench = as.character(packageVersion("bench")),
          ivs = as.character(packageVersion("ivs")),
          Rcpp = as.character(packageVersion("Rcpp"))),
     file.path(output_dir, "configuration.R"))
native <- new.env()
source_code <- paste(c("// [[Rcpp::depends(RcppDate)]]",
                       "// [[Rcpp::plugins(cpp11)]]",
                       readLines("src/calendar-age.cpp"),
                       readLines("scripts/validation/classification-prototype.cpp")), collapse = "\n")
compile_time <- system.time(Rcpp::sourceCpp(code = source_code, env = native))
writeLines(capture.output(compile_time), file.path(output_dir, "compilation-time.txt"))

results <- list()
correctness <- list()
record_check <- function(name, value) {
  stopifnot(isTRUE(value))
  correctness[[length(correctness) + 1L]] <<- data.frame(check = name, passed = value)
  write.csv(do.call(rbind, correctness), file.path(output_dir, "correctness.csv"), row.names = FALSE)
}
measure <- function(task, n, implementation, f) {
  invisible(f())
  gc()
  measured <- bench::mark(f(), iterations = iterations, check = FALSE, filter_gc = FALSE)
  row <- data.frame(task = task, n = n, implementation = implementation,
                    median_ms = as.numeric(measured$median) * 1000,
                    allocated_bytes = as.numeric(measured$mem_alloc),
                    iterations = measured$n_itr, garbage_collections = measured$n_gc)
  results[[length(results) + 1L]] <<- row
  write.csv(do.call(rbind, results), file.path(output_dir, "results.csv"), row.names = FALSE)
  cat(task, n, implementation, sprintf("%.3f ms", row$median_ms), "\n")
  flush.console()
}
# Independent, simple pairwise R reference, used outside timed measurements.
reference_match <- function(values, starts, ends, multiple = "error") {
  result <- rep.int(NA_integer_, length(values))
  hits <- integer(length(values))
  for (j in seq_along(starts)) {
    selected <- which(!is.na(values) & starts[j] <= values & values < ends[j])
    hits[selected] <- hits[selected] + 1L
    if (multiple == "first") selected <- selected[is.na(result[selected])]
    result[selected] <- j
  }
  if (multiple == "error" && any(hits > 1L)) stop("multiple matches")
  result
}
restore_result <- function(index, groups) {
  out <- age_group(names(groups)[index], groups)
  attr(out, "units") <- attr(groups, "unit")
  out
}
# A simpler candidate for disjoint intervals: no additional package C++.
vectorized_match <- function(values, starts, ends) {
  if (!length(starts)) return(rep.int(NA_integer_, length(values)))
  index <- findInterval(values, starts)
  index[index == 0L] <- NA_integer_
  index[which(!is.na(index) & values >= ends[index])] <- NA_integer_
  index
}
make_groups <- function(start, end, unit = "year") {
  g <- sort(age_interval(start, end, unit = unit))
  names(g) <- if (length(g)) paste0("Band ", seq_along(g)) else character()
  g
}
cuts <- c(seq(0, 100, 5), Inf)
groups <- make_groups(head(cuts, -1), tail(cuts, -1))
starts <- ivs::iv_start(groups)
ends <- ivs::iv_end(groups)

# Untimed adversarial checks: exact boundaries, gaps, duplicates, nesting,
# missing ages, infinity, empty input, error/first/last overlap policies.
for (bounds in list(list(c(0, 5), c(5, Inf)), list(c(0, 6), c(5, 10)),
                    list(c(0, 0, 1), c(10, 10, 2)), list(numeric(), numeric()))) {
  g <- make_groups(bounds[[1]], bounds[[2]])
  a <- c(NA_real_, NaN, -1, 0, 1, 2, 5 - 1e-12, 5, 5 + 1e-12, 6, 10, Inf)
  for (policy in c("first", "last", "error")) {
    expected <- tryCatch(reference_match(a, ivs::iv_start(g), ivs::iv_end(g), policy),
                         error = function(e) "error")
    actual <- tryCatch(native$phase2_match_cpp(a, ivs::iv_start(g), ivs::iv_end(g),
                       !has_overlaps(g), match(policy, c("error", "first", "last")) - 1L),
                       error = function(e) "error")
    record_check(paste("boundary", length(correctness), policy), identical(actual, expected))
    if (!has_overlaps(g)) {
      record_check(paste("base R boundary", length(correctness), policy),
                   identical(vectorized_match(a, ivs::iv_start(g), ivs::iv_end(g)), expected))
    }
  }
}
for (iteration in seq_len(100L)) {
  lo <- sort(sample(0:50, sample(1:20, 1), replace = TRUE) / 3)
  hi <- lo + sample(1:30, length(lo), replace = TRUE) / 7
  values <- c(runif(100, 0, 25), lo, hi, NA_real_)
  g <- make_groups(lo, hi)
  lo <- ivs::iv_start(g)
  hi <- ivs::iv_end(g)
  for (policy in c("first", "last", "error")) {
    expected <- tryCatch(reference_match(values, lo, hi, policy), error = function(e) "error")
    actual <- tryCatch(native$phase2_match_cpp(values, lo, hi, !has_overlaps(g),
                         match(policy, c("error", "first", "last")) - 1L),
                       error = function(e) "error")
    record_check(paste("random", iteration, policy), identical(actual, expected))
  }
}
edge_births <- as.Date(c("1896-02-29", "1900-02-28", "2000-02-29",
                        "2020-02-29", "2021-01-31", NA))
edge_ends <- as.Date(c("1900-03-01", "1901-02-28", "2001-02-28",
                      "2021-03-01", "2021-02-28", "2021-03-01"))
for (unit in c("year", "month")) {
  g <- groups
  attr(g, "unit") <- unit
  for (policy in c("mar1", "feb28")) {
    expected <- categorize_age_from_dates(edge_births, edge_ends, g, leap_day = policy)
    actual <- native$phase2_dates_cpp(edge_births, edge_ends, starts, ends,
                                      unit == "year", policy == "mar1")
    record_check(paste("calendar edges", unit, policy),
                 identical(restore_result(actual, g), expected))
  }
}
for (n in sizes) {
  birth <- as.Date("1920-01-01") + sample.int(37000L, n, replace = TRUE) - 1L
  birth[seq.int(1L, n, by = 101L)] <- NA
  for (layout in c("shared", "paired")) {
    reference <- if (layout == "shared") as.Date("2026-02-28") else
      birth + sample.int(36525L, n, replace = TRUE)
    dates <- vctrs::vec_recycle_common(start = birth, end = reference)
    for (unit in c("year", "month")) {
      yearly <- unit == "year"
      g <- groups
      attr(g, "unit") <- unit
      s <- age_scheme(g, "benchmark", "Benchmark")
      a <- calculate_age(birth, reference, unit = unit)
      values <- as.numeric(a)
      expected_index <- reference_match(values, starts, ends)
      record_check(paste(n, layout, unit, "numeric oracle"),
                   identical(native$phase2_match_cpp(values, starts, ends, TRUE), expected_index))
      record_check(paste(n, layout, unit, "base R oracle"),
                   identical(vectorized_match(values, starts, ends), expected_index))
      record_check(paste(n, layout, unit, "public factor"),
                   identical(restore_result(expected_index, g), categorize_age(a, by = s)))
      for (policy in c("mar1", "feb28")) {
        expected <- categorize_age_from_dates(birth, reference, s, leap_day = policy)
        index <- native$phase2_dates_cpp(dates$start, dates$end, starts, ends, yearly, policy == "mar1")
        record_check(paste(n, layout, unit, policy, "direct"),
                     identical(restore_result(index, g), expected))
      }
      prefix <- paste(unit, layout, sep = "_")
      measure(paste0("calculate_", prefix), n, "public", function()
        calculate_age(birth, reference, unit = unit))
      measure(paste0("calendar_kernel_", prefix), n, "existing_cpp", function()
        agecraft:::calendar_age_cpp(dates$start, dates$end, yearly, TRUE, TRUE))
      # The independent R calendar implementation is expensive; benchmark at
      # <=100k and check exact parity before timing. Larger public paths remain.
      if (n <= 100000L) {
        r_calendar <- agecraft:::calendar_age_r(dates$start, dates$end, yearly, TRUE, "mar1")
        record_check(paste(n, layout, unit, "R calendar"),
                     identical(as.numeric(r_calendar), values))
        measure(paste0("calendar_kernel_", prefix), n, "reference_R", function()
          agecraft:::calendar_age_r(dates$start, dates$end, yearly, TRUE, "mar1"))
      }
      measure(paste0("classify_factor_", prefix), n, "public", function() categorize_age(a, by = s))
      measure(paste0("classify_factor_", prefix), n, "prototype_cpp", function()
        restore_result(native$phase2_match_cpp(values, starts, ends, TRUE), g))
      measure(paste0("classify_factor_", prefix), n, "prototype_base_R", function()
        restore_result(vectorized_match(values, starts, ends), g))
      measure(paste0("date_factor_", prefix), n, "public", function()
        categorize_age_from_dates(birth, reference, s))
      measure(paste0("date_factor_", prefix), n, "prototype_cpp", function() {
        d <- vctrs::vec_recycle_common(start = birth, end = reference)
        restore_result(native$phase2_dates_cpp(d$start, d$end, starts, ends, yearly, TRUE), g)
      })
      record_check(paste(n, layout, unit, "base R complete object"),
                   identical(restore_result(vectorized_match(values, starts, ends), g),
                             categorize_age_from_dates(birth, reference, s)))
      measure(paste0("date_factor_", prefix), n, "prototype_base_R", function() {
        calculated <- calculate_age(birth, reference, unit = unit)
        restore_result(vectorized_match(as.numeric(calculated), starts, ends), g)
      })
    }
  }
  a <- age(runif(n, 0, 105), unit = "year")
  a[seq.int(1L, n, by = 101L)] <- NA_real_
  for (shape in c("partition", "gapped", "overlapping", "many_bands")) {
    g <- switch(shape, partition = groups,
                gapped = make_groups(seq(0, 100, 10), seq(5, 105, 10)),
                overlapping = make_groups(c(0, 10, 20), c(30, 60, Inf)),
                many_bands = make_groups((0:1049) / 10, (1:1050) / 10))
    disjoint <- !has_overlaps(g)
    policy <- if (disjoint) "error" else "first"
    lo <- ivs::iv_start(g)
    hi <- ivs::iv_end(g)
    values <- as.numeric(a)
    # Bound the expensive independent oracle for high-category stress cases;
    # full-vector equality against the established matcher is still required.
    sample_index <- seq_len(min(n, if (shape == "many_bands") 10000L else n))
    oracle <- reference_match(values[sample_index], lo, hi, policy)
    expected <- agecraft:::age_match_indices(agecraft:::age_interval_locations(a, g),
                                            length(a), policy)
    record_check(paste(n, shape, "sample oracle"), identical(expected[sample_index], oracle))
    record_check(paste(n, shape, "numeric oracle"),
                 identical(native$phase2_match_cpp(values, lo, hi, disjoint,
                              if (disjoint) 0L else 1L), expected))
    record_check(paste(n, shape, "public membership"),
                 identical(agecraft:::age_match_indices(agecraft:::age_interval_locations(a, g),
                                                        length(a), policy), expected))
    measure(paste0("matching_", shape), n, "existing_ivs_R", function()
      agecraft:::age_match_indices(agecraft:::age_interval_locations(a, g), length(a), policy))
    measure(paste0("matching_", shape), n, "prototype_cpp", function()
      native$phase2_match_cpp(values, lo, hi, disjoint, if (disjoint) 0L else 1L))
    if (disjoint) {
      record_check(paste(n, shape, "base R oracle"),
                   identical(vectorized_match(values, lo, hi), expected))
      measure(paste0("matching_", shape), n, "prototype_base_R", function()
        vectorized_match(values, lo, hi))
    }
  }
  start <- seq_len(n) - 1
  iv <- age_interval(start, start + 1, unit = "year")
  measure("interval_construction", n, "public", function() age_interval(start, start + 1, unit = "year"))
  measure("interval_concatenation", n, "public", function() c(iv, iv))
  measure("age_slicing", n, "public", function() a[seq.int(1L, n, by = 2L)])
  measure("age_concatenation", n, "public", function() c(a, a))
  rm(birth, reference, dates, a, iv)
  gc()
}
# Scheme definitions are metadata, so vary category count rather than population.
for (k in c(10L, 1000L, 10000L)) {
  g <- make_groups(seq_len(k) - 1, seq_len(k))
  measure("scheme_construction", k, "public", function() age_scheme(g, "benchmark", "Benchmark"))
}
cat("Completed. Results in", normalizePath(output_dir), "\n")
