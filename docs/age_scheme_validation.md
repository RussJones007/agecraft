# Age scheme verification and validation

The [catalog](age_scheme_catalog.md) contains ten complete, nonoverlapping
partitions of `[0, Inf)` in years: seven authoritative external classifications
and three Agecraft-defined classifications. Exact identifiers, concise display
names and detailed descriptions are separate. The machine-readable inventory is
[age-schemes.csv](../inst/extdata/age-schemes.csv).

## Primary-source verification

Sources were independently examined on **December 14, 2026**, including the
Texas PDF table and its footnotes. Completed-age labels a–b are normalized to
`[a, b+1)`, infant labels to `[0, 1)`, and n+ to `[n, Inf)`. Unknown age and
TOTAL are excluded from numeric interval definitions.

| Primary resource | Verification result and scope |
| --- | --- |
| [CDC ILINet methodology](https://www.cdc.gov/fluview/overview/) | All five boundaries match. The cited page is dated December 2, 2025 and describes the 2025–2026 season; that edition is recorded. |
| [Texas DSHS Table V](https://www.dshs.texas.gov/sites/default/files/IDCU/data/annual/2000s/2022/Table-V-Reported-Diseases-by-Age-Group-Rates-2022.pdf) | All ten categories match the page-one headings. 2022 is the reporting year, not an established publication date. |
| [CDC WONDER population documentation](https://wonder.cdc.gov/wonder/help/single-race.html) | Supports the county five-year, state five-year and state ten-year classifications. Vintage 2024 covers 2020–2024 estimates. The state five-year code 55–59 has a contradictory 54–59 label; the catalog uses 55–59 and records the source typo. |
| [CDC NNDSS documentation](https://wonder.cdc.gov/wonder/help/nndss.html) | All seven numeric categories match. The heading covers 2016–2023 while some sections retain 2016–2022. The scheme deliberately identifies the specified 2016–2022 period and excludes unknown age. |
| [CDC respiratory release notes](https://www.cdc.gov/respiratory-viruses/data/faqs.html) | All six categories match the January 16, 2026 release for NSSP and RESP-NET. The page date, December 11, 2026, is recorded separately from the release and effective date. |

The three source discrepancies above were resolved with maintainer approval.
Source locators, discovery methods, verification dates, effective periods,
normalization and limitations are recorded in the catalog and retained in
retrieved schemes' existing `notes` property. Existing constructors, classes,
metadata fields and interval matching are used without a new scheme schema.

The broad 60+, educational-stage and COVID-19 schemes identify Agecraft as their
organization and version 1 as their edition. They make no external authority
claim and have `verified = FALSE`. Educational-stage bands do not specify grades
or enrollment; the COVID-19 bands are not an official CDC classification.

## Validation results

Validated with the integrated main branch at development version 0.1.0.9006.

- Full development tests: **6,694 passing assertions**, no failures or warnings.
- Installed tests during R CMD check: **6,694 passing assertions**, no failures
  or warnings.
- Both runs have one optional skip because `mudnester` is not installed.
- R CMD check through `devtools::check(document = FALSE)` with its standard
  `--as-cran --no-manual` options: **0 errors, 0 warnings, 3 notes**. Examples and
  all nine vignette rebuilds passed.
- Notes concern the existing top-level `experiments` directory, `purrr_eval`
  registration analysis, and compiler flag `-mno-omit-leaf-frame-pointer`.
- The final wording of the age-workflow vignette was also rendered separately.
- Roxygen documentation was regenerated and `git diff --check` passed.

Tests independently specify every identifier, name, cut point and category
label. They cover exact boundaries and the immediately preceding representable
double, fractional infant ages, open upper categories, missing and invalid
inputs, explicit units and domains, nonoverlap, completeness, metadata retention,
independent retrieval, serialization and constructor reconstruction.

The existing input distinction is retained: `age()` and
`classify_age_scheme()` reject negative or infinite present ages;
`categorize_age()` reports them as unmatched when supplied in a numeric units
vector. No matching algorithm or public constructor signature is changed.

## Remaining limitations

Unestablished publication dates remain missing rather than inferred from a
reporting year or dataset vintage. Source inconsistencies remain explicit in
notes. Verification establishes the documented bands and stated scope; it does
not guarantee continued use after the review date or analytical suitability for
every numerator and denominator. Cross-platform CI was not run for this integration.

Local validation logs are `/tmp/agecraft-schemes-merged-tests.log` and
`/tmp/agecraft-validated-schemes-merge-check/agecraft.Rcheck/00check.log`.
