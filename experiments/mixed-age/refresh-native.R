# Refresh native timing after the final calendar overflow guard; retain original rows.
devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
Rcpp::sourceCpp("experiments/mixed-age/mixed-classify.cpp")
p <- "experiments/mixed-age/results/timings.csv"
t <- read.csv(p)
original <- subset(t, representation == "D_native")
write.csv(original, "experiments/mixed-age/results/native-initial.csv", row.names = FALSE)
script <- readLines("experiments/mixed-age/benchmark.R")
start <- grep("^set.seed", script)[1]
end <- grep("^rows <-", script)[1] - 1L
eval(parse(text = script[start:end]))
rows <- list()
s <- mixed_scheme()
for (n in sort(unique(t$n))) {
  for (distribution in distributions) {
    codes <- make_units(n, distribution)
    units <- unit_dictionary[codes]
    values <- runif(n, 0, 90)
    if (distribution != "homogeneous") {
      next
    }
    birth <- as.Date("1980-01-01") + sample(0:16000, n, TRUE)
    shared <- as.Date("2026-01-01")
    reference <- shared + sample(0:366, n, TRUE)
    for (kind in c("shared", "individual")) {
      ref <- if (kind == "shared") shared else reference
      z <- bench::mark(
        mixed_classify_cpp(as.numeric(birth), as.numeric(ref), s$value, s$code),
        iterations = 3,
        min_time = 0,
        check = FALSE,
        filter_gc = FALSE
      )
      rows[[length(rows) + 1L]] <- data.frame(
        n,
        distribution = kind,
        representation = "D_native",
        operation = "direct_classification",
        seconds = as.double(z$median),
        allocated_bytes = as.double(z$mem_alloc),
        gc = z$n_gc,
        iterations = z$n_itr
      )
    }
  }
}
fresh <- do.call(rbind, rows)
write.csv(fresh, "experiments/mixed-age/results/native-final.csv", row.names = FALSE)
write.csv(rbind(subset(t, representation != "D_native"), fresh), p, row.names = FALSE)
