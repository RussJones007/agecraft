# Independent expected definitions: do not derive these from the production CSV.
registry_expected <- function() {
  cuts <- list(
    c(0, 5, 25, 50, 65, Inf),
    c(0, 1, 5, 10, 15, 20, 30, 40, 50, 60, Inf),
    c(seq(0, 85, 5), Inf),
    c(0, 1, 5, 15, 25, 35, 45, 55, 65, 75, 85, Inf),
    c(0, 1, 5, 15, 25, 40, 65, Inf),
    c(0, 1, 5, 10, 20, 40, 60, Inf),
    c(0, 5, 11, 14, 19, 24, 30, 40, 50, 60, 70, Inf),
    c(0, 5, 12, 18, 20, 30, 40, 50, 60, 70, Inf),
    c(0, 1, seq(5, 85, 5), Inf),
    c(0, 1, 5, 18, 50, 65, Inf),
    c(0, 1, 3, 6, 12, 24, 36, 72, 132, 192, 252),
    c(0, 6, 12, 48, 108, 168, 228, 372, 612, 852, Inf),
    c(0, 7, 28, 365, 365 * seq(5, 100, 5), Inf),
    c(seq(0, 100, 5), Inf))
  labels <- list(
    "0\u20134;5\u201324;25\u201349;50\u201364;65+",
    "Under 1;1\u20134;5\u20139;10\u201314;15\u201319;20\u201329;30\u201339;40\u201349;50\u201359;60+",
    "0\u20134;5\u20139;10\u201314;15\u201319;20\u201324;25\u201329;30\u201334;35\u201339;40\u201344;45\u201349;50\u201354;55\u201359;60\u201364;65\u201369;70\u201374;75\u201379;80\u201384;85+",
    "Under 1;1\u20134;5\u201314;15\u201324;25\u201334;35\u201344;45\u201354;55\u201364;65\u201374;75\u201384;85+",
    "Under 1;1\u20134;5\u201314;15\u201324;25\u201339;40\u201364;65+",
    "Under 1;1\u20134;5\u20139;10\u201319;20\u201339;40\u201359;60+",
    "0\u20134;5\u201310;11\u201313;14\u201318;19\u201323;24\u201329;30\u201339;40\u201349;50\u201359;60\u201369;70+",
    "0\u20134;5\u201311;12\u201317;18\u201319;20\u201329;30\u201339;40\u201349;50\u201359;60\u201369;70+",
    "Under 1;1\u20134;5\u20139;10\u201314;15\u201319;20\u201324;25\u201329;30\u201334;35\u201339;40\u201344;45\u201349;50\u201354;55\u201359;60\u201364;65\u201369;70\u201374;75\u201379;80\u201384;85+",
    "Under 1;1\u20134;5\u201317;18\u201349;50\u201364;65+",
    "Birth to <1 month;1 to <3 months;3 to <6 months;6 to <12 months;1 to <2 years;2 to <3 years;3 to <6 years;6 to <11 years;11 to <16 years;16 to <21 years",
    "Birth to <6 months;6 to <12 months;1–3 years;4–8 years;9–13 years;14–18 years;19–30 years;31–50 years;51–70 years;71+ years",
    paste(c("0–6 days", "7–27 days", "28–364 days", "1–4 years",
      paste0(seq(5, 95, 5), "–", seq(9, 99, 5), " years"), "100+ years"), collapse = ";"),
    paste(c(paste0(seq(0, 95, 5), "–", seq(4, 99, 5)), "100+"), collapse = ";"))
  list(
    ids = c("cdc_ilinet_2025", "tx_dshs_reportable_disease_2022",
      "cdc_wonder_population_5yr_county_v2024", "cdc_wonder_population_10yr_state_v2024",
      "cdc_nndss_annual_2016_2022", "agecraft_broad_age_60plus_v1",
      "agecraft_educational_stage_v1", "agecraft_covid_v1",
      "cdc_wonder_population_5yr_state_v2024", "cdc_nssp_respnet_2026",
      "epa_childhood_exposure_2005", "national_academies_dri_2019",
      "diaz_health_data_2021", "who_world_standard_2001"),
    names = c("CDC ILINet Age Groups", "Texas Reportable Disease Age Groups",
      "CDC WONDER County Population (5-Year)", "CDC WONDER State Population (10-Year)",
      "CDC NNDSS Annual Age Groups", "Broad Age Groups (60+)",
      "Educational Stage Age Groups", "COVID-19 Age Groups",
      "CDC WONDER State Population (5-Year)", "CDC Respiratory Surveillance Age Groups",
      "EPA Childhood Exposure Age Groups", "National Academies DRI Life-Stage Age Groups",
      "Diaz et al. Standardised Health Data Age Groups",
      "WHO World Standard Population Age Groups (2001)"),
    units = c(rep("year", 10), "month", "month", "day", "year"),
    cuts = cuts, labels = lapply(labels, strsplit, split = ";", fixed = TRUE) |>
      lapply(`[[`, 1L))
}

