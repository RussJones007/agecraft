# Built-in age scheme catalog

Use the following catalog to choose the reporting context before comparing
age-specific outcomes. All ten definitions are complete, nonoverlapping
partitions over nonnegative ages in years. A completed-age category a–b becomes
`[a, b+1)`, Under 1 becomes `[0, 1)`, and n+ becomes `[n, Inf)`. Unknown age is
missing information, not a numeric interval. Display punctuation and infant
wording are normalized without changing boundaries.

```r
catalog <- list_age_schemes()
catalog[c("id", "name", "source_type")]
chosen <- get_age_scheme("tx_dshs_reportable_disease_2022")
as.data.frame(chosen)
chosen$notes
```

External definitions were checked on **December 14, 2026**. The date records
review of the cited source, not a guarantee of continuing use. The CSV installed
at `system.file("extdata", "age-schemes.csv", package = "agecraft")` records
locators, editions, discovery methods, normalization and unresolved source
limitations. The same context accompanies retrieved schemes in `notes`.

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

### Agecraft-defined classifications

**Broad Age Groups (60+)** (`agecraft_broad_age_60plus_v1`)

Broad age categories with separate infant and early childhood groups and an open-ended category beginning at age 60. Purpose: Aggregated age reporting, particularly when broader categories are desirable.

Categories: Under 1; 1–4; 5–9; 10–19; 20–39; 40–59; 60+.

Organization: Agecraft. Version: 1. External verification is not asserted.

No authoritative external specification established.

**Educational Stage Age Groups** (`agecraft_educational_stage_v1`)

Age categories approximating educational stages during childhood and young adulthood, followed by broader adult age groups. Purpose: Age-based approximation of educational stages and adult demographic reporting.

Categories: 0–4; 5–10; 11–13; 14–18; 19–23; 24–29; 30–39; 40–49; 50–59; 60–69; 70+.

Organization: Agecraft. Version: 1. External verification is not asserted.

These categories do not represent official grade assignments or school enrollment classifications. No authoritative external specification established.

**COVID-19 Age Groups** (`agecraft_covid_v1`)

Age categories for COVID-19 reporting that distinguish pediatric age groups and broader adult age groups. Purpose: COVID-19 surveillance and descriptive reporting.

Categories: 0–4; 5–11; 12–17; 18–19; 20–29; 30–39; 40–49; 50–59; 60–69; 70+.

Organization: Agecraft. Version: 1. External verification is not asserted.

This is not an official CDC COVID-19 reporting scheme. No authoritative external specification established.

### Construct regular bands for your analysis

Five-year, ten-year and other regular bands can be constructed through the
existing API. Choose the upper open-ended category explicitly:

```r
regular <- age_interval(breaks = c(seq(0, 90, 10), Inf), unit = "year")
names(regular) <- as.character(regular)
regular_scheme <- age_scheme(regular, "analysis_ten_year", "Analysis ten-year bands",
                             domain = c(0, Inf), purpose = "Population description")
summary(regular_scheme)
```

These are analytical choices, with no external source attribution.
