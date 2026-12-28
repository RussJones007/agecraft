# Arithmetic screen: exact half-open boundaries remain the reference.
set.seed(20261214)
x <- c(runif(1e6, 0, 110), seq(0, 110, 5), NA_real_)
reference <- function() findInterval(x, seq(0, 110, 5))
arithmetic <- function() as.integer(floor(x / 5)) + 1L
stopifnot(identical(reference(), arithmetic()))
r <- bench::mark(reference(), arithmetic(), iterations = 20, check = TRUE, filter_gc = FALSE)
write.csv(
  data.frame(
    method = c("findInterval", "arithmetic"),
    median_seconds = as.numeric(r$median),
    allocated_bytes = as.numeric(r$mem_alloc)
  ),
  "benchmarks/elapsed_and_classification/results/regular.csv",
  row.names = FALSE
)
# Decimal widths can misclassify exact stored boundaries under division.
width <- .1
bounds <- seq(0, 11, by = width)
values <- c(bounds, bounds - .Machine$double.eps, bounds + .Machine$double.eps)
i <- findInterval(values, bounds)
j <- as.integer(floor(values / width)) + 1L
writeLines(
  paste("Decimal-boundary differences:", sum(i != j)),
  "benchmarks/elapsed_and_classification/results/regular_correctness.txt"
)
