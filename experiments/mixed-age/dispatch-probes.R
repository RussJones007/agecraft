devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
# Deliberately unsafe local mock-ups test inherited assumptions; never production objects.
x <- agecraft::age(c(7, 1), "year")
attr(x, "unit_codes") <- c(4L, 5L)
class(x) <- c("agecraft_mixed_subclass", class(x))
subclass_comparison <- tryCatch(as.character(vctrs::vec_equal(x[1], x[2])), error = conditionMessage)
unified_conversion <- tryCatch(
  paste(as.numeric(agecraft::as_age(x, "day", allow_approx = TRUE)), collapse = ","),
  error = conditionMessage
)
write.csv(
  data.frame(
    design = c("subclass", "unified_existing_methods", "independent_record"),
    result = c(
      paste(subclass_comparison, collapse = ","),
      unified_conversion,
      paste(mixed_compare(record_age(7, "day"), record_age(1, "week")), collapse = ",")
    ),
    interpretation = c(
      "Inherited comparison ignores heterogeneous metadata",
      "Existing scalar unit controls conversion; every relevant method needs audit",
      "Explicit semantic comparison recognizes equal fixed durations"
    )
  ),
  "experiments/mixed-age/results/dispatch.csv",
  row.names = FALSE
)
# Explicit reporting identity supports grouping/joining using portable columns.
x <- record_age(c(1, 1, NA, 6), c("day", "week", "day", "month"))
tab <- tibble::as_tibble(mixed_columns(x))
counts <- dplyr::summarise(dplyr::group_by(tab, value, unit), n = dplyr::n(), .groups = "drop")
stopifnot(nrow(counts) == 4L, nrow(dplyr::left_join(tab, tab, by = c("value", "unit"))) == 4L)
write.csv(counts, "experiments/mixed-age/results/reporting-counts.csv", row.names = FALSE)
formatted <- record_age(c(7, .5, NA), c("day", "year", "month"))
writeLines(
  capture.output(print(tibble::tibble(reported_age = formatted))),
  "experiments/mixed-age/results/formatting.txt"
)
