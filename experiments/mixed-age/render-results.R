root <- "experiments/mixed-age"
t <- read.csv(file.path(root, "results/timings.csv"))
m <- read.csv(file.path(root, "results/objects-audited.csv"))
s <- read.csv(file.path(root, "results/supplement.csv"))
legacy <- read.csv(file.path(root, "results/legacy-reporting.csv"))
md_table <- function(x) {
  x[] <- lapply(x, function(y) {
    if (is.numeric(y)) format(signif(y, 5), trim = TRUE, scientific = FALSE) else as.character(y)
  })
  c(
    paste0("| ", paste(names(x), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(x)), collapse = "|"), "|"),
    apply(x, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  )
}
mem <- subset(m, n == 1e6)
base <- subset(mem, representation == "baseline")
mem$MB <- mem$bytes / 1e6
mem$relative_to_homogeneous <- mem$bytes / base$bytes[match(mem$distribution, base$distribution)]
writeLines(
  c(
    "# Measured memory and allocations",
    "",
    "Object sizes use utils::object.size() on materialized double values, including unit attributes. Decimal MB (1,000,000 bytes), not MiB. objects-audited.csv also retains lobstr::obj_size(). On this R/lobstr build, lobstr omits large numeric-vector unit attributes in some cases (A raw reads about 8 MB while object.size includes its 1 MB raw attribute). Treat that difference as a measurement limitation, not compression. Shared strings and dictionaries can be counted differently by these tools; neither value is process resident memory.",
    "",
    md_table(mem[, c("distribution", "representation", "MB", "relative_to_homogeneous")]),
    "",
    "## Existing mixed reporting output",
    "",
    md_table(legacy[, c("n", "legacy_named_numeric_bytes", "B_raw_bytes")]),
    "",
    "The existing age_auto_unit output stores completed ages with per-element unit names. Raw records retain the same reported values and units in about 9 MB versus 16 MB for the named numeric output at one million. Assertions verify this conversion preserves the already-completed report; it cannot restore discarded fractions.",
    "",
    "The homogeneous baseline stores less information. Ratios quantify the cost of retaining original units, not equivalent output semantics. Character unit vectors use pointers to shared strings; their per-element pointer payload is still eight bytes on this machine. Factors use integer codes and levels. Raw codes require one byte; integer codes four; double codes eight.",
    "",
    "Adaptive homogeneous vectors approach the baseline object size. RLE is useful for long contiguous runs, but random low-cardinality labels still need per-element codes. This prototype scans and may expand codes during construction/subsetting; object size savings do not establish execution savings.",
    "",
    "timings.csv and supplement.csv report bench aggregate allocated_bytes and GC counts. These include result and temporary R allocations. Object size and allocated bytes answer different questions; subtracting object sizes is not a reliable peak-memory estimate. Native malloc allocations are not comprehensively tracked by R's allocator. Peak RSS and simultaneous-process memory were not measured. No peak-memory claim is made.",
    "",
    "See memory.svg for object-size scaling and allocation.svg for operation allocation at one million observations. Three measured iterations retain GC events; allocations are profiled by bench separately from timed iterations. C++ direct classification produces one integer result vector and no per-observation intermediate age vectors; staged routes retain several native-unit coordinates. Inspect the allocation rows for absolute differences."
  ),
  file.path(root, "memory_results.md")
)

construct <- subset(t, n == 1e6 & distribution == "random" & operation == "validated_constructor")
construct$ms <- construct$seconds * 1000
construct$relative_to_baseline <- construct$seconds /
  construct$seconds[construct$representation == "baseline"]