test_that("the catalog has exactly fourteen independent, explicitly named definitions", {
  expected <- registry_expected()
  listing <- list_age_schemes()
  expect_identical(listing$id, expected$ids)
  expect_identical(listing$name, expected$names)
  expect_false(anyDuplicated(listing$id) > 0L)
  expect_true(all(nzchar(listing$description)))
  expect_true(all(listing$description != listing$name))
  expect_identical(listing$unit, expected$units)
  expect_identical(listing$allow_overlap, rep(FALSE, 14))
  expect_identical(listing$complete, rep(TRUE, 14))
  expect_identical(listing$source_type,
    c(rep("external", 5), rep("package_defined", 3), rep("external", 6)))
  expect_identical(listing$verified, listing$source_type == "external")
  expect_false(any(c("preset", "type", "covered") %in% names(listing)))
  for (i in seq_along(expected$ids)) {
    s <- get_age_scheme(expected$ids[i])
    g <- scheme_intervals(s)
    expect_identical(s$id, expected$ids[i])
    expect_identical(s$name, expected$names[i])
    expect_identical(ivs::iv_start(g), head(expected$cuts[[i]], -1L))
    expect_identical(ivs::iv_end(g), tail(expected$cuts[[i]], -1L))
    expect_identical(names(g), expected$labels[[i]])
    expect_identical(get_unit(g), expected$units[i])
    expect_identical(units(g), units(s))
    expect_identical(s$domain, range(expected$cuts[[i]]))
    expect_false(s$allow_overlap)
    expect_true(s$complete)
    out <- summary(s)
    expect_true(out$complete)
    expect_false(out$domain_inferred)
    expect_false(out$overlaps)
    expect_length(out$gaps, 0)
    expect_false(has_overlaps(s))
    expect_invisible(validate_age_scheme(s))
  }
})

test_that("every boundary is lower inclusive, including adjacent floating ages", {
  expected <- registry_expected()
  for (i in seq_along(expected$ids)) {
    s <- get_age_scheme(expected$ids[i])
    starts <- head(expected$cuts[[i]], -1L)
    n <- length(starts)
    expect_identical(as.integer(categorize_age(age(starts, unit = expected$units[i]), by = s)), seq_len(n))
    # Previous representable doubles below positive integer boundaries.
    b <- starts[-1L]
    below <- b - 2^(ceiling(log2(b)) - 53)
    expect_true(all(below < b))
    expect_identical(as.integer(categorize_age(age(below, unit = expected$units[i]), by = s)), seq_len(n - 1L))
    x <- age(c(0, 0.5, 1, 4.999, tail(starts, 1L), 1e6, NA, NaN), unit = expected$units[i])
    actual <- suppressWarnings(categorize_age(x, by = s))
    oracle <- cut(as.numeric(x), expected$cuts[[i]], labels = expected$labels[[i]],
                  right = FALSE, ordered_result = TRUE)
    expect_identical(as.character(actual), as.character(oracle))
    expect_identical(levels(actual), expected$labels[[i]])
    matched <- categorize_age(age(starts, unit = expected$units[i]), by = s, output = "interval")
    expect_identical(ivs::iv_start(matched), starts)
    expect_identical(ivs::iv_end(matched), tail(expected$cuts[[i]], -1L))
    all <- classify_age_scheme(age(c(starts, NA), unit = expected$units[i]), s)
    expect_equal(nrow(all), n + 1L)
    expect_identical(all$status, c(rep("matched", n), "missing"))
    expect_error(categorize_age(1:3, by = s), "unit")
    for (bad in c(-1, Inf, -Inf)) {
      expect_error(categorize_age(age(bad), by = s))
      expect_warning(unmatched <- categorize_age(units::set_units(bad, expected$units[i], mode = "standard"), by = s),
                     "no matching category")
      expect_true(is.na(unmatched))
      expect_error(classify_age_scheme(units::set_units(bad, expected$units[i], mode = "standard"), s))
    }
  }
})

