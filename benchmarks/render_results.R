# Produce portable tables and a scientific scaling figure from saved measurements.
x <- read.csv("benchmarks/results/baseline/measurements.csv")
selected <- subset(x, scenario == "equal" & (k == 20 | operation == "classify_group_to_age") & operation %in%
  c("calculate_year", "calendar_kernel", "from_dates", "public_scheme", "locations", "findInterval_checked", "days_to_hours", "classify_group_to_age"))
selected$milliseconds <- selected$median_seconds * 1000
selected$MiB <- selected$allocated_bytes / 1024^2
write.csv(selected, "benchmarks/results/scaling.csv", row.names = FALSE)
png("benchmarks/reports/scaling.png", width = 1500, height = 700, res = 150)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 2, 1))
ops <- c("from_dates", "calculate_year", "public_scheme", "locations", "days_to_hours", "classify_group_to_age")
drawn <- selected[selected$operation %in% ops, ]
for (metric in c("median_seconds", "MiB")) {
  plot(range(drawn$n), range(drawn[[metric]][drawn[[metric]] > 0]),
       type = "n", log = "xy", xlab = "Observations",
       ylab = if (metric == "MiB") "R-visible allocation (MiB)" else "Median execution time (seconds)")
  for (j in seq_along(ops)) {
    d <- selected[selected$operation == ops[j], ]
    d <- d[order(d$n), ]
    lines(d$n, d[[metric]], type = "b", col = j, pch = j)
  }
  legend("topleft", ops, col = seq_along(ops), pch = seq_along(ops), lty = 1, cex = .7, bty = "n")
}
dev.off()
