# Built-in age scheme catalog

Use the fourteen schemes below to choose a classification for the reporting
purpose. All are nonoverlapping and complete within their declared domain.
EPA covers birth to less than 21 years; the others cover nonnegative ages.
Coordinates are years, months or days: inspect `unit` and scheme notes before
classifying observations. A completed-year category a–b becomes `[a, b+1)` years.
Unknown age is missing information, not a numeric interval.

EPA and DRI use month coordinates to retain infant boundaries. The Diaz et al.
proposal uses day coordinates with exact neonatal cuts and an explicit 365-day
year approximation for later ages. This approximation is not calendar birthday
classification and is not the conversion used by the units package. Supply ages
in the documented coordinate; use a context-specific definition when exact
calendar boundaries are required.

```r
catalog <- list_age_schemes()
catalog[c("id", "name", "provenance")]
chosen <- get_age_scheme("tx_dshs_reportable_disease_2022")
as.data.frame(chosen)
chosen$notes
```

The bundled registry is a named list of scheme objects stored at
`system.file("extdata", "age-schemes.rds", package = "agecraft")`. Each scheme
contains its citation, provenance, edition, publication date where known,
verification attestation and explanatory notes. `list_age_schemes()` derives
its table from these objects; `age_schemes()` returns the list for direct use.

```r
schemes <- age_schemes()
schemes$epa_childhood_exposure_2005
```

To share a registry, save the complete named list with `saveRDS()` and set
`options(agecraft.schemes_file = "/shared/path/age-schemes.rds")`.
The file supplies all schemes. Calls read it afresh; an assigned local list is
a snapshot. Set the option to NULL to use the bundled registry.

### Authoritative external classifications

**CDC ILINet Age Groups** (`cdc_ilinet_2025`)

Age groups used by the U.S. Outpatient Influenza-like Illness Surveillance Network. Purpose: Outpatient influenza-like illness surveillance.

Categories: 0–4; 5–24; 25–49; 50–64; 65+.