test_that("catalog metadata survives inspection, serialization and reconstruction", {
  listing <- list_age_schemes()
  fields <- c("name", "purpose", "organization", "source", "version", "verified")
  details <- c("description", "source_type", "jurisdiction", "programs",
    "source_locator", "source_publication_date", "effective_period",
    "verification_date", "discovery_method", "normalization", "source_status", "notes")
  for (i in seq_len(nrow(listing))) {
    s <- get_age_scheme(listing$id[i])
    for (field in fields) expect_identical(s[[field]], listing[[field]][i])
    expect_identical(s$reference, if (is.na(listing$reference[i])) NULL else listing$reference[i])
    for (field in details) {
      value <- listing[[field]][i]
      if (!is.na(value)) expect_match(s$notes, paste0(field, ": ", value), fixed = TRUE)
    }
    if (s$verified) {
      expect_identical(listing$verification_date[i],
        if (i <= 10L) "2026-12-14" else "2026-12-22")
      expect_match(s$reference, "^https://")
    } else {
      expect_identical(s$organization, "Agecraft")
      expect_identical(s$version, "1")
      expect_null(s$reference)
      expect_true(is.na(listing$verification_date[i]))
    }
    expect_identical(unserialize(serialize(s, NULL)), s)
    args <- unclass(s)[setdiff(names(s), c("complete", "derived_from"))]
    rebuilt <- do.call(age_scheme, args)
    expect_identical(rebuilt, s)
    table <- as.data.frame(s)
    metadata <- attr(table, "scheme_metadata")
    expect_identical(metadata$notes, s$notes)
    expect_identical(summary(s)$notes, s$notes)
    expect_s3_class(utils::toBibtex(s), "Bibtex")
    edited <- s; names(edited$intervals)[1] <- "Local category"
    expect_false(edited$verified)
    expect_identical(edited$derived_from$id, s$id)
    expect_identical(get_age_scheme(s$id), s)
  }
  expect_match(get_age_scheme("cdc_ilinet_2025")$version, "2025-2026")
  expect_match(get_age_scheme("cdc_wonder_population_5yr_state_v2024")$notes, "54 TO 59 YEARS")
  expect_match(get_age_scheme("cdc_nndss_annual_2016_2022")$notes, "2016-2023")
  expect_identical(get_age_scheme("cdc_nssp_respnet_2026")$version, "2026-01-16 release")
})

test_that("lookup accepts only current exact identifiers", {
  for (id in list("missing", "ILI", "legacy_ili", "CDC_ILINET_2025", NA_character_,
                   character(), c("cdc_ilinet_2025", "agecraft_covid_v1"), 1, NULL)) {
    expect_error(get_age_scheme(id), "Unknown scheme id")
  }
  # No obsolete datasets or migration utility are shipped.
  files <- utils::data(package = "agecraft")$results
  expect_false(any(files[, "Item"] %in% c("age_interval_presets", "age_group_presets", "age.groups")))
  expect_identical(system.file("tools", "migrate-age-groups.R", package = "agecraft"), "")
})


test_that("new source boundaries and limitations remain explicit", {
  epa <- get_age_scheme("epa_childhood_exposure_2005")
  expect_identical(epa$domain, c(0, 252))
  expect_true(epa$complete)
  expect_warning(out <- categorize_age(age(c(251.999, 252), "month"), by = epa),
                 "no matching category")
  expect_identical(as.integer(out), c(10L, NA_integer_))
  expect_warning(out <- classify_age_scheme(age(252, "month"), epa),
                 "no matching category")
  expect_identical(out$status, "unmatched")
  dri <- get_age_scheme("national_academies_dri_2019")
  expect_identical(as.integer(categorize_age(
    age(c(5.999, 6, 11.999, 12, 851.999, 852), "month"), by = dri)),
    c(1L, 2L, 2L, 3L, 9L, 10L))
  expect_match(dri$notes, "two six-month periods", fixed = TRUE)
  diaz <- get_age_scheme("diaz_health_data_2021")
  expect_length(scheme_intervals(diaz), 24)
  expect_identical(as.integer(categorize_age(
    age(c(6.999, 7, 27.999, 28, 364.999, 365, 36500), "day"), by = diaz)),
    c(1L, 2L, 2L, 3L, 3L, 4L, 24L))
  expect_match(diaz$notes, "not an adopted WHO", fixed = TRUE)
  expect_match(diaz$notes, "365-day year approximation", fixed = TRUE)
  who <- get_age_scheme("who_world_standard_2001")
  expect_length(scheme_intervals(who), 21)
  expect_identical(as.integer(categorize_age(age(c(85, 90, 95, 100)), by = who)),
                   18:21)
  expect_match(who$notes, "weights are not included", fixed = TRUE)
})
