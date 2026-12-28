# Regenerate all six review reports and figures from saved measurement files.
root <- "benchmarks/elapsed_and_classification"
read <- function(name) read.csv(file.path(root, "results", name), stringsAsFactors = FALSE)
a <- read("baseline.csv")
b <- read("optimized.csv")
keys <- c("operation", "n", "k", "scenario")
comparison <- merge(a, b, by = keys, suffixes = c("_before", "_after"))
comparison$speedup <- comparison$median_seconds_before / comparison$median_seconds_after
comparison$allocation_reduction <- 1 - comparison$allocated_bytes_after / comparison$allocated_bytes_before
write.csv(comparison, file.path(root, "results", "comparison.csv"), row.names = FALSE)
md <- function(d) {
  d[] <- lapply(d, function(x) if (is.numeric(x)) format(round(x, 3), trim = TRUE, scientific = FALSE) else x)
  c(
    paste0("| ", paste(names(d), collapse = " | "), " |"),
    paste0("| ", paste(rep("---", ncol(d)), collapse = " | "), " |"),
    apply(d, 1, function(x) paste0("| ", paste(x, collapse = " | "), " |"))
  )
}
operation_labels <- function(values) {
  map <- c(
    categorize = "categorize_age()",
    categorize_named = "categorize_age()",
    categorize_k = "categorize_age()",
    fused = "categorize_age_from_dates()",
    conversion = "as_age(day to hour)",
    classification_conversion = "categorize_age(month to year)",
    construction_age = "age()",
    construction_group = "age_group()",
    validate_scheme = "validate_age_scheme()"
  )
  for (unit in c("second", "minute", "hour", "day", "week", "year", "month")) {
    for (output in c("age", "numeric", "units")) {
      label <- paste0("calculate_age(", unit, ", ", output, ")")
      map[paste(unit, output, sep = "_")] <- label
      map[paste("calculate", unit, output, sep = "_")] <- label
      map[paste("calendar", unit, output, sep = "_")] <- label
    }
  }
  result <- unname(map[values])
  result[is.na(result)] <- values[is.na(result)]
  result
}
perf <- function(d) {
  data.frame(
    Operation = operation_labels(d$operation),
    N = d$n,
    Scenario = d$scenario,
    Before_ms = 1000 * d$median_seconds_before,
    After_ms = 1000 * d$median_seconds_after,
    Speedup = d$speedup,
    Before_MiB = d$allocated_bytes_before / 2^20,
    After_MiB = d$allocated_bytes_after / 2^20
  )
}
# Preserve each variant explicitly before merging block summaries.
accept_variant <- function(v) {
  d <- do.call(
    rbind,
    lapply(
      list.files(file.path(root, "results"), paste0("^acceptance_", v, "_[12]\\.csv$"), full.names = TRUE),
      read.csv
    )
  )
  aggregate(d[c("median_seconds", "allocated_bytes")], d[c("operation", "n", "scenario")], median)
}
acc <- merge(
  accept_variant("baseline"),
  accept_variant("optimized"),
  by = c("operation", "n", "scenario"),
  suffixes = c("_before", "_after")
)
acc$speedup <- acc$median_seconds_before / acc$median_seconds_after
write.csv(acc, file.path(root, "results", "acceptance_comparison.csv"), row.names = FALSE)
primary <- subset(acc, operation %in% c("categorize", "day_numeric", "week_numeric"))
scale <- subset(
  comparison,
  (operation == "categorize" & scenario == "equal") |
    (operation %in% c("calculate_day_numeric", "calculate_week_numeric") & scenario == "Date_scalar")
)
ext <- merge(
  read("external_baseline.csv"),
  read("external_optimized.csv"),
  by = keys,
  suffixes = c("_before", "_after")
)
ext_table <- data.frame(
  Implementation = ext$operation,
  N = ext$n,
  Scenario = ext$scenario,
  Before_ms = 1000 * ext$median_seconds_before,
  After_ms = 1000 * ext$median_seconds_after,
  After_MiB = ext$allocated_bytes_after / 2^20
)
stages <- read.csv(file.path(root, "profiling", "baseline_stages.csv"))
stage_table <- data.frame(
  Stage = stages$operation,
  Milliseconds = stages$median_seconds * 1000,
  MiB = stages$allocated_bytes / 2^20
)
experiment <- read("experiments.csv")
experiment <- subset(experiment, n == 1e6 & (k == 22 | grepl("elapsed", operation)))
experiment_table <- data.frame(
  Method = experiment$operation,
  Milliseconds = experiment$median_seconds * 1000,
  MiB = experiment$allocated_bytes / 2^20
)
regressions <- subset(
  comparison,
  n == 1e5 &
    operation %in%
      c(
        "calendar_year_age",
        "calendar_year_numeric",
        "calendar_month_age",
        "calendar_month_numeric",
        "fused",
        "conversion",
        "classification_conversion",
        "construction_age",
        "construction_group",
        "validate_scheme"
      )
)
flagged <- subset(
  comparison,
  median_seconds_after > 1.25 * median_seconds_before & median_seconds_after - median_seconds_before > .005
)
write.csv(flagged, file.path(root, "results", "regression_flags.csv"), row.names = FALSE)
write_report <- function(name, lines) writeLines(lines, file.path(root, "reports", paste0(name, ".md")))
validation <- readLines(file.path(root, "results", "validation.txt"))
write_report(
  "optimization_summary",
  c(
    "# Faster elapsed ages and classification of existing ages",
    "",
    "This investigation retains Agecraft's public API, S3/vctrs/ivs representations, exact half-open boundaries, units, validation and diagnostics. It starts from local main 93032cc (version 0.1.0.9005). Work was isolated on optimization/elapsed-and-classification through 36fd3b5 and integrated into main for development version 0.1.0.9006 after maintainer approval on 2026-12-14. Measurements retain their original 0.1.0.9005 source identities.",
    "",
    "The main classification costs were observation-sized factor/character reconstruction and membership-table preparation. The optimized implementation constructs age groups from integer identifiers, using the existing private constructor, and reuses the fused calendar engine's binary interval search for disjoint definitions. Overlap, interval-observation and diagnostic cases retain the general path. Current definitions are checked on every call; no mutable-S3 validity cache is introduced.",
    "",
    "Elapsed calculation uses vectorized seconds arithmetic for ordinary Date and POSIXct inputs. It preserves both Date-to-second multiplications before subtraction, fractional precision, scalar recycling, reversed-date policy and all three output conventions. Subclasses retain difftime dispatch. No new native elapsed kernel or runtime dependency was added.",
    "",
    "## Separate-process acceptance results",
    "",
    "Classification uses actual five-year cuts through age 110 plus an open final band. Values below are medians of two twenty-repetition block medians, run in baseline/optimized/optimized/baseline order. Memory is cumulative R-visible allocation per call.",
    "",
    md(perf(primary)),
    "",
    "Classification met the exploratory execution-time and allocation targets at one million observations. Elapsed day/week calculation improved but remained above the exploratory one-millisecond target at 100,000 observations. These targets were not acceptance criteria.",
    "",
    "Small interactive calls remain dominated by definition validation. The practical classification gains matter most for large surveillance datasets. Elapsed gains are more modest because input policy checks and result construction remain.",
    "",
    "## External context",
    "",
    md(ext_table),
    "",
    "External classification results contain different information: findInterval returns identifiers; cut and AMR return ordinary factors; ageutils returns a tibble containing an interval factor and per-observation bounds; ivs returns a membership table. Agecraft retains an ordered agecraft_group with level-aligned ivs definitions and observation units. Timing differences do not imply equivalent analytical capabilities. External classification inputs exclude missing ages because ageutils rejects them. All measured group identifiers were checked against an independent findInterval reference.",
    "",
    "Historical task figures (2.603 ms days, 4.134 ms weeks at 100,000; 126.7 ms and 118.3 MiB classification at one million) are context, not the denominator for reported improvements. The named original comparative reports could not be located locally, so exact original-study replication and environment matching cannot be certified.",
    "",
    "## Correctness and limits",
    "",
    readLines(file.path(root, "results", "differential.txt")),
    readLines(file.path(root, "results", "differential_edges.txt")),
    "",
    grep("FAIL|0 errors", validation, value = TRUE),
    "",
    "Complete attributes, levels, unused categories, ordered behavior, missing assignments, interval output, unit conversions, approximate conversion policy and diagnostic classes/messages/counts are included in differential comparisons. See correctness_and_regression.md for full suite and check outcomes.",
    "",
    "Arithmetic classification was rejected after 13 decimal-boundary differences. Removing scheme validation and adding another same-unit branch were rejected: validation must remain safe for modified S3 objects, and alignment already allocates no observation vector. R arithmetic was retained for elapsed ages because it improves the existing implementation with less maintenance than another compiled kernel. A debug-object pilot is preserved but excluded from accepted results.",
    "",
    "The maintainer reviewed the evidence and approved integration into main on 2026-12-14 for development version 0.1.0.9006. Remaining limits include host timing variability, one platform, a single peak-RSS run per selected case, and potentially unchanged or noisy fallback workloads. Detailed scripts, raw data and six reports are retained in this directory."
  )
)
write_report(
  "classification_profiling",
  c(
    "# Classification execution and memory",
    "",
    "categorize_age is an ordinary function, not an S3 generic. It checks input kind and policy arguments, extracts validated scheme definitions when supplied, sorts definitions or constructs numeric cuts, reconciles units, derives the explicit scheme domain, finds memberships, resolves overlap policy, constructs the ordered assignment and restores observation names/unit metadata.",
    "",
    "The baseline disjoint path converts ages to numeric, uses findInterval on sorted lower bounds, masks unmatched values against exclusive upper bounds and constructs a needles/haystack data frame. age_match_indices checks duplicate observation identifiers and creates a second assignment vector. Factor construction then maps identifiers to labels, as.character expands them per observation, and age_group validates labels and matches them back to identifiers.",
    "",
    "## Baseline stage measurements",
    "",
    md(stage_table),
    "",
    "These are separately timed operations at one million observations and 22 intervals, with unmatched=allow. They are not additive percentages. Rprof samples attributed 38.4% total time to locations and 42.9% to age_group; the full chain also includes factor construction and diagnostics. Sampling used the host's effective 10 ms interval. Rprofmem allocation traces identify observation-sized vectors separately from small definition metadata.",
    "",
    "## Alternatives",
    "",
    md(experiment_table),
    "",
    "The search experiment compares identifiers for base/C++ and a richer membership table for ivs. Binary search is shared with calendar classification via one private scalar helper. Regular-width arithmetic was screened separately, but 13 decimal-boundary mismatches reject a general replacement. No tolerance was introduced.",
    "",
    "The integer-only experiment is an internal-constructor lower bound and deliberately excludes definition validation. The public implementation keeps validation using an empty age_group prototype, then builds assignments directly from validated identifiers. A category-sized factor preserves legacy duplicate-label collapsing and missing-level behavior; this is not an observation-sized intermediate factor.",
    "",
    "Matching units already return the original age and interval objects from alignment. Its measured zero allocation does not justify a second unit system. Scheme extraction still validates the current object; no cached ordering, overlap or completeness flags are trusted. The private native caller checks present, sorted, disjoint current bounds on each call. Interval observations, overlaps, empty/missing definitions and unmatched diagnostics use the old general implementation. Under warn/error, the kernel returns NULL at the first unmatched value and diagnostics are produced by the original worker, preserving domain counts and sample indices.",
    "",
    "The default warn policy formerly built observation-sized matched/unmatched sets even for fully matched data. The native search proves that every present value matched while producing codes; only genuinely unmatched data falls back to the full diagnostic worker. This preserves option validation and warning/error details without redundant diagnostic arrays for successful input.",
    "",
    "Age-class input still makes one numeric coercion vector before the native search; plain numeric input avoids that copy. Zero-copy handling of additional numeric subclasses remains a possible future experiment requiring careful preservation of coercion dispatch.",
    "",
    "Definitions and label validation scale with interval count; age conversion, searching and output construction scale with observations. Binary search is O(n log k); category validation/order remain O(k log k). All-membership classification is unchanged. Unmatched diagnostic fallbacks can perform an extra partial native search and allocation; full correctness is prioritized over forcing every input through the compact path."
  )
)
write_report(
  "fixed_duration_profiling",
  c(
    "# Fixed-duration execution and memory",
    "",
    "calculate_age matches unit/output/leap policy, coerces reference input with as.Date when the start is Date, asserts Date/Date or POSIXct/POSIXct, recycles via vctrs, and applies reversed-date diagnostics/masking. Year/month units use the unchanged calendar engine. Fixed units formerly passed through difftime in seconds, divided by a unit constant, and constructed a fractional age or floored numeric/units result.",
    "",
    "The baseline profile at one million Date observations attributed 66% total sampled time to difftime and 23.6% to reversed-date policy checks. Date-to-POSIXct coercion and repeated temporary numeric vectors were material allocation costs. The policy checks remain; numeric output already avoided age-class construction before this work.",
    "",
    md(experiment_table[grepl("elapsed", experiment_table$Method), ]),
    "",
    "These raw arithmetic experiments exclude public input validation/output construction. The C++ prototype includes numeric coercion; no claim is made that every possible native implementation is slower. The simpler R implementation was adopted because it reduces temporary classes/vectors without adding a second native calculation engine.",
    "",
    "For Date pairs, the result is (numeric(end)*86400 - numeric(start)*86400) / seconds_per_unit. The two multiplications intentionally retain difftime's rounding for fractional Date values; (end-start)/7 is not substituted. POSIXct pairs subtract their numeric seconds directly. Constants for seconds/minutes/hours/days/weeks remain 1/60/3600/86400/604800. Calendar months/years are not approximated.",
    "",
    "The optimized arithmetic is guarded by exact ordinary Date/POSIXct class vectors; subclasses retain dependency dispatch. Supported mixed Date/POSIXct input follows the existing Date-start coercion; POSIXct starts still require POSIXct references. Civil calendar behavior, time zones, DST, empty/scalar inputs and vector recycling remain unchanged. Fractional native ages still pass through the age constructor's full validation. Completed numeric and units outputs retain floor and their original constructors.",
    "",
    "## Public acceptance results",
    "",
    md(perf(subset(acc, operation %in% c("day_numeric", "week_numeric", "day_age", "week_age"))))
  )
)
peak_files <- list.files(file.path(root, "results"), "^peak_.*\\.txt$", full.names = TRUE)
peak_table <- do.call(
  rbind,
  lapply(peak_files, function(path) {
    lines <- readLines(path)
    rss <- as.numeric(sub(".*: ", "", grep("Maximum resident set size", lines, value = TRUE)))
    data.frame(Workload = sub(".txt$", "", sub("^peak_", "", basename(path))), Peak_RSS_MiB = rss / 1024)
  })
)
write_report(
  "optimization_benchmarks",
  c(
    "# Performance results",
    "",
    "## Accepted primary comparisons",
    "",
    md(perf(primary)),
    "",
    "## Scaling sweep",
    "",
    md(perf(scale)),
    "",
    "![Classification time and allocation](../figures/classification.png)",
    "",
    "![Fixed-duration time and allocation](../figures/elapsed.png)",
    "",
    "## External implementations",
    "",
    md(ext_table),
    "",
    "Installed comparison versions: R 4.6.2; bench 1.1.4; timeplyr 1.1.2; lubridate 1.9.5; clock 0.7.4; ageutils 0.1.2; AMR 3.1.0; ivs 0.2.0. Both Agecraft variants retain version 0.1.0.9005 and are distinguished by source revision and hashes. Full dependency/session versions are saved beside the measurements.",
    "",
    "See optimization_summary.md for return-value differences. Day/week comparisons return completed plain numeric values; all equal the independent expected values before timing. Clock uses fixed sys-time durations cast to seconds. Classifications use positive fractional ages and exact boundaries are covered separately by correctness tests.",
    "",
    paste(
      nrow(comparison),
      "paired sweep cases are saved, plus the separate acceptance, external and search/arithmetic experiments."
    ),
    "",
    "CSV files retain the 25th/75th percentiles, elapsed extrema, observations per second, allocation and GC frequency. The complete sweep uses 15 iterations through one million, five at ten million; separate-process acceptance uses two 20-iteration blocks per variant, each with three warmups. External order is randomized. The sweep order is fixed and resumable. See methodology.md for scope and limitations.",
    "",
    "The debug-build pilot is excluded. Initial small-case baseline work overlapped short correctness runs, so the balanced fresh-process acceptance evidence governs primary conclusions. The full sweep is scaling/regression screening rather than a controlled claim about every tiny timing difference. There is no universal speed guarantee.",
    "",
    md(peak_table),
    "",
    "Peak process RSS values are in results/peak_*.txt and include R, packages, fixtures and output. They are single isolated ten-million-row workloads, not incremental per-call allocation. They must not be compared directly to bench::mark cumulative allocated bytes."
  )
)
write_report(
  "correctness_and_regression",
  c(
    "# Correctness and regression",
    "",
    validation,
    "",
    readLines(file.path(root, "results", "differential.txt")),
    readLines(file.path(root, "results", "differential_edges.txt")),
    "",
    "Baseline objects were generated by an isolated installed starting package. Optimized outputs are compared with identical(), including full S3 attributes and interval records. Randomized classification spans irregular/gapped/duplicate definitions, all overlap policies and factor/interval returns. Edge comparisons include all unmatched policies, empty/missing definitions, negative/outside-domain observations through the existing numeric policy, unit-bearing inputs and interval observations, matching/differing units, approximate conversion opt-in and both conversion directions. Date comparisons span all elapsed units/returns, fractional Date/POSIXct, scalar/vector references, missing/reversed/empty values, names, integer storage, mixed inputs, subclasses and extreme values.",
    "",
    "Permanent testthat assertions provide independent expected labels and exact elapsed seconds through difftime, DST at the spring transition, class/metadata identity, empty/recycling behavior, duplicate-level handling, overlaps, vctrs slicing and concatenation. The existing full suite adds timezone, leap-day, calendar, supported methods, ivs, scheme mutation and dimensional validation coverage. No new correctness issue was found by these comparisons.",
    "",
    readLines(file.path(root, "results", "api.txt")),
    "",
    "Public formals, exports and S3 registrations are unchanged (apart from private native routine registration). No runtime dependency, formal S3 class or public function was added. Calendar scalar arithmetic and fused date semantics remain the same; the shared search expression is factored into one helper.",
    "",
    "## Representative regression sweep",
    "",
    md(perf(regressions)),
    "",
    paste(nrow(flagged), "sweep cases exceeded both the 25% and 5 ms screening thresholds."),
    "",
    "All sweep cases exceeding both 25% and 5 ms slower are listed in results/regression_flags.csv. These are screening flags, not proof of a regression. Balanced acceptance remeasures calendar year/month and fused calculation separately. Unchanged conversion/constructors/validation can vary with GC state and host load; memory and source identity help distinguish noise. Review flags alongside the complete data before publishing broad performance claims.",
    "",
    "Balanced acceptance at 100,000 observations found fused date classification effectively unchanged (14.203 to 14.207 ms). Calendar year/month medians were within approximately 4% of baseline, with identical allocation. No meaningful shared-calendar regression was reproduced.",
    "",
    "All previous tracked benchmarking scripts and results are unchanged relative to main. The original mixed-age checkout and untracked pilot directory are preserved. This checkout's diff is limited to the targeted production functions, generated native registration, tests and the new investigation directory."
  )
)
write_report(
  "implementation_review",
  c(
    "# Implementation review",
    "",
    "Production changes are confined to R/Age_calculation.r, R/age-interval-classify.R, src/calendar-age.cpp and generated R/RcppExports.R/src/RcppExports.cpp.",
    "",
    "1. Construct classified groups directly from integer identifiers. Category-sized factor handling and empty-group validation retain complete level/definition invariants and duplicate-label compatibility. Observation names and legacy observation-unit attributes are restored exactly as before.",
    "",
    "2. Reuse native binary interval search for disjoint numeric classification. One scalar search helper now serves both the existing fused calendar loop and existing-age classification. R checks current definition eligibility and policy; the general implementation remains the diagnostic/overlap/interval fallback. Native loops check interrupts every 65,536 observations and return compact integer codes.",
    "",
    "3. Replace temporary difftime/POSIXct construction for ordinary fixed-duration inputs with vectorized numeric seconds arithmetic. All argument validation, recycling, warnings, negative-date masking, class construction and floor behavior remain. Subclasses retain dispatch.",
    "",
    "The build ignore file also excludes the worktree .git file. The initial package check included that file and reported a third note; the packaging correction removes it without affecting installed behavior. The original check log is preserved separately and the complete check was repeated.",
    "",
    "The change adds one private native entry point and one private R eligibility helper, plus a shared scalar search helper. It adds no runtime dependency, cache, public interface, formal class or alternate scheme representation. It removes observation-sized label reconstruction. Generated wrappers should be maintained with Rcpp::compileAttributes().",
    "",
    "Rejected alternatives: arithmetic regular-bin indexing (boundary errors), removing scheme validation (mutable S3 safety), an additional matching-unit shortcut (already cheap), whole-day Date arithmetic (rounding-convention risk), and a separate native elapsed engine (extra implementation for a smaller remaining bottleneck). Existing overlap enumeration and all-membership output remain with ivs.",
    "",
    "Future work could investigate scalar reference-date recycling and native policy masks, but neither is justified here without new profiling and independent correctness evidence. Do not infer published scheme provenance or analytical equivalence from speed comparisons.",
    "",
    "The maintainer approved integration on 2026-12-14, and the branch through 36fd3b5 was merged into main for development version 0.1.0.9006. The correctness_and_regression.md report records the investigation validation; version-specific integration checks are recorded in docs/CURRENT_STATE.md. Saved performance results retain their measured 0.1.0.9005 source identities. Reproduce using README.md, acceptance.sh and final_validation.sh, and regenerate all six reports with Rscript benchmarks/elapsed_and_classification/render_reports.R."
  )
)
# Standalone figures from accepted sweep data.
for (kind in c("classification", "elapsed")) {
  d <- if (kind == "classification") {
    subset(scale, operation == "categorize")
  } else {
    subset(scale, operation == "calculate_week_numeric")
  }
  d <- d[order(d$n), ]
  png(file.path(root, "figures", paste0(kind, ".png")), width = 1200, height = 500, res = 120)
  par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))
  matplot(
    d$n,
    cbind(d$median_seconds_before, d$median_seconds_after) * 1000,
    type = "b",
    log = "xy",
    pch = c(1, 16),
    lty = 1,
    col = c("#777777", "#0072B2"),
    xlab = "Observations",
    ylab = "Execution time (ms)",
    main = kind
  )
  legend(
    "topleft",
    c("Baseline", "Optimized"),
    col = c("#777777", "#0072B2"),
    pch = c(1, 16),
    lty = 1,
    bty = "n"
  )
  matplot(
    d$n,
    cbind(d$allocated_bytes_before, d$allocated_bytes_after) / 2^20,
    type = "b",
    log = "xy",
    pch = c(1, 16),
    lty = 1,
    col = c("#777777", "#0072B2"),
    xlab = "Observations",
    ylab = "Cumulative R allocation (MiB)",
    main = "Allocation per call"
  )
  dev.off()
}
