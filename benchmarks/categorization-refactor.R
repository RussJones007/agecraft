# Run from the checkout root: Rscript benchmarks/categorization-refactor.R [REVISION]
# Compare the previous public classifier with the current convenience wrapper.
pkgload::load_all(quiet = TRUE)
args <- commandArgs(trailingOnly = TRUE)
revision <- if (length(args)) args[[1]] else "7922fd4"
baseline <- new.env(parent = asNamespace("agecraft"))
source_text <- system2("git", c("show", shQuote(paste0(revision, ":R/Age_calculation.r"))),
                       stdout = TRUE)
stopifnot(is.null(attr(source_text, "status")))
eval(parse(text = source_text), envir = baseline)
previous <- baseline$categorize_age
set.seed(42)
options(agecraft.classify.unmatched = "allow")
rows <- list()
for (n in c(1000, 1e6)) {
  x <- runif(n, 0, 100)
  for (kind in c("numeric", "interval", "scheme")) {
    by <- switch(kind, numeric = 10,
      interval = age_interval(by = 10, above = " +"),
      scheme = {
        g <- age_interval(by = 10, above = " +", unit = "year")
        names(g) <- as.character(g)
        age_scheme(g, "bench", "Benchmark")
      })
    if (kind == "scheme") x <- age(as.numeric(x), unit = "year")
    stopifnot(identical(previous(x, by = by), categorize_age(x, by)))
    before <- after <- numeric(9)
    for (i in seq_len(9)) {
      gc()
      if (i %% 2) {
        before[i] <- system.time(previous(x, by = by))[[3]]
        after[i] <- system.time(categorize_age(x, by))[[3]]
      } else {
        after[i] <- system.time(categorize_age(x, by))[[3]]
        before[i] <- system.time(previous(x, by = by))[[3]]
      }
    }
    rows[[length(rows) + 1L]] <- data.frame(n = n, input = kind,
      before_ms = median(before) * 1000, after_ms = median(after) * 1000)
  }
}
results <- do.call(rbind, rows)
results$ratio <- results$after_ms / results$before_ms
print(results)
