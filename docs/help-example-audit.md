# Reference example audit — 2026-12-25

Reviewed all 26 generated help topics and revised their roxygen examples. The
examples now expose the small inputs, objects and results needed to understand
the operation. No function implementation, signature, class representation,
export, registration or version changed.

## Findings and decisions

Several examples created intervals, schemes or assignments without displaying
them. Predicates and accessors sometimes appeared before readers had seen the
object itself. The revised examples display those objects explicitly.

Printing an interval vector displays its ranges but does not display assigned
category names. Key naming examples therefore use `as.data.frame()` to show
labels beside numeric starts, exclusive ends and units. This also makes the
difference between completed-age character labels and numeric cut points visible.

Ordinary classification examples use `age_group()`, including date methods in
the package overview. Age-value and date-construction examples use `age()`.
The shared `calculate_age()` / `categorize_age()` topic still demonstrates those
functions, including completed-age output formats and matched interval output.
The standalone date-classification topic retains its own function examples.
All-membership, conversion, comparison and mapping functions retain examples of
their distinct operations; the audit does not replace them with unrelated calls.

The shared calculation example uses three fixed birth dates rather than ten
randomly sampled dates. The automatic-unit example calculates once and displays
a table pairing each event with its age and selected unit. Other examples avoid
printing entire registry lists, internal attribute collections, or repetitive
full summaries when selected information explains the result more clearly.
Registry-sharing examples restore session settings and remove temporary files
on function exit, including after an error.

## Topic coverage

| Help topic | Example improvements |
| --- | --- |
| `age` | Display stored fractions, birth/reference dates, calculated ages, and unit-conversion inputs. |
| `age_auto_unit` | Show date pairs, calculate once, and display ages with their selected units; explain the missing-date warning. |
| `age_group` | Display unnamed intervals, a label/bound table, the assignments themselves, measured-age inputs and explicit date pairs. |
| `age_interval` | Keep width/cut/gap/overlap examples small; show fractional boundaries and labels before classification with `age_group()`. |
| `age_interval_to_char` | Display the interval input before comparing label formats. |
| `age_scheme` | Display named interval definitions and the constructed scheme before predicates/accessors. |
| `age_scheme_registry` | Show available IDs and one selected scheme; use `age_group()` and a temporary-registry helper with cleanup. |
| `agecraft_age` | Contrast printed and stored values, then show classification definitions and `age_group()` results. |
| `agecraft_group` | Show label/bound definitions and the factor itself before character extraction and dropping unused categories. |
| `agecraft_interval` | Display the vector before endpoint tables, summary and factor conversion. |
| `agecraft_mixed_scheme` | Show original bands, the scheme, conversion factors, normalized day definitions and assignments. |
| `agecraft_options` | Show the age object and stored values before temporary display changes, then inspect the restored setting. |
| `agecraft_scheme` | Show input ranges and schemes; focus overlap/domain summaries on relevant fields while retaining inspection and citation examples. |
| `agecraft-classes` | Display ages, labeled bounds, assignments and a scheme; use `age_group()` for classification. |
| `agecraft-package` | Show the objects in the main workflow and demonstrate both `age()` and `age_group()` date methods. |
| `as_age_interval` | Show character and numeric inputs, interval outputs and endpoint tables instead of raw internal attributes. |
| `calculate_age` / `categorize_age` | Use fixed dates, show fractional versus completed output, and pair ages with assignments and matched intervals. |
| `categorize_age_from_dates` | Show definitions, date pairs and assignments, explain the warning, and contrast interval output. |
| `classify_age_scheme` | Show overlapping definitions and input ages; explain multiple memberships, unmatched values and missing values. |
| `compare_age_intervals` | Display both interval vectors before their crosswalk, membership and width results. |
| `has_overlaps` | Show adjacent and overlapping input vectors before the logical checks, plus the scheme being inspected. |
| `import_mudnester_scheme` | Show the selected catalogue row, imported scheme and definitions before `age_group()`; retain applicability warnings. |
| `interval_definitions` | Show assignments and the scheme before retrieving definitions, including an unused category. |
| `map_age_intervals` | Show source/target bands and explain why the second target would require splitting a source interval. |
| `mixed_age_scheme` | Show the original mixed-unit bands, constructed scheme, factors, normalized intervals and classifications. |
| `valid_age_interval_symbol` | Show input labels, the logical result and both problem-label and location attributes. |

## Validation

All 26 generated example scripts evaluated successfully in separate environments.
The conditional `mudnester` branch was not exercised because that optional package
is unavailable. Five warnings are intentional demonstrations: one missing-date
warning in automatic-unit calculation, two in date classification, one unmatched
classification warning, and one warning for widening a scheme's domain.

Each topic was rendered to standalone help HTML and to an HTML transcript of its
executed examples. Output inspection confirmed that assignments, category names,
interval boundaries, date pairs, units and diagnostic results are visible.
The scripts left all six Agecraft options unchanged. Roxygen regeneration and
Rd checks completed, all R expression trees and NAMESPACE match the committed
baseline, and the targeted API tests passed 27 assertions without failures,
warnings or skips. The release fixture is unchanged. `git diff --check` passed.
No full test suite, package check or version change was performed.

Temporary verification artifacts:

- `/tmp/agecraft-example-audit/final-verify.log`
- `/tmp/agecraft-example-audit/results.csv`
- `/tmp/agecraft-example-audit/rendered/index.html`
- `/tmp/agecraft-example-audit/verify.log` (includes the targeted API test result)
