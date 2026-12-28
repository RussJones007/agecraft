devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
rows <- list()
for (kind in c("A", "B_raw", "B_integer", "C")) {
  ctor <- switch(
    kind,
    A = attr_age,
    B_raw = record_age,
    B_integer = function(v, u) record_age(v, u, "integer"),
    C = adaptive_age
  )
  x <- ctor(c(7, 1, NA), c("day", "week", "day"))
  ops <- list(
    sort = function() sort(x),
    minimum = function() min(x, na.rm = TRUE),
    maximum = function() max(x, na.rm = TRUE),
    mean = function() mean(x, na.rm = TRUE),
    relational = function() x[1] < x[2],
    equality = function() x[1] == x[2],
    is_na = function() is.na(x),
    normalized_mean = function() mean(normalize_mixed(x, "day"), na.rm = TRUE),
    normalized_classification = function() {
      categorize_age(normalize_mixed(x, "day"), by = age_interval(by = c(0, 7, 28, Inf), unit = "day"))
    },
    unit_aggregation = function() {
      dplyr::summarise(
        dplyr::group_by(tibble::as_tibble(mixed_columns(x)), unit),
        mean = mean(value, na.rm = TRUE),
        .groups = "drop"
      )
    }
  )
  for (op in names(ops)) {
    a <- tryCatch(
      {
        z <- ops[[op]]()
        list(status = "executes", result = paste(capture.output(print(z)), collapse = " "))
      },
      error = function(e) list(status = "unsupported", result = conditionMessage(e))
    )
    if (
      a$status == "executes" &&
        kind %in% c("A", "C") &&
        op %in% c("sort", "minimum", "maximum", "mean", "relational", "equality")
    ) {
      a$status <- "unsafe_numeric_fallback"
    }
    rows[[length(rows) + 1L]] <- data.frame(
      representation = kind,
      operation = op,
      status = a$status,
      result = a$result
    )
  }
}
write.csv(do.call(rbind, rows), "experiments/mixed-age/results/operations.csv", row.names = FALSE)
