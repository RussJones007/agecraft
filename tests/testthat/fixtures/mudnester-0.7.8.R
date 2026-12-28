structure(
  list(
    scheme = c(
      "abs_5yr",
      "unicef_child_bands",
      "neonatal_early",
      "paediatric_developmental",
      "covid19_severity_strata"
    ),
    family = structure(
      c(1L, 2L, 5L, 5L, 6L),
      levels = c(
        "national_stats",
        "international_stats",
        "vaccination",
        "surveillance",
        "clinical_developmental",
        "disease_specific"
      ),
      class = "factor"
    ),
    focus_tags = list(
      c("fine_grained", "national_au"),
      c("paediatric", "who_standard"),
      c("paediatric", "fine_grained"),
      c("paediatric", "fine_grained"),
      c("research", "fine_grained")
    ),
    n_bands = c(18L, 6L, 5L, 7L, 8L),
    breaks = list(
      c(0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80, 85, Inf),
      c(0, 1, 5, 10, 15, 18, Inf),
      c(0, 1, 3, 7, 28, Inf),
      c(0, 0.0766598220396988, 1, 3, 5, 13, 18, Inf),
      c(0, 18, 30, 40, 50, 60, 70, 80, Inf)
    ),
    labels = list(
      c(
        "0-4",
        "5-9",
        "10-14",
        "15-19",
        "20-24",
        "25-29",
        "30-34",
        "35-39",
        "40-44",
        "45-49",
        "50-54",
        "55-59",
        "60-64",
        "65-69",
        "70-74",
        "75-79",
        "80-84",
        "85+"
      ),
      c("0-1", "1-4", "5-9", "10-14", "15-<18", "18+"),
      c("0-<24h", "24-<72h", "72h-<7d", "7-<28d", "28d+"),
      c(
        "Neonate (0-28d)",
        "Infant (28d-12m)",
        "Toddler (1-3y)",
        "Preschool (3-5y)",
        "School-age (5-13y)",
        "Adolescent (13-17y)",
        "Adult (18y+)"
      ),
      c("0-<18", "18-29", "28-39", "38-49", "48-59", "58-69", "68-79", "80+")
    ),
    age_unit = structure(c(1L, 1L, 2L, 1L, 1L), levels = c("years", "days"), class = "factor"),
    source = c(
      "ABS Age Standard",
      "UNICEF child/adolescent standard",
      "Neonatal staging convention",
      "Standard paediatric developmental-stage convention",
      "COVID-19 severity/outcome research convention"
    ),
    source_url = c(NA_character_, NA_character_, NA_character_, NA_character_, NA_character_),
    last_checked = structure(c(20623, 20623, 20623, 20623, 20623), class = "Date"),
    is_illustrative = c(FALSE, FALSE, FALSE, FALSE, TRUE)
  ),
  row.names = c(2L, 13L, 38L, 39L, 45L),
  class = "data.frame"
)