slices <- subset(t, n == 1e6 & distribution == "random" & operation == "subset")
slices$ms <- slices$seconds * 1000
slices$allocated_MB <- slices$allocated_bytes / 1e6
dates <- subset(
  t,
  n == 1e6 &
    operation %in% c("direct_classification", "mixed_classification", "date_classification_homogeneous")
)
dates$ms <- dates$seconds * 1000
dates$allocated_MB <- dates$allocated_bytes / 1e6
staged <- subset(s, n == 1e6 & operation == "materialized_mixed_classification")
max_observed <- max(t$n)
writeLines(
  c(
    "# Execution-time measurements",
    "",
    sprintf(
      "The completed grid spans 10 to %s observations and six unit distributions. Each successful row is a median of three iterations using bench; minimum time is zero and GC filtering is disabled. This is an exploratory local measurement, with no confidence interval or claim of universal speed. Other processes and the supplemental run could contend for CPU. Native D rows were refreshed after the final overflow guard and validated constructors after the zero-length unit guard; initial and final rows are retained separately. Absolute timings varied between runs, including the unchanged homogeneous constructor, so small differences should not be interpreted as stable speed rankings. Input generation, C++ compilation and explicit between-case gc() are excluded.",
      format(max_observed, scientific = FALSE)
    ),
    "",
    "The initial bulk run reported a trailing parser error after all data and environment exports, caused by editing its source during execution. All expected cases were verified; the immutable current runner subsequently passed an isolated smoke run. See results/provenance.txt for the recovery and final measurement refreshes.",
    "",
    "## Validated construction at one million, random units",
    "",
    md_table(construct[, c("representation", "ms", "relative_to_baseline")]),
    "",
    "Internal construction is measured separately. Baseline new_age still validates values and units. A/B experimental internal constructors trust prevalidated codes and values, so their timings must not be described as equally validated alternatives. Adaptive construction includes choosing scalar/raw/RLE storage.",
    "",
    "## Subsetting at one million, random units",
    "",
    md_table(slices[, c("representation", "ms", "allocated_MB")]),
    "",
    "B benefits from native paired-field slicing; C decodes and recompresses. Constructor cost alone does not rank vector-operation performance. These prototypes have different validation/restoration responsibilities from the existing age class.",
    "",
    "## Date classification at one million",
    "",
    md_table(dates[, c("distribution", "representation", "operation", "ms", "allocated_MB")]),
    "",
    "Native D and staged routes use the same illustrative mixed scheme. Baseline date classification uses homogeneous year boundaries and is a control workload, not an equivalent mixed scheme. The native prototype takes numeric Date payloads, validates native ranges and bounds, handles scalar references, and returns integer indices; production homogeneous classification additionally builds age-group metadata and applies public policies. These differences limit direct public-API comparisons.",
    "",
    "Materializing the per-unit age coordinates into one heterogeneous record vector adds the following cost (shared reference date):",
    "",
    md_table(staged),
    "",
    "epidemiology.csv adds a synthetic workload with neonatal days, infant weeks/months and gamma-shaped adult ages; it corroborates the native/staged allocation pattern without claiming population representativeness. operation-relative.csv contains every matched baseline workload ratio; date-relative.csv contains equivalent mixed-scheme ratios relative to native D. These complement the selected tables above.",
    "",
    "Raw CSVs include constructor, subset, concatenate, assignment, recycle, identity comparison, same-unit semantic comparison, explicit normalization, classification and selected dplyr operations. supplement.csv adds exact fixed cross-unit comparison, conversion, calendar-anniversary comparison, materialized mixed classification and interval/scheme construction. definition-only validation is scalar regardless of dataset n; n labels its surrounding workload and is not a million-boundary benchmark.",
    "",
    "The baseline uses identical numeric values with a scalar year unit. It cannot represent the heterogeneous input units; representation timing ratios therefore compare storage responsibilities, not identical semantic outputs. Cross-unit fixed comparisons are meaningful equivalent operations. No ranking uses unsafe numeric ordering or failed grouping as a performance advantage.",
    "",
    "Failures and unsupported operations are retained in benchmark-errors.csv. Record grouping is deliberately blocked when vctrs requests a chronological ordering proxy. Tidyverse timing cases run only through one million to avoid large unique-key grouping costs; 10-million cases cover the core storage/compute paths. Three repeats provide exploratory medians, not stable estimates for tiny vectors. timing.svg plots constructor and subset scaling; date-classification.svg compares direct/staged mixed classification."
  ),
  file.path(root, "performance_results.md")
)

