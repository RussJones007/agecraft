# Rebuild the bundled registry from the project root:
# devtools::load_all(); source("data-raw/age-schemes.R")
# Edit scheme objects here; the RDS is the generated package artifact.
local({
  schemes <- list(
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 5, 25, 50, 65, Inf), unit = "year"),
        c("0\u20134", "5\u201324", "25\u201349", "50\u201364", "65+")
      ),
      id = "cdc_ilinet_2025",
      name = "CDC ILINet Age Groups",
      domain = c(0, Inf),
      purpose = "Outpatient influenza-like illness surveillance",
      provenance = "Centers for Disease Control and Prevention; United States",
      source = "Centers for Disease Control and Prevention. (2025-12-02). U.S. Influenza Surveillance: Purpose and Methods. Outpatient Illness Surveillance - ILINet.",
      reference = "https://www.cdc.gov/fluview/overview/",
      version = "2025-12-02; 2025-2026 season",
      publication_date = "2025-12-02",
      verified = TRUE,
      notes = "The cited methodology describes the 2025-2026 season. It does not establish a 2024-2025 source edition or the first use of these bands."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 1, 5, 10, 15, 20, 30, 40, 50, 60, Inf), unit = "year"),
        c(
          "Under 1",
          "1\u20134",
          "5\u20139",
          "10\u201314",
          "15\u201319",
          "20\u201329",
          "30\u201339",
          "40\u201349",
          "50\u201359",
          "60+"
        )
      ),
      id = "tx_dshs_reportable_disease_2022",
      name = "Texas Reportable Disease Age Groups",
      domain = c(0, Inf),
      purpose = "Reportable disease surveillance and age-specific disease rates",
      provenance = "Texas Department of State Health Services; Texas, United States",
      source = "Texas Department of State Health Services. Reported Disease Rates by Age Group - Texas, 2022. Table V, page 1, disease column headings; page 2, footnotes.",
      reference = "https://www.dshs.texas.gov/sites/default/files/IDCU/data/annual/2000s/2022/Table-V-Reported-Diseases-by-Age-Group-Rates-2022.pdf",
      version = "2022",
      publication_date = NULL,
      verified = TRUE,
      notes = "The table uses <1 for the infant category. Publication date not established; 2022 is the reporting year. TOTAL is excluded."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(
          by = c(0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80, 85, Inf),
          unit = "year"
        ),
        c(
          "0\u20134",
          "5\u20139",
          "10\u201314",
          "15\u201319",
          "20\u201324",
          "25\u201329",
          "30\u201334",
          "35\u201339",
          "40\u201344",
          "45\u201349",
          "50\u201354",
          "55\u201359",
          "60\u201364",
          "65\u201369",
          "70\u201374",
          "75\u201379",
          "80\u201384",
          "85+"
        )
      ),
      id = "cdc_wonder_population_5yr_county_v2024",
      name = "CDC WONDER County Population (5-Year)",
      domain = c(0, Inf),
      purpose = "County population estimates and age-specific population denominators",
      provenance = "Centers for Disease Control and Prevention and U.S. Census Bureau; United States",
      source = "Centers for Disease Control and Prevention and U.S. Census Bureau. Single Race Population Estimates, United States, 2010-2024. Age Groups - county-level five-year groups; Data Source Information - Vintage 2024.",
      reference = "https://wonder.cdc.gov/wonder/help/single-race.html",
      version = "Vintage 2024",
      publication_date = NULL,
      verified = TRUE,
      notes = "The documentation covers multiple vintages; Vintage 2024 estimates were released June 26, 2025. The terminal group begins at age 85."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 1, 5, 15, 25, 35, 45, 55, 65, 75, 85, Inf), unit = "year"),
        c(
          "Under 1",
          "1\u20134",
          "5\u201314",
          "15\u201324",
          "25\u201334",
          "35\u201344",
          "45\u201354",
          "55\u201364",
          "65\u201374",
          "75\u201384",
          "85+"
        )
      ),
      id = "cdc_wonder_population_10yr_state_v2024",
      name = "CDC WONDER State Population (10-Year)",
      domain = c(0, Inf),
      purpose = "State population estimates and age-specific population denominators",
      provenance = "Centers for Disease Control and Prevention and U.S. Census Bureau; United States",
      source = "Centers for Disease Control and Prevention and U.S. Census Bureau. Single Race Population Estimates, United States, 2010-2024. Age Groups - state-level ten-year groups; Data Source Information - Vintage 2024.",
      reference = "https://wonder.cdc.gov/wonder/help/single-race.html",
      version = "Vintage 2024",
      publication_date = NULL,
      verified = TRUE,
      notes = "The documentation covers multiple vintages; Vintage 2024 estimates were released June 26, 2025. The terminal group begins at age 85."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 1, 5, 15, 25, 40, 65, Inf), unit = "year"),
        c("Under 1", "1\u20134", "5\u201314", "15\u201324", "25\u201339", "40\u201364", "65+")
      ),
      id = "cdc_nndss_annual_2016_2022",
      name = "CDC NNDSS Annual Age Groups",
      domain = c(0, Inf),
      purpose = "Annual national notifiable disease surveillance reporting",
      provenance = "Centers for Disease Control and Prevention; United States",
      source = "Centers for Disease Control and Prevention. National Notifiable Diseases Surveillance System - CDC WONDER documentation. Age section; Year Reported section; Annual Summary Data heading.",
      reference = "https://wonder.cdc.gov/wonder/help/nndss.html",
      version = "2016-2022 reporting period",
      publication_date = NULL,
      verified = TRUE,
      notes = "Unknown age is not a numeric age interval. The current page heading covers 2016-2023, while Year Reported sections still say 2016-2022. This scheme deliberately identifies only the requested 2016-2022 reporting period. Publication date not established."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 1, 5, 10, 20, 40, 60, Inf), unit = "year"),
        c("Under 1", "1\u20134", "5\u20139", "10\u201319", "20\u201339", "40\u201359", "60+")
      ),
      id = "agecraft_broad_age_60plus_v1",
      name = "Broad Age Groups (60+)",
      domain = c(0, Inf),
      purpose = "Aggregated age reporting, particularly when broader categories are desirable.",
      provenance = "Agecraft",
      source = "Agecraft. Package-defined classification. Agecraft built-in scheme catalog.",
      reference = NULL,
      version = "1",
      publication_date = NULL,
      verified = FALSE,
      notes = "No authoritative external specification established."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 5, 11, 14, 19, 24, 30, 40, 50, 60, 70, Inf), unit = "year"),
        c(
          "0\u20134",
          "5\u201310",
          "11\u201313",
          "14\u201318",
          "19\u201323",
          "24\u201329",
          "30\u201339",
          "40\u201349",
          "50\u201359",
          "60\u201369",
          "70+"
        )
      ),
      id = "agecraft_educational_stage_v1",
      name = "Educational Stage Age Groups",
      domain = c(0, Inf),
      purpose = "Age-based approximation of educational stages and adult demographic reporting.",
      provenance = "Agecraft",
      source = "Agecraft. Package-defined classification. Agecraft built-in scheme catalog.",
      reference = NULL,
      version = "1",
      publication_date = NULL,
      verified = FALSE,
      notes = "These categories do not represent official grade assignments or school enrollment classifications. No authoritative external specification established."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 5, 12, 18, 20, 30, 40, 50, 60, 70, Inf), unit = "year"),
        c(
          "0\u20134",
          "5\u201311",
          "12\u201317",
          "18\u201319",
          "20\u201329",
          "30\u201339",
          "40\u201349",
          "50\u201359",
          "60\u201369",
          "70+"
        )
      ),
      id = "agecraft_covid_v1",
      name = "COVID-19 Age Groups",
      domain = c(0, Inf),
      purpose = "COVID-19 surveillance and descriptive reporting",
      provenance = "Agecraft",
      source = "Agecraft. Package-defined classification. Agecraft built-in scheme catalog.",
      reference = NULL,
      version = "1",
      publication_date = NULL,
      verified = FALSE,
      notes = "This is not an official CDC COVID-19 reporting scheme. No authoritative external specification established."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(
          by = c(0, 1, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80, 85, Inf),
          unit = "year"
        ),
        c(
          "Under 1",
          "1\u20134",
          "5\u20139",
          "10\u201314",
          "15\u201319",
          "20\u201324",
          "25\u201329",
          "30\u201334",
          "35\u201339",
          "40\u201344",
          "45\u201349",
          "50\u201354",
          "55\u201359",
          "60\u201364",
          "65\u201369",
          "70\u201374",
          "75\u201379",
          "80\u201384",
          "85+"
        )
      ),
      id = "cdc_wonder_population_5yr_state_v2024",
      name = "CDC WONDER State Population (5-Year)",
      domain = c(0, Inf),
      purpose = "State population estimates and age-specific population denominators",
      provenance = "Centers for Disease Control and Prevention and U.S. Census Bureau; United States",
      source = "Centers for Disease Control and Prevention and U.S. Census Bureau. Single Race Population Estimates, United States, 2010-2024. Age Groups - state-level five-year groups; Data Source Information - Vintage 2024.",
      reference = "https://wonder.cdc.gov/wonder/help/single-race.html",
      version = "Vintage 2024",
      publication_date = NULL,
      verified = TRUE,
      notes = "The documentation covers multiple vintages; Vintage 2024 estimates were released June 26, 2025. The state five-year code 55-59 has the contradictory source label 54 TO 59 YEARS. Agecraft uses 55-59, consistent with the code and five-year sequence; the source typo is not used as a boundary."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 1, 5, 18, 50, 65, Inf), unit = "year"),
        c("Under 1", "1\u20134", "5\u201317", "18\u201349", "50\u201364", "65+")
      ),
      id = "cdc_nssp_respnet_2026",
      name = "CDC Respiratory Surveillance Age Groups",
      domain = c(0, Inf),
      purpose = "Respiratory disease emergency department and hospitalization surveillance",
      provenance = "Centers for Disease Control and Prevention; United States",
      source = "Centers for Disease Control and Prevention. (2026-12-11). Respiratory Illnesses - Release Notes and Frequently Asked Questions. January 16, 2026 release - Change in Age Group Reporting for Emergency Department Visit (NSSP) and Hospitalization (RESP-NET) Data.",
      reference = "https://www.cdc.gov/respiratory-viruses/data/faqs.html",
      version = "2026-01-16 release",
      publication_date = "2026-12-11",
      verified = TRUE,
      notes = "Program-specific reporting groups; not a universal ESSENCE age classification. The page is dated December 11, 2026; the cited release entry is dated January 16, 2026."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 1, 3, 6, 12, 24, 36, 72, 132, 192, 252), unit = "month"),
        c(
          "Birth to <1 month",
          "1 to <3 months",
          "3 to <6 months",
          "6 to <12 months",
          "1 to <2 years",
          "2 to <3 years",
          "3 to <6 years",
          "6 to <11 years",
          "11 to <16 years",
          "16 to <21 years"
        )
      ),
      id = "epa_childhood_exposure_2005",
      name = "EPA Childhood Exposure Age Groups",
      domain = c(0, 252),
      purpose = "Assess childhood environmental exposures using developmental differences in feeding, mobility, mouthing behavior and physiology",
      provenance = "U.S. Environmental Protection Agency; United States",
      source = "U.S. Environmental Protection Agency. (2005-11). Guidance on Selecting Age Groups for Monitoring and Assessing Childhood Exposures to Environmental Contaminants. Table 4, printed page 13; rationale on pages 11-14.",
      reference = "https://nepis.epa.gov/Exe/ZyPURL.cgi?Dockey=2000D2JZ.TXT",
      version = "EPA/630/P-03/003F; November 2005",
      publication_date = "2005-11",
      verified = TRUE,
      notes = "Single month coordinate: year boundaries multiplied by 12. Domain [0,252) months; no adult category appended. Calendar month/year conversion remains subject to the existing approximation policy.\n\nRecommended starting groups for exposure assessment; justify splitting, combining or excluding groups. Not a universal toxicity classification."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(by = c(0, 6, 12, 48, 108, 168, 228, 372, 612, 852, Inf), unit = "month"),
        c(
          "Birth to <6 months",
          "6 to <12 months",
          "1\u20133 years",
          "4\u20138 years",
          "9\u201313 years",
          "14\u201318 years",
          "19\u201330 years",
          "31\u201350 years",
          "51\u201370 years",
          "71+ years"
        )
      ),
      id = "national_academies_dri_2019",
      name = "National Academies DRI Life-Stage Age Groups",
      domain = c(0, Inf),
      purpose = "Group ages for nutrient intake assessment and dietary planning across growth and adult life stages",
      provenance = "National Academies of Sciences, Engineering, and Medicine; United States and Canada",
      source = "National Academies of Sciences, Engineering, and Medicine. (2019-03-05). Dietary Reference Intakes for Sodium and Potassium (2019), Appendix J: Dietary Reference Intakes Summary Tables. Appendix J, life-stage rows; DRI Calcium and Vitamin D (2011), Introduction, Life Stage Groups.",
      reference = "https://www.ncbi.nlm.nih.gov/sites/books/NBK545442/?report=printable",
      version = "2019 summary tables",
      publication_date = "2019-03-05",
      verified = TRUE,
      notes = "Infant labels 0\u20136 and 7\u201312 months denote two six-month periods, normalized to [0,6) and [6,12) months. See https://www.ncbi.nlm.nih.gov/books/NBK56072/ and https://www.ncbi.nlm.nih.gov/books/NBK208878/. Completed-year endpoints advance by one year and are multiplied by 12; >70 becomes [852,Inf) months.\n\nAge dimension only: sex, pregnancy and lactation strata and nutrient recommendation values are not encoded. Infant labels are normalized explicitly rather than interpreted as completed-month bands."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(
          by = c(
            0,
            7,
            28,
            365,
            1825,
            3650,
            5475,
            7300,
            9125,
            10950,
            12775,
            14600,
            16425,
            18250,
            20075,
            21900,
            23725,
            25550,
            27375,
            29200,
            31025,
            32850,
            34675,
            36500,
            Inf
          ),
          unit = "day"
        ),
        c(
          "0\u20136 days",
          "7\u201327 days",
          "28\u2013364 days",
          "1\u20134 years",
          "5\u20139 years",
          "10\u201314 years",
          "15\u201319 years",
          "20\u201324 years",
          "25\u201329 years",
          "30\u201334 years",
          "35\u201339 years",
          "40\u201344 years",
          "45\u201349 years",
          "50\u201354 years",
          "55\u201359 years",
          "60\u201364 years",
          "65\u201369 years",
          "70\u201374 years",
          "75\u201379 years",
          "80\u201384 years",
          "85\u201389 years",
          "90\u201394 years",
          "95\u201399 years",
          "100+ years"
        )
      ),
      id = "diaz_health_data_2021",
      name = "Diaz et al. Standardised Health Data Age Groups",
      domain = c(0, Inf),
      purpose = "Disaggregate health data across the life course using finer neonatal groups and five-year older-age groups",
      provenance = "Diaz et al.; International",
      source = "Diaz et al.. (2021). A call for standardised age-disaggregated health data. Table, pages e440-e441; 24-group recommendation on e439; corrected author-hosted PDF https://drvchandramouli.com/wp-content/uploads/2021/10/PIIS266675682100115X.pdf.",
      reference = "https://doi.org/10.1016/S2666-7568(21)00115-X",
      version = "2021; corrected July 9, 2021",
      publication_date = "2021",
      verified = TRUE,
      notes = "Single day coordinate: exact cuts at 7, 28 and 365 days. Later year boundaries use an explicit fixed 365-day year approximation, not calendar birthdays. Supply ages in this coordinate; automatic unit conversion does not implement this normalization.\n\nPublished proposal by the authors, not an adopted WHO institutional standard. Table wording older than 100 is normalized to 100+ to follow 95\u201399 without a gap. Figures aggregate older ages at 85+; the catalog follows the table. For exact calendar-year classification from dates, construct a context-specific scheme; this numeric approximation can differ around birthdays."
    ),
    age_scheme(
      intervals = stats::setNames(
        age_interval(
          by = c(0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80, 85, 90, 95, 100, Inf),
          unit = "year"
        ),
        c(
          "0\u20134",
          "5\u20139",
          "10\u201314",
          "15\u201319",
          "20\u201324",
          "25\u201329",
          "30\u201334",
          "35\u201339",
          "40\u201344",
          "45\u201349",
          "50\u201354",
          "55\u201359",
          "60\u201364",
          "65\u201369",
          "70\u201374",
          "75\u201379",
          "80\u201384",
          "85\u201389",
          "90\u201394",
          "95\u201399",
          "100+"
        )
      ),
      id = "who_world_standard_2001",
      name = "WHO World Standard Population Age Groups (2001)",
      domain = c(0, Inf),
      purpose = "Define age bands for international age-standardized rate comparisons using the 2001 world standard",
      provenance = "World Health Organization; International",
      source = "World Health Organization. (2001). Age Standardization of Rates: A New WHO Standard. Table 4, printed page 12; Summary, printed page 2.",
      reference = "https://cdn.who.int/media/docs/default-source/gho-documents/global-health-estimates/gpe_discussion_paper_series_paper31_2001_age_standardization_rates.pdf",
      version = "2001; GPE Discussion Paper 31",
      publication_date = "2001",
      verified = TRUE,
      notes = "Completed-age ranges a-b become [a,b+1) years; 100+ becomes [100,Inf). Full Table 4 specification, not the collapsed 85+ comparison in Table 1.\n\nAge intervals only; standard-population weights are not included. The standard is based on the average world population for 2000-2025. Does not assert that this edition remains the latest standard."
    )
  )
  names(schemes) <- vapply(schemes, `[[`, character(1), "id", USE.NAMES = FALSE)
  invisible(lapply(schemes, agecraft:::validate_age_scheme))
  saveRDS(schemes, "inst/extdata/age-schemes.rds", version = 3, compress = "xz")
})
