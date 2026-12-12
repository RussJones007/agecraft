# Retest cross-run flags using balanced, same-process reference comparisons.
source("benchmarks/benchmark_helpers.R")
pkgbuild::clean_dll()
pkgbuild::compile_dll(debug = FALSE, force = TRUE, compile_attributes = FALSE)
pkgload::load_all(quiet = TRUE)
reference <- new.env(parent = asNamespace("agecraft"))
for (file in c("R/Age_calculation.r", "R/categorize-age-from-dates.R",
                "R/age-scheme-classify.R", "R/age-interval-compare.R")) {
  eval(parse(text = system(paste("git show 95c3066:", file, sep = ""), intern = TRUE)), reference)
}
for (name in c("calculate_age", "categorize_age", "categorize_age_from_dates",
                "classify_age_scheme", "compare_age_intervals")) {
  environment(reference[[name]]) <- asNamespace("agecraft")
}
options(agecraft.classify.unmatched = "allow")
set.seed(20261212)
cases <- data.frame(operation = c("public_scheme", "from_dates", "public_scheme",
                                  "calculate_year", "calculate_second", "all_memberships", "membership"),
  n = c(100L,100L,100L,1000000L,1000000L,10000L,10000L),
  k = c(20L,20L,20L,20L,20L,100L,1000L),
  scenario = c("overlap","overlap","sorted","equal","equal","nested","equal"))
rows <- list()
for (i in seq_len(nrow(cases))) {
  case <- cases[i, ]
  message(case$operation, " n=", case$n, " ", case$scenario)
  f <- benchmark_fixture(case$n, case$k, case$scenario)
  name <- switch(case$operation, public_scheme = "categorize_age", from_dates = "categorize_age_from_dates",
    calculate_year = "calculate_age", calculate_second = "calculate_age",
    all_memberships = "classify_age_scheme", membership = "compare_age_intervals")
  args <- switch(case$operation,
    public_scheme = list(ages = f$ages, by = f$scheme, multiple = "first"),
    from_dates = list(birth_date = f$births, reference_date = f$reference, by = f$scheme, multiple = "first"),
    calculate_year = list(start = f$births, end = f$reference),
    calculate_second = list(start = f$births, end = f$reference, unit = "second"),
    all_memberships = list(ages = f$ages, scheme = f$scheme),
    membership = list(x = f$groups, y = f$groups, operation = "membership"))
  factory <- function(fn, args) {
    force(fn); force(args)
    function() do.call(fn, args)
  }
  before <- factory(reference[[name]], args)
  after <- factory(get(name, asNamespace("agecraft")), args)
  stopifnot(identical(before(), after()))
  unchanged <- identical(deparse(body(reference[[name]])),
                         deparse(body(get(name, asNamespace("agecraft")))))
  for (block in seq_len(3L)) {
    funcs <- if (block %% 2L) list(reference = before, current = after) else list(current = after, reference = before)
    for (label in names(funcs)) {
      invisible(gc())
      row <- benchmark_measure("regression_verification", label, case$n, case$k,
        paste(case$operation, case$scenario, sep = "/"), funcs[[label]], 10L)
      row$block <- block
      row$public_body_unchanged <- unchanged
      rows[[length(rows) + 1L]] <- row
    }
  }
}
write.csv(do.call(rbind, rows), "benchmarks/results/final/regression_verification.csv", row.names = FALSE)
