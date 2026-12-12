# Diagnostic inventory before cli migration

Baseline: preparation commit 4d0f7ae. Entries record each signalling or
checkmate assertion site before editing; surrounding predicates determine the
trigger. Existing text is retained unless the implementation adds bounded
indices, values, conversion context, or corrective guidance.

| Location | Existing diagnostic or validation |
| --- | --- |
| `R/Age_calculation.r:107` | `checkmate::assert_true(` |
| `R/Age_calculation.r:332` | `stop("ages must be numeric or an interval vector", call. = FALSE)` |
| `R/Age_calculation.r:335` | `stop("allow_approx must be TRUE or FALSE", call. = FALSE)` |
| `R/Age_calculation.r:343` | `stop("by must be a positive width, numeric cut points, or an age_interval", call. = FALSE)` |
| `R/Age_calculation.r:349` | `stop("Use a positive finite width and finite bounds with 0 <= lower <= upper", call. = FALSE)` |
| `R/Age_calculation.r:413` | `stop("allowed_units must contain day and optionally week, month, year", call. = FALSE)` |
| `R/Age_calculation.r:417` | `stop("birth and event must be Date or POSIXct vectors", call. = FALSE)` |
| `R/age-arithmetic.R:24` | `stop("Age offsets must be finite or missing", call. = FALSE)` |
| `R/age-class.R:116` | `stop("x must be a plain numeric vector; use as_age() for conversion", call. = FALSE)` |
| `R/age-class.R:126` | `stop("Ages must be nonnegative and finite, or missing", call. = FALSE)` |
| `R/age-class.R:139` | `stop("allow_approx must be TRUE or FALSE", call. = FALSE)` |
| `R/age-class.R:146` | `stop("Cannot convert this object to age; supply numeric ages or time units", call. = FALSE)` |
| `R/age-class.R:161` | `stop("allow_approx must be TRUE or FALSE", call. = FALSE)` |
| `R/age-class.R:164` | `stop(paste("Age unit conversion is approximate. Calendar month and year coordinates",` |
| `R/age-class.R:184` | `stop("fractional must be TRUE or FALSE", call. = FALSE)` |
| `R/age-class.R:241` | `stop("Ages have incompatible units; convert explicitly with as_age()", call. = FALSE)` |
| `R/age-class.R:275` | `stop("This mathematical operation is not defined for ages; use as.numeric() explicitly", call. = FALSE)` |
| `R/age-group.R:61` | `stop("intervals must have present intervals, unique nonblank labels and chronological order", call. = FALSE)` |
| `R/age-group.R:63` | `if (!(is.character(x) &#124;&#124; is.factor(x))) stop("x must contain category labels", call. = FALSE)` |
| `R/age-group.R:65` | `if (any(!is.na(values) & !values %in% labels)) stop("Unknown category label", call. = FALSE)` |
| `R/age-group.R:89` | `stop("Invalid age_group level-to-interval mapping", call. = FALSE)` |
| `R/age-group.R:97` | `stop(paste("Legacy age_group interval object: rebuild it with age_interval()",` |
| `R/age-group.R:135` | `stop("age_group only supports exclude = NA; missing values are not categories", call. = FALSE)` |
| `R/age-group.R:150` | `stop("Use unique nonblank labels without reordering or merging categories", call. = FALSE)` |
| `R/age-group.R:189` | `stop("Replacement must use existing category labels", call. = FALSE)` |
| `R/age-group.R:203` | `stop("age_group definitions, labels and units must match", call. = FALSE)` |
| `R/age-group.R:219` | `stop("Convert explicitly before mixing age_group with other types", call. = FALSE)` |
| `R/age-group.R:272` | `stop("Convert explicitly before comparing categories with ordinary factors", call. = FALSE)` |
| `R/age-group.R:280` | `stop("Convert explicitly before mixing age_group with other types", call. = FALSE)` |
| `R/age-group.R:320` | `stop("Category levels must remain chronological; convert to an ordinary factor for display ordering", call. = FALSE)` |
| `R/age-group.R:326` | `stop("Category levels must remain chronological; convert to an ordinary factor for display ordering", call. = FALSE)` |
| `R/age-interval-class.R:61` | `stop("`symbols` must contain scalar strings named below, sep, and above", call. = FALSE)` |
| `R/age-interval-class.R:64` | `stop("`unit` must be NULL or a nonempty scalar string", call. = FALSE)` |
| `R/age-interval-class.R:67` | `stop("Missing intervals must have both endpoints missing", call. = FALSE)` |
| `R/age-interval-class.R:72` | `stop("Age endpoints must be nonnegative; only `end` may be Inf", call. = FALSE)` |
| `R/age-interval-class.R:75` | `stop("Each interval must have start < end", call. = FALSE)` |
| `R/age-interval-class.R:88` | `stop("Invalid age_interval structure: expected an ivs/vctrs interval record", call. = FALSE)` |
| `R/age-interval-class.R:92` | `stop("Invalid age_interval fields: expected start and end", call. = FALSE)` |
| `R/age-interval-class.R:99` | `stop("Invalid age_interval endpoints: start and end must be equal-length double vectors",` |
| `R/age-interval-class.R:108` | `stop("Invalid age_interval group_names: expected one character name per interval",` |
| `R/age-interval-class.R:271` | `stop("Supply `breaks` without `start` or `end`", call. = FALSE)` |
| `R/age-interval-class.R:277` | `stop(paste("`breaks` must contain at least two strictly increasing,",` |
| `R/age-interval-class.R:297` | `if (length(value) > length(x)) stop("Too many group names", call. = FALSE)` |
| `R/age-interval-classify.R:75` | `stop('Argument: "intervals" must be numeric cut points or an age_interval vector')` |
| `R/age-interval-classify.R:98` | `stop("unit must be one time-unit string identifying a supported simple time unit",` |
| `R/age-interval-classify.R:103` | `stop("Unsupported age unit '", unit,` |
| `R/age-interval-classify.R:159` | `stop('Age and intervals units are not compatible: one has units and the other does not')` |
| `R/age-interval-classify.R:164` | `stop('Age and intervals units are not compatible')` |
| `R/age-interval-classify.R:170` | `stop(paste("Age unit conversion is approximate. Calendar month and year coordinates",` |
| `R/age-interval-classify.R:206` | `rlang::abort(paste0(count, " age observation(s) match more than one group in the intervals argument"),` |
| `R/age-interval-classify.R:236` | `stop('Argument: "age" must be numeric or an interval/age_interval vector')` |
| `R/age-interval-classify.R:316` | `stop('Argument: "age" as POSIXct is not supported for age_cat_iv()')` |
| `R/age-interval-classify.R:324` | `stop('Argument: "age" as Date is not supported for age_cat_iv()')` |
| `R/age-interval-classify.R:341` | `stop("Distinct age intervals must have unique factor labels", call. = FALSE)` |
| `R/age-interval-coerce.R:11` | `stop("Cannot combine or cast age groups with incompatible units; convert explicitly first", call. = FALSE)` |
| `R/age-interval-coerce.R:44` | `stop("Convert numeric cut points with as_age_interval() before combining", call. = FALSE)` |
| `R/age-interval-coerce.R:54` | `stop("Arguments must have the same class. Convert bare intervals with as_age_interval() before combining or calling ivs::iv_set_intersect()", call. = FALSE)` |
| `R/age-interval-coerce.R:185` | `stop("These age groups in x are malformed: use nonnegative whole numbers and supported symbols", call. = FALSE)` |
| `R/age-interval-coerce.R:191` | `stop(msg)` |
| `R/age-interval-coerce.R:230` | `stop(msg)` |
| `R/age-interval-coerce.R:253` | `stop("Numeric cut points must be nonmissing, nonnegative numbers (or final Inf)", call. = FALSE)` |
| `R/age-interval-coerce.R:256` | `stop("Numeric cut points must be strictly increasing", call. = FALSE)` |
| `R/age-interval-coerce.R:259` | `stop("Inf requires a finite preceding cut point", call. = FALSE)` |
| `R/age-interval-coerce.R:274` | `stop(msg)` |
| `R/age-interval-coerce.R:298` | `stop("Changing age units requires explicit conversion first", call. = FALSE)` |
| `R/age-interval-compare.R:64` | `if (!is_age_interval(x)) stop("x must be an age_interval vector", call. = FALSE)` |
| `R/age-interval-compare.R:66` | `stop("keep_empty must be TRUE or FALSE", call. = FALSE)` |
| `R/age-interval-compare.R:73` | `if (!is_age_interval(y)) stop("y must be an age_interval vector", call. = FALSE)` |
| `R/age-interval-compare.R:114` | `if (ambiguous == "error") stop(text, call. = FALSE) else warning(text, call. = FALSE)` |
| `R/age-scheme-class.R:211` | `stop("x must be an age_scheme with all required fields", call. = FALSE)` |
| `R/age-scheme-class.R:217` | `stop("derived_from must contain id, version, source, organization and reference", call. = FALSE)` |
| `R/age-scheme-class.R:224` | `stop("derived_from ", field, " must be a nonblank character scalar or optional NULL",` |
| `R/age-scheme-class.R:229` | `stop("a derivative requires a valid ancestor id distinct from its current id", call. = FALSE)` |
| `R/age-scheme-class.R:239` | `stop(field, " must be a nonblank character scalar", call. = FALSE)` |
| `R/age-scheme-class.R:243` | `stop("id must start with a letter and contain letters, digits, _ or -", call. = FALSE)` |
| `R/age-scheme-class.R:246` | `stop("type must be partition or classification", call. = FALSE)` |
| `R/age-scheme-class.R:249` | `stop("complete must be TRUE, FALSE or NA", call. = FALSE)` |
| `R/age-scheme-class.R:252` | `stop("verified must be TRUE or FALSE", call. = FALSE)` |
| `R/age-scheme-class.R:256` | `stop("verified schemes require source, reference and version", call. = FALSE)` |
| `R/age-scheme-class.R:260` | `stop("intervals must be a nonempty age_interval vector", call. = FALSE)` |
| `R/age-scheme-class.R:264` | `stop("intervals must be a nonempty age_interval vector", call. = FALSE)` |
| `R/age-scheme-class.R:269` | `stop("intervals require an explicit supported time unit", call. = FALSE)` |
| `R/age-scheme-class.R:272` | `stop("intervals cannot contain missing intervals", call. = FALSE)` |
| `R/age-scheme-class.R:277` | `stop("intervals require unique nonblank names", call. = FALSE)` |
| `R/age-scheme-class.R:283` | `stop("domain must be two numeric bounds with 0 <= start < end", call. = FALSE)` |
| `R/age-scheme-class.R:286` | `stop("intervals must lie within domain", call. = FALSE)` |
| `R/age-scheme-class.R:291` | `stop("partition intervals must not overlap", call. = FALSE)` |
| `R/age-scheme-class.R:294` | `stop("complete does not agree with domain coverage", call. = FALSE)` |
| `R/age-scheme-classify.R:70` | `stop("ages must be numeric or an interval vector", call. = FALSE)` |
| `R/age-scheme-classify.R:73` | `stop("allow_approx must be TRUE or FALSE", call. = FALSE)` |
| `R/age-scheme-classify.R:84` | `stop("present ages must be finite and nonnegative", call. = FALSE)` |
| `R/age-scheme-mudnester.R:49` | `stop("`id` must be one exact mudnester scheme identifier.", call. = FALSE)` |
| `R/age-scheme-mudnester.R:54` | `stop("Unknown mudnester scheme ID: ", id,` |
| `R/age-scheme-mudnester.R:71` | `stop("Install the optional package with install.packages(\"mudnester\") to import its catalogue.",` |
| `R/age-scheme-mudnester.R:77` | `stop("Installed mudnester does not provide the public age_schemes dataset.", call. = FALSE)` |
| `R/age-scheme-mudnester.R:88` | `fail <- function() stop("Unsupported mudnester catalogue schema; expected public age_schemes columns and types.",` |
| `R/age-scheme-mudnester.R:110` | `if (nrow(row) != 1L) stop("Expected one mudnester catalogue row.", call. = FALSE)` |
| `R/age-scheme-mudnester.R:116` | `stop("mudnester breaks must be nonmissing, nonnegative and strictly increasing; only the final break may be Inf.",` |
| `R/age-scheme-mudnester.R:122` | `stop("mudnester labels must be unique, nonblank and match the number of intervals.", call. = FALSE)` |
| `R/age-scheme-mudnester.R:125` | `stop("mudnester n_bands is inconsistent with breaks and labels.", call. = FALSE)` |
| `R/age-scheme-mudnester.R:128` | `stop("Unsupported mudnester age_unit; only years and days are supported.", call. = FALSE)` |
| `R/age-scheme-mudnester.R:131` | `stop("mudnester focus_tags must contain character vectors without missing tags.", call. = FALSE)` |
| `R/age-scheme-mudnester.R:191` | `if (warn) warning(paste(issues, collapse = " "), call. = FALSE)` |
| `R/age-scheme-registry.R:43` | `stop("Unknown scheme id; use list_age_schemes() for available identifiers", call. = FALSE)` |
| `R/age-scheme-replace.R:16` | `stop("complete is calculated from intervals and domain and cannot be assigned", call. = FALSE)` |
| `R/age-scheme-replace.R:20` | `stop("Replace known scheme fields exactly once; derived_from is protected", call. = FALSE)` |
| `R/age-scheme-replace.R:66` | `stop("Use one exact scheme field; recursive [[<- indices are not supported", call. = FALSE)` |
| `R/age-scheme-replace.R:71` | `stop("Invalid scheme field position", call. = FALSE)` |
| `R/age-scheme-replace.R:75` | `if (!is.character(index)) stop("Use an exact field name or position", call. = FALSE)` |
| `R/age-scheme-replace.R:83` | `if (length(list(...))) stop("Scheme replacement has one field dimension", call. = FALSE)` |
| `R/age-scheme-replace.R:88` | `stop("Invalid scheme field indices", call. = FALSE)` |
| `R/age-scheme-replace.R:92` | `if (anyNA(positions)) stop("Unknown or missing scheme field indices", call. = FALSE)` |
| `R/age-scheme-replace.R:95` | `stop("Use a list of replacement values, such as list(new_groups)", call. = FALSE)` |
| `R/age-scheme-replace.R:99` | `stop("Supply one replacement value per selected scheme field", call. = FALSE)` |
| `R/age-scheme-validation.R:19` | `stop(name, " must be TRUE or FALSE", call. = FALSE)` |
| `R/age-scheme-validation.R:31` | `rlang::warn(paste0("Scheme intervals overlap; categories are not mutually exclusive. ",` |
| `R/age-scheme-validation.R:42` | `rlang::warn(paste0("Scheme does not completely cover its explicit domain. Uncovered: ",` |
| `R/categorize-age-from-dates.R:64` | `stop("birth_date and reference_date must be Date or POSIXct vectors", call. = FALSE)` |
| `R/categorize-age-from-dates.R:68` | `stop("by must be an age_scheme or age_interval", call. = FALSE)` |
| `R/categorize-age-from-dates.R:74` | `stop("Supply one supported unit when intervals are unitless", call. = FALSE)` |
| `R/categorize-age-from-dates.R:78` | `stop("unit must be a supported simple time unit", call. = FALSE)` |
| `R/categorize-age-from-dates.R:81` | `stop("unit must match the grouping definition; calculate directly in its unit", call. = FALSE)` |
| `R/misc.r:68` | `message(msg)` |
| `R/misc.r:75` | `warning(text, call. = FALSE)` |
| `R/options.R:13` | `stop("Option `", name, "` must be ", expected, ".", call. = FALSE)` |
| `R/options.R:31` | `if (policy == "error") stop(text, call. = FALSE)` |
| `R/options.R:32` | `warning(text, call. = FALSE)` |
| `R/options.R:81` | `if (policy == "error") rlang::abort(text, class = "agecraft_unmatched_error", counts = counts)` |
| `R/options.R:82` | `rlang::warn(text, class = "agecraft_unmatched_warning", counts = counts)` |

