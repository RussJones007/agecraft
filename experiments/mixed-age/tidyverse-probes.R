devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
rows <- list()
for (representation in c("A", "B_raw", "B_integer", "C")) {
  ctor <- switch(
    representation,
    A = attr_age,
    B_raw = record_age,
    B_integer = function(v, u) record_age(v, u, "integer"),
    C = adaptive_age
  )
  x <- ctor(c(1, 1, NA, 6), c("day", "week", "day", "month"))
  df <- tibble::tibble(id = 1:4, age = x)
  operations <- list(
    tibble = function() df,
    mutate = function() dplyr::mutate(df, copy = age),
    filter = function() dplyr::filter(df, id < 3),
    arrange = function() dplyr::arrange(df, age),
    group_summarise = function() dplyr::summarise(dplyr::group_by(df, age), n = dplyr::n()),
    bind_rows = function() dplyr::bind_rows(df, df),
    left_join = function() dplyr::left_join(df, df, by = "age", relationship = "many-to-many"),
    enframe = function() tibble::enframe(x),
    pack_unpack = function() tidyr::unpack(tidyr::pack(df, reported = c(id, age)), reported),
    columns_roundtrip = function() mixed_columns(from_columns(mixed_columns(x), ctor)),
    pillar = function() capture.output(print(df)),
    record_missing_slice = function() {
      if (grepl("B", representation)) {
        mixed_columns(vctrs::vec_slice(x, NA_integer_))
      } else {
        mixed_columns(x[NA_integer_])
      }
    }
  )
  for (operation in names(operations)) {
    message(representation, " ", operation)
    result <- tryCatch(
      {
        out <- operations[[operation]]()
        # Detect stale per-element metadata even when the table operation succeeds.
        age <- if (is.data.frame(out) && "age" %in% names(out)) out$age else NULL
        if (!is.null(age) && length(mixed_codes(age)) != length(mixed_values(age))) {
          stop("Unit metadata length desynchronized")
        }
        if (!is.null(age)) {
          ids <- if ("id" %in% names(out)) {
            out$id
          } else if ("id.x" %in% names(out)) {
            out$id.x
          } else {
            NULL
          }
          if (!is.null(ids) && !identical(mixed_codes(age), mixed_codes(x)[ids])) {
            stop("Unit metadata values corrupted")
          }
        }
        if (operation == "left_join" && nrow(out) != 4L) {
          stop("Join merged different reported units")
        }
        if (operation == "group_summarise" && nrow(out) != 4L) {
          stop("Distinct reported units merged")
        }
        if (operation == "arrange" && !grepl("B", representation)) {
          stop("Unsafe numeric ordering ignores units")
        }
        list(
          status = "pass",
          detail = if (operation == "record_missing_slice") paste(out$unit, collapse = ",") else ""
        )
      },
      error = function(e) list(status = "unsupported", detail = conditionMessage(e))
    )
    rows[[length(rows) + 1L]] <- data.frame(
      representation,
      operation,
      status = result$status,
      detail = result$detail
    )
  }
}
write.csv(do.call(rbind, rows), "experiments/mixed-age/results/tidyverse.csv", row.names = FALSE)
