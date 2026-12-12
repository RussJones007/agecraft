# Exploratory R-only factor conversion, restricted to supported simple time units.
prototype_unit_conversion <- function(values, from_unit, to_unit) {
  from_unit <- agecraft:::normalize_age_unit(from_unit)
  to_unit <- agecraft:::normalize_age_unit(to_unit)
  if (identical(from_unit, to_unit)) return(as.numeric(values))
  supported <- c("second", "minute", "hour", "day", "week", "month", "year")
  if (length(values) > 1L && from_unit %in% supported && to_unit %in% supported) {
    probe <- units::set_units(c(0, 1), from_unit, mode = "standard")
    probe <- as.numeric(units::set_units(probe, to_unit, mode = "standard"))
    if (probe[1L] == 0 && is.finite(probe[2L]) && probe[2L] > 0) {
      return(probe[2L] * as.numeric(values))
    }
  }
  x <- units::set_units(as.numeric(values), from_unit, mode = "standard")
  as.numeric(units::set_units(x, to_unit, mode = "standard"))
}
