before <- read.csv("benchmarks/results/baseline/measurements.csv")
after <- read.csv("benchmarks/results/final/measurements.csv")
comparison <- merge(before, after, by = c("suite", "operation", "n", "k", "scenario"), suffixes = c("_before", "_after"))
stopifnot(nrow(comparison) == 898L, nrow(after) == 908L)
comparison$speedup <- comparison$median_seconds_before / comparison$median_seconds_after
comparison$allocation_reduction_pct <- 100 * (1 - comparison$allocated_bytes_after / comparison$allocated_bytes_before)
write.csv(comparison, "benchmarks/results/final/comparison.csv", row.names = FALSE)
x <- read.csv("benchmarks/results/unit_conversion/comparison.csv")
x <- x[x$scenario == "public_classification", ]
x <- x[order(x$n), ]
png("benchmarks/reports/unit_conversion_scaling.png", width = 1500, height = 700, res = 150)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 2, 1))
for (metric in c("ms", "MiB")) {
  a <- x[[paste0("before_", metric)]]
  b <- x[[paste0("after_", metric)]]
  plot(x$n, a, type = "b", log = "xy", col = "#444444", pch = 1,
       ylim = range(a, b), xlab = "Observations (3 mixed-unit categories)",
       ylab = if (metric == "ms") "Median execution time (ms)" else "R-visible allocation (MiB)")
  lines(x$n, b, type = "b", col = "#0072B2", pch = 2)
  legend("topleft", c("Original conversion", "Reused scale"), col = c("#444444", "#0072B2"), pch = 1:2, lty = 1, bty = "n")
}
dev.off()
