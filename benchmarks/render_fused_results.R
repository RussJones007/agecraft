x <- read.csv("benchmarks/results/fused/measurements.csv")
before <- x[x$operation == "staged", ]
after <- x[x$operation == "fused", ]
pairs <- merge(before, after, by = c("n", "k", "scenario"), suffixes = c("_before", "_after"))
pairs$before_ms <- pairs$median_seconds_before * 1000
pairs$after_ms <- pairs$median_seconds_after * 1000
pairs$speedup <- pairs$median_seconds_before / pairs$median_seconds_after
pairs$before_MiB <- pairs$allocated_bytes_before / 1024^2
pairs$after_MiB <- pairs$allocated_bytes_after / 1024^2
pairs$allocation_reduction_pct <- 100 * (1 - pairs$allocated_bytes_after / pairs$allocated_bytes_before)
write.csv(pairs, "benchmarks/results/fused/comparison.csv", row.names = FALSE)
selected <- pairs[pairs$k == 20 & pairs$scenario == "equal/year", ]
selected <- selected[order(selected$n), ]
png("benchmarks/reports/fused_scaling.png", width = 1500, height = 700, res = 150)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 2, 1))
for (metric in c("ms", "MiB")) {
  a <- selected[[paste0("before_", metric)]]
  b <- selected[[paste0("after_", metric)]]
  plot(selected$n, a, type = "b", log = "xy", col = "#444444", pch = 1,
       ylim = range(a, b), xlab = "Observations (20 categories)",
       ylab = if (metric == "ms") "Median execution time (ms)" else "R-visible allocation (MiB)")
  lines(selected$n, b, type = "b", col = "#0072B2", pch = 2)
  legend("topleft", c("Staged reference", "Fused"), col = c("#444444", "#0072B2"), pch = 1:2, lty = 1, bty = "n")
}
dev.off()
