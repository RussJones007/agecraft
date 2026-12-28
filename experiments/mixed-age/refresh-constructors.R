# Refresh validated constructors after the zero-length unit-validation guard.
devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
script <- readLines("experiments/mixed-age/benchmark.R")
start <- grep("^set.seed", script)[1]
end <- grep("^rows <-", script)[1] - 1L
eval(parse(text = script[start:end]))
rows <- list()
for (n in sizes) {
  for (distribution in distributions) {
    message(n, " ", distribution)
    codes <- make_units(n, distribution)
    units <- unit_dictionary[codes]
    values <- runif(n, 0, 90)
    for (name in names(constructors)) {
      ctor <- constructors[[name]]
      z <- bench::mark(ctor(values, units), iterations = 3, min_time = 0, check = FALSE, filter_gc = FALSE)
      rows[[length(rows) + 1L]] <- data.frame(
        n,
        distribution,
        representation = name,
        operation = "validated_constructor",
        seconds = as.double(z$median),
        allocated_bytes = as.double(z$mem_alloc),
        gc = z$n_gc,
        iterations = z$n_itr
      )
    }
    if (distribution == "homogeneous") {
      invisible(sample(0:16000, n, TRUE))
      invisible(sample(0:366, n, TRUE))
    }
    gc(FALSE)
  }
}
write.csv(do.call(rbind, rows), "experiments/mixed-age/results/constructors-final.csv", row.names = FALSE)
