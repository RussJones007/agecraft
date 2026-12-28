devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
set.seed(22)
rows <- list()
for (n in c(1000, 100000, 1000000)) {
  ref <- as.Date("2026-01-01")
  # Ensure neonatal, infant and adult observations in the same report.
  b <- ref - sample(c(0:27, 28:364, 365:35000), n, TRUE)
  f <- function() agecraft::age_auto_unit(b, ref, allowed_units = c("day", "week", "month", "year"))
  old <- f()
  x <- record_age(as.numeric(old), tolower(names(old)))
  stopifnot(
    identical(mixed_values(x), as.numeric(old)),
    identical(unit_dictionary[mixed_codes(x)], tolower(names(old)))
  )
  z <- bench::mark(f(), iterations = 3, min_time = 0, check = FALSE, filter_gc = FALSE)
  rows[[length(rows) + 1L]] <- data.frame(
    n,
    seconds = as.double(z$median),
    allocated_bytes = as.double(z$mem_alloc),
    gc = z$n_gc,
    legacy_named_numeric_bytes = as.double(object.size(old)),
    B_raw_bytes = as.double(object.size(x)),
    legacy_lobstr_bytes = as.double(lobstr::obj_size(old)),
    B_raw_lobstr_bytes = as.double(lobstr::obj_size(x))
  )
}
write.csv(do.call(rbind, rows), "experiments/mixed-age/results/legacy-reporting.csv", row.names = FALSE)
