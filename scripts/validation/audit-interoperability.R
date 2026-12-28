# Rscript scripts/validation/audit-interoperability.R OUTPUT_CSV
# Development-only probes; optional table packages are not runtime dependencies.
devtools::load_all(quiet = TRUE)
output <- commandArgs(trailingOnly = TRUE)
stopifnot(length(output) == 1L)
rows <- list()
record <- function(label, expression, limitation = FALSE) {
  result <- tryCatch(force(expression), error = function(e) conditionMessage(e))
  rows[[length(rows) + 1L]] <<- data.frame(
    check = label,
    status = if (limitation) "documented boundary" else "supported",
    observed = isTRUE(result),
    detail = if (isTRUE(result)) "" else paste(result, collapse = "; ")
  )
}
a <- age(c(0.5, 7, NA), unit = "year")
bands <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
names(bands) <- c("Preschool", "School", "Adult")
observed <- age_interval(c(0, 5, NA_real_), c(1, 10, NA_real_), unit = "year")
groups <- categorize_age(a, by = bands)
df <- data.frame(id = 1:3, age = a, interval = observed, category = groups)
for (column in c("age", "interval", "category")) {
  record(
    paste("base frame", column),
    identical(df[[column]], get(switch(column, age = "a", interval = "observed", category = "groups")))
  )
  if (requireNamespace("tibble", quietly = TRUE)) {
    record(paste("tibble", column), identical(tibble::as_tibble(df)[[column]], df[[column]]))
  }
  record(
    paste("dplyr filter", column),
    identical(dplyr::filter(df, id != 2)[[column]], df[[column]][c(1, 3)])
  )
  record(
    paste("dplyr arrange", column),
    identical(dplyr::arrange(df, dplyr::desc(id))[[column]], df[[column]][3:1])
  )
  record(
    paste("vctrs bind", column),
    identical(vctrs::vec_rbind(df, df)[[column]], c(df[[column]], df[[column]]))
  )
  record(
    paste("dplyr bind", column),
    identical(dplyr::bind_rows(df, df)[[column]], c(df[[column]], df[[column]]))
  )
}
record("dplyr arithmetic", identical(dplyr::mutate(df, age = age + 1)$age, a + 1))
summary <- dplyr::summarise(dplyr::group_by(df, category), count = dplyr::n(), .groups = "drop")
record("group definitions after summarise", identical(interval_definitions(summary$category), bands))
record("serialization", identical(unserialize(serialize(df, NULL)), df))
wrong <- df
wrong$age <- age(c(0.5, 7, NA), unit = "day")
record(
  "vctrs rejects mixed units",
  inherits(tryCatch(vctrs::vec_rbind(df, wrong), error = identity), "error")
)
record(
  "dplyr rejects mixed units",
  inherits(tryCatch(dplyr::bind_rows(df, wrong), error = identity), "error")
)
if (requireNamespace("data.table", quietly = TRUE)) {
  # Test numeric/factor columns independently of unsupported record columns.
  dt <- data.table::data.table(age = a, category = groups)
  for (column in c("age", "category")) {
    record(paste("data.table subset", column), identical(dt[c(3, 1)][[column]], df[[column]][c(3, 1)]))
    if (column == "age") {
      record("data.table matching age bind", identical(data.table::rbindlist(list(dt, dt))$age, c(a, a)))
    } else {
      record(
        "data.table matching factor binding drops age_group definitions",
        !is_age_group(data.table::rbindlist(list(dt, dt))$category),
        limitation = TRUE
      )
    }
  }
  record(
    "data.table record column workflow is unsupported",
    {
      interval_dt <- data.table::as.data.table(df)
      inherits(tryCatch(interval_dt[c(3, 1)], error = identity), "error")
    },
    limitation = TRUE
  )
  mixed <- data.table::rbindlist(list(
    data.table::data.table(age = a),
    data.table::data.table(age = wrong$age)
  ))
  record(
    "data.table mixed units copy the first attribute without validation",
    identical(attr(mixed$age, "unit"), "year"),
    limitation = TRUE
  )
  changed <- bands
  names(changed) <- c("Different", "School", "Adult")
  other <- categorize_age(a, by = changed)
  mixed <- suppressWarnings(data.table::rbindlist(list(
    data.table::data.table(category = groups),
    data.table::data.table(category = other)
  )))
  record(
    "data.table differing factor definitions lose the validated mapping",
    inherits(tryCatch(interval_definitions(mixed$category), error = identity), "error"),
    limitation = TRUE
  )
}
result <- do.call(rbind, rows)
write.csv(result, output[1], row.names = FALSE)
print(result, row.names = FALSE)
stopifnot(all(result$observed))