Source: [U.S. Influenza Surveillance: Purpose and Methods](https://www.cdc.gov/fluview/overview/), 2025-12-02; 2025-2026 season. Locator: Outpatient Illness Surveillance - ILINet. Effective scope: 2025-2026 season.

The cited methodology describes the 2025-2026 season. It does not establish a 2024-2025 source edition or the first use of these bands.

**Texas Reportable Disease Age Groups** (`tx_dshs_reportable_disease_2022`)

Age groups used by Texas DSHS to report age-specific rates of reportable diseases. Purpose: Reportable disease surveillance and age-specific disease rates.

Categories: Under 1; 1–4; 5–9; 10–14; 15–19; 20–29; 30–39; 40–49; 50–59; 60+.

Source: [Reported Disease Rates by Age Group - Texas, 2022](https://www.dshs.texas.gov/sites/default/files/IDCU/data/annual/2000s/2022/Table-V-Reported-Diseases-by-Age-Group-Rates-2022.pdf), 2022. Locator: Table V, page 1, disease column headings; page 2, footnotes. Effective scope: 2022 reporting year.

The table uses <1 for the infant category. Publication date not established; 2022 is the reporting year. TOTAL is excluded.

**CDC WONDER County Population (5-Year)** (`cdc_wonder_population_5yr_county_v2024`)

Five-year age groups used in CDC WONDER county population estimates, with an open-ended category beginning at age 85. Purpose: County population estimates and age-specific population denominators.

Categories: 0–4; 5–9; 10–14; 15–19; 20–24; 25–29; 30–34; 35–39; 40–44; 45–49; 50–54; 55–59; 60–64; 65–69; 70–74; 75–79; 80–84; 85+.

Source: [Single Race Population Estimates, United States, 2010-2024](https://wonder.cdc.gov/wonder/help/single-race.html), Vintage 2024. Locator: Age Groups - county-level five-year groups; Data Source Information - Vintage 2024. Effective scope: 2020-2024 estimates (Vintage 2024).

The documentation covers multiple vintages; Vintage 2024 estimates were released June 26, 2025. The terminal group begins at age 85.

**CDC WONDER State Population (10-Year)** (`cdc_wonder_population_10yr_state_v2024`)

Ten-year age groups used in CDC WONDER state population estimates, with separate infant and early childhood categories. Purpose: State population estimates and age-specific population denominators.

Categories: Under 1; 1–4; 5–14; 15–24; 25–34; 35–44; 45–54; 55–64; 65–74; 75–84; 85+.

Source: [Single Race Population Estimates, United States, 2010-2024](https://wonder.cdc.gov/wonder/help/single-race.html), Vintage 2024. Locator: Age Groups - state-level ten-year groups; Data Source Information - Vintage 2024. Effective scope: 2020-2024 estimates (Vintage 2024).

The documentation covers multiple vintages; Vintage 2024 estimates were released June 26, 2025. The terminal group begins at age 85.

**CDC NNDSS Annual Age Groups** (`cdc_nndss_annual_2016_2022`)

Age groups used in annual reporting of nationally notifiable diseases. Purpose: Annual national notifiable disease surveillance reporting.

Categories: Under 1; 1–4; 5–14; 15–24; 25–39; 40–64; 65+.

Source: [National Notifiable Diseases Surveillance System - CDC WONDER documentation](https://wonder.cdc.gov/wonder/help/nndss.html), 2016-2022 reporting period. Locator: Age section; Year Reported section; Annual Summary Data heading. Effective scope: 2016-2022 reporting years.

Unknown age is not a numeric age interval. The current page heading covers 2016-2023, while Year Reported sections still say 2016-2022. This scheme deliberately identifies only the requested 2016-2022 reporting period. Publication date not established.

**CDC WONDER State Population (5-Year)** (`cdc_wonder_population_5yr_state_v2024`)

Five-year age groups used in CDC WONDER state population estimates, including a separate infant category. Purpose: State population estimates and age-specific population denominators.

Categories: Under 1; 1–4; 5–9; 10–14; 15–19; 20–24; 25–29; 30–34; 35–39; 40–44; 45–49; 50–54; 55–59; 60–64; 65–69; 70–74; 75–79; 80–84; 85+.

Source: [Single Race Population Estimates, United States, 2010-2024](https://wonder.cdc.gov/wonder/help/single-race.html), Vintage 2024. Locator: Age Groups - state-level five-year groups; Data Source Information - Vintage 2024. Effective scope: 2020-2024 estimates (Vintage 2024).

The documentation covers multiple vintages; Vintage 2024 estimates were released June 26, 2025. The state five-year code 55-59 has the contradictory source label 54 TO 59 YEARS. Agecraft uses 55-59, consistent with the code and five-year sequence; the source typo is not used as a boundary.

**CDC Respiratory Surveillance Age Groups** (`cdc_nssp_respnet_2026`)

Standardized age groups used in CDC respiratory disease emergency department and hospitalization surveillance. Purpose: Respiratory disease emergency department and hospitalization surveillance.

Categories: Under 1; 1–4; 5–17; 18–49; 50–64; 65+.

Source: [Respiratory Illnesses - Release Notes and Frequently Asked Questions](https://www.cdc.gov/respiratory-viruses/data/faqs.html), 2026-01-16 release. Locator: January 16, 2026 release - Change in Age Group Reporting for Emergency Department Visit (NSSP) and Hospitalization (RESP-NET) Data. Effective scope: Effective January 16, 2026.

Program-specific reporting groups; not a universal ESSENCE age classification. The page is dated December 11, 2026; the cited release entry is dated January 16, 2026.

### Additional published classifications

**EPA Childhood Exposure Age Groups** (`epa_childhood_exposure_2005`)

Purpose: Assess childhood environmental exposures using developmental differences in feeding, mobility, mouthing behavior and physiology.

Categories: Birth to <1 month; 1 to <3 months; 3 to <6 months; 6 to <12 months; 1 to <2 years; 2 to <3 years; 3 to <6 years; 6 to <11 years; 11 to <16 years; 16 to <21 years.

Coordinate unit: `month`. Normalization: Single month coordinate: year boundaries multiplied by 12. Domain [0,252) months; no adult category appended. Calendar month/year conversion remains subject to the existing approximation policy.

Source: [Guidance on Selecting Age Groups for Monitoring and Assessing Childhood Exposures to Environmental Contaminants](https://nepis.epa.gov/Exe/ZyPURL.cgi?Dockey=2000D2JZ.TXT), EPA/630/P-03/003F; November 2005. Locator: Table 4, printed page 13; rationale on pages 11-14.

Recommended starting groups for exposure assessment; justify splitting, combining or excluding groups. Not a universal toxicity classification.

**National Academies DRI Life-Stage Age Groups** (`national_academies_dri_2019`)

Purpose: Group ages for nutrient intake assessment and dietary planning across growth and adult life stages.

Categories: Birth to <6 months; 6 to <12 months; 1–3 years; 4–8 years; 9–13 years; 14–18 years; 19–30 years; 31–50 years; 51–70 years; 71+ years.

Coordinate unit: `month`. Normalization: Infant labels 0–6 and 7–12 months denote two six-month periods, normalized to [0,6) and [6,12) months. See https://www.ncbi.nlm.nih.gov/books/NBK56072/ and https://www.ncbi.nlm.nih.gov/books/NBK208878/. Completed-year endpoints advance by one year and are multiplied by 12; >70 becomes [852,Inf) months.

Source: [Dietary Reference Intakes for Sodium and Potassium (2019), Appendix J: Dietary Reference Intakes Summary Tables](https://www.ncbi.nlm.nih.gov/sites/books/NBK545442/?report=printable), 2019 summary tables. Locator: Appendix J, life-stage rows; DRI Calcium and Vitamin D (2011), Introduction, Life Stage Groups.

Age dimension only: sex, pregnancy and lactation strata and nutrient recommendation values are not encoded. Infant labels are normalized explicitly rather than interpreted as completed-month bands.

**Diaz et al. Standardised Health Data Age Groups** (`diaz_health_data_2021`)

Purpose: Disaggregate health data across the life course using finer neonatal groups and five-year older-age groups.

Categories: 0–6 days; 7–27 days; 28–364 days; 1–4 years; 5–9 years; 10–14 years; 15–19 years; 20–24 years; 25–29 years; 30–34 years; 35–39 years; 40–44 years; 45–49 years; 50–54 years; 55–59 years; 60–64 years; 65–69 years; 70–74 years; 75–79 years; 80–84 years; 85–89 years; 90–94 years; 95–99 years; 100+ years.

Coordinate unit: `day`. Normalization: Single day coordinate: exact cuts at 7, 28 and 365 days. Later year boundaries use an explicit fixed 365-day year approximation, not calendar birthdays. Supply ages in this coordinate; automatic unit conversion does not implement this normalization.

Source: [A call for standardised age-disaggregated health data](https://doi.org/10.1016/S2666-7568(21)00115-X), 2021; corrected July 9, 2021. Locator: Table, pages e440-e441; 24-group recommendation on e439; corrected author-hosted PDF https://drvchandramouli.com/wp-content/uploads/2021/10/PIIS266675682100115X.pdf.

Published proposal by the authors, not an adopted WHO institutional standard. Table wording older than 100 is normalized to 100+ to follow 95–99 without a gap. Figures aggregate older ages at 85+; the catalog follows the table. For exact calendar-year classification from dates, construct a context-specific scheme; this numeric approximation can differ around birthdays.

**WHO World Standard Population Age Groups (2001)** (`who_world_standard_2001`)

Purpose: Define age bands for international age-standardized rate comparisons using the 2001 world standard.

Categories: 0–4; 5–9; 10–14; 15–19; 20–24; 25–29; 30–34; 35–39; 40–44; 45–49; 50–54; 55–59; 60–64; 65–69; 70–74; 75–79; 80–84; 85–89; 90–94; 95–99; 100+.

Coordinate unit: `year`. Normalization: Completed-age ranges a-b become [a,b+1) years; 100+ becomes [100,Inf). Full Table 4 specification, not the collapsed 85+ comparison in Table 1.

Source: [Age Standardization of Rates: A New WHO Standard](https://cdn.who.int/media/docs/default-source/gho-documents/global-health-estimates/gpe_discussion_paper_series_paper31_2001_age_standardization_rates.pdf), 2001; GPE Discussion Paper 31. Locator: Table 4, printed page 12; Summary, printed page 2.

Age intervals only; standard-population weights are not included. The standard is based on the average world population for 2000-2025. Does not assert that this edition remains the latest standard.

### Agecraft-defined classifications

**Broad Age Groups (60+)** (`agecraft_broad_age_60plus_v1`)

Broad age categories with separate infant and early childhood groups and an open-ended category beginning at age 60. Purpose: Aggregated age reporting, particularly when broader categories are desirable.

Categories: Under 1; 1–4; 5–9; 10–19; 20–39; 40–59; 60+.

Provenance: Agecraft. Version: 1. External verification is not asserted.

No authoritative external specification established.

**Educational Stage Age Groups** (`agecraft_educational_stage_v1`)

Age categories approximating educational stages during childhood and young adulthood, followed by broader adult age groups. Purpose: Age-based approximation of educational stages and adult demographic reporting.

Categories: 0–4; 5–10; 11–13; 14–18; 19–23; 24–29; 30–39; 40–49; 50–59; 60–69; 70+.

Provenance: Agecraft. Version: 1. External verification is not asserted.

These categories do not represent official grade assignments or school enrollment classifications. No authoritative external specification established.

**COVID-19 Age Groups** (`agecraft_covid_v1`)

Age categories for COVID-19 reporting that distinguish pediatric age groups and broader adult age groups. Purpose: COVID-19 surveillance and descriptive reporting.

Categories: 0–4; 5–11; 12–17; 18–19; 20–29; 30–39; 40–49; 50–59; 60–69; 70+.

Provenance: Agecraft. Version: 1. External verification is not asserted.

This is not an official CDC COVID-19 reporting scheme. No authoritative external specification established.

### Construct regular bands for your analysis

Five-year, ten-year and other regular bands can be constructed through the
existing API. Choose the upper open-ended category explicitly:

```r
regular <- age_interval(by = 10, upper = 90, unit = "year")
names(regular) <- as.character(regular)
regular_scheme <- age_scheme(regular, "analysis_ten_year", "Analysis ten-year bands",
                             domain = c(0, Inf), purpose = "Population description")
summary(regular_scheme)
```

These are analytical choices, with no external source attribution.