## Trigger and treatment summary

| Source family | Trigger | Opportunity / treatment |
| --- | --- | --- |
| `age-class`, `age-arithmetic` | Non-plain numeric input, present negative/infinite values or offsets, invalid logical controls, incompatible units or unsupported math | Preserve predicates; add bounded age indices/values and explicit conversion guidance. Keep vctrs-owned unsupported operators. |
| `age-interval-class` | Malformed symbols/unit metadata, half-missing or invalid endpoints, reversed/equal bounds, malformed stored records, invalid breaks or excessive names | Identify affected endpoints and indices; explain right-open bounds and paired missingness. Structural errors retain their precise requirements. |
| `age-interval-coerce` | Incompatible classes/units, malformed label grammar/symbols, extraction failure, invalid numeric cut points | Preserve legacy parsing/cut semantics; add bounded samples for grammar failures. Existing lower-level parsing and vctrs errors remain intact. |
| `age-interval-classify`, `categorize-age-from-dates` | Unsupported inputs, invalid/simple-time units, unit mismatch, guarded approximation, multiple matches or duplicate labels | Add conversion remedies, matched-observation indices and existing count metadata. Date/interval input requirements retain their rules. |
| `options`, `age-interval-compare` | Invalid session defaults; reversed dates; unmatched observations under warn/error policy; invalid comparison arguments or ambiguous results | Report bounded affected indices for dates and unmatched values. Preserve option defaults, warn/error/allow decisions and domain counts. |
| `age-group` | Invalid labels/definition mappings, legacy records, unsupported replacement/coercion/reordering | Retain existing explicit reconstruction/conversion remedies; change only signalling. |
| `age-scheme-class`, `age-scheme-replace`, registry | Invalid metadata, ancestry, domain/coverage claims, missing definitions/units/names, overlapping partition, unsupported field edits or unknown ID | Preserve distinctions between partition overlap and completeness, with the existing specific failed-field requirements. |
| `age-scheme-validation` | Invalid warning preferences; changed overlaps or explicit-domain gaps with warnings enabled | Retain condition classes and opt-outs; bound displayed gaps to five and count the remainder. |
| `age-scheme-mudnester` | Missing optional dependency/data, unknown ID, incompatible schema/rows/bounds/labels/units or applicability issues | Retain actionable installation/schema requirements and applicability warning, routed through cli. |
| `misc` | Existing once-per-session notices and deprecations | Keep once-only state and severity; use literal cli interpolation. |