# Standalone plots use base R to avoid adding package dependencies.
cols <- setNames(hcl.colors(length(unique(m$representation)), "Dark 3"), unique(m$representation))
svg(file.path(root, "memory.svg"), width = 10, height = 6)
plot(
  NA,
  xlim = range(m$n),
  ylim = range(m$bytes),
  log = "xy",
  xlab = "Observations",
  ylab = "Object bytes",
  main = "Materialized objects: random unit distribution"
)
for (name in names(cols)) {
  z <- subset(m, distribution == "random" & representation == name)
  lines(z$n, z$bytes, col = cols[name], type = "b", pch = 16)
}
legend("topleft", names(cols), col = cols, lty = 1, cex = .7)
dev.off()
svg(file.path(root, "timing.svg"), width = 12, height = 6)
par(mfrow = c(1, 2))
for (op in c("validated_constructor", "subset")) {
  z <- subset(t, distribution == "random" & operation == op)
  plot(
    NA,
    xlim = range(z$n),
    ylim = range(z$seconds[z$seconds > 0]),
    log = "xy",
    xlab = "Observations",
    ylab = "Seconds",
    main = op
  )
  for (name in names(cols)) {
    a <- z[z$representation == name, ]
    lines(a$n, a$seconds, col = cols[name], type = "b", pch = 16)
  }
  legend("topleft", names(cols), col = cols, lty = 1, cex = .6)
}
dev.off()
svg(file.path(root, "date-classification.svg"), width = 10, height = 6)
z <- subset(t, distribution == "shared" & representation %in% c("D_native", "D_R", "staged_native_units"))
plot(
  NA,
  xlim = range(z$n),
  ylim = range(z$seconds[z$seconds > 0]),
  log = "xy",
  xlab = "Observations",
  ylab = "Seconds",
  main = "Equivalent mixed scheme: shared reference Date"
)
cs <- hcl.colors(3, "Dark 3")
ns <- unique(z$representation)
for (i in seq_along(ns)) {
  a <- subset(z, representation == ns[i])
  lines(a$n, a$seconds, col = cs[i], type = "b", pch = 16)
}
legend("topleft", ns, col = cs, lty = 1)
dev.off()
svg(file.path(root, "allocation.svg"), width = 10, height = 6)
par(mar = c(10, 4, 4, 2) + .1)
z <- subset(t, n == 1e6 & distribution == "shared")
barplot(
  z$allocated_bytes / 1e6,
  names.arg = z$representation,
  las = 2,
  ylab = "Aggregate R allocation MB",
  main = "Date classification allocation (one million)",
  col = hcl.colors(nrow(z), "Dark 3")
)
dev.off()
write.csv(construct, file.path(root, "results/constructor-relative.csv"), row.names = FALSE)
write.csv(mem, file.path(root, "results/memory-relative.csv"), row.names = FALSE)
# All matched workload ratios, with semantic caveats in the report.
keys <- c("n", "distribution", "operation")
b <- subset(t, representation == "baseline", select = c(keys, "seconds", "allocated_bytes"))
names(b)[4:5] <- c("baseline_seconds", "baseline_allocated_bytes")
ratios <- merge(t, b, by = keys)
ratios$time_relative <- ratios$seconds / ratios$baseline_seconds
ratios$allocation_relative <- ifelse(
  ratios$baseline_allocated_bytes > 0,
  ratios$allocated_bytes / ratios$baseline_allocated_bytes,
  NA
)
write.csv(ratios, file.path(root, "results/operation-relative.csv"), row.names = FALSE)
d <- subset(
  t,
  representation %in%
    c("D_native", "D_R", "staged_native_units") &
    distribution %in% c("shared", "individual")
)
b <- subset(d, representation == "D_native", select = c("n", "distribution", "seconds", "allocated_bytes"))
names(b)[3:4] <- c("native_seconds", "native_allocated_bytes")
d <- merge(d, b, by = c("n", "distribution"))
d$time_relative_to_native <- d$seconds / d$native_seconds
d$allocation_relative_to_native <- d$allocated_bytes / d$native_allocated_bytes
write.csv(d, file.path(root, "results/date-relative.csv"), row.names = FALSE)
svg(file.path(root, "memory-distributions.svg"), width = 12, height = 6)
chosen <- c("baseline", "B_raw", "B_integer", "C_adaptive")
z <- subset(m, n == 1e6 & representation %in% chosen)
mat <- xtabs(bytes ~ representation + distribution, z)[chosen, , drop = FALSE] / 1e6
barplot(
  mat,
  beside = TRUE,
  col = hcl.colors(4, "Dark 3"),
  ylab = "Object MB",
  ylim = c(0, 14),
  legend.text = chosen,
  args.legend = list(x = "top", horiz = TRUE, bty = "n", cex = .8),
  main = "One million observations: adaptive storage depends on distribution"
)
dev.off()