## Decisions and boundaries

- Age values, interval bounds, classification matches, date ordering and unit
  conversion benefit from offending indices/values and corrective guidance.
- Scheme metadata and replacement errors already identify the violated rule;
  retain those rules and text, and route through cli. Existing overlap/gap
  warnings remain controlled by established preferences, including opt-outs.
- checkmate's date-class assertion remains: it efficiently reports the failed
  Date/POSIXct requirement. Do not duplicate it or change accepted coercions.
- vctrs cast, size, unsupported arithmetic, match.arg choice, units conversion,
  and base date-parser conditions remain owned by their respective libraries.
  Their structured conditions and parent information are not discarded.
- src/calendar-age.cpp:34 has one Rcpp::stop for unequal date-vector lengths.
  Public date paths recycle/check sizes first; retain this internal assertion.
- No stopifnot or assertthat validations occur in package R source.
- Existing tests cover calendar boundaries, validation, classification policies,
  vector metadata and API signatures. Add diagnostic-specific coverage without
  changing these computational expectations.

## Verification after migration

- `devtools::test()`: 4,674 passing assertions, no failures/warnings, one optional
  installed-mudnester skip; the unchanged release API and computational tests pass.
- Focused cli tests: 25 passing assertions, including literal input braces,
  public call attribution, class/metadata preservation, bounded error samples,
  colour-free ASCII rendering and quiet successes. No snapshots were changed.
- `devtools::check()`: all nine vignettes rebuild; installed tests and examples
  pass; 0 errors, 0 warnings, 2 pre-existing notes (purrr foreign-call registration
  and a local non-portable compiler flag).
- Check rebuilding exposed two existing introductory-vignette execution failures:
  an undefined reference-date name and six names for five dates. Fixed those
  examples and isolated the event birth date from the later workflow sample.
- Remaining non-cli diagnostics are deliberately dependency-owned validation or
  the internal native equal-length assertion; no C++ implementation changed.
- Compatibility: signatures, exports, classes/attributes of successful results
  and warning policies are unchanged. Diagnostic layout/text and general
  simpleError/simpleWarning inheritance change to rlang/cli conditions. Existing
  domain condition classes retain their names and metadata, with common package
  parents added for handling. No public diagnostic helpers are exported.
