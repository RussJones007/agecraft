NULL

#' Classes for ages, intervals, assignments and schemes
#'
#' Agecraft provides four complementary S3 classes. Choose a class according to
#' whether you need age values, interval definitions, category assignments, or a
#' reusable classification with provenance.
#'
#' @section Age values:
#' An `agecraft_age` vector stores numerical ages with fractional precision and one
#' explicit time unit. Create it with [age()], convert with [as_age()], or
#' calculate it from dates with [calculate_age()]. Printing shows completed units
#' by default; `as.numeric()` retrieves stored fractions. See [age()] for display
#' options, conversions, summaries and supported operations.
#' @section Interval definitions:
#' An `agecraft_interval` vector represents age ranges using the `ivs` interval
#' representation. Each range includes its start and excludes its end: `[start,
#' end)`. For example, `[1, 5)` includes completed ages 1 through 4. A vector can
#' carry category names and one common unit. Use [age_interval()] to define
#' ranges and [as_age_interval()] to convert supported inputs. These ranges can
#' define categories or represent observations whose exact ages are unknown.
#' See [age_interval()] for display, coercion and coverage summaries.
#' Gaps and overlaps are valid; an interval vector need not be a mutually
#' exclusive classification.
#' @section Category assignments:
#' An `agecraft_group` vector records one category assignment per observation as an
#' ordered factor and retains the interval definition for each available
#' category. [age_group()] constructs it from ages, observed ranges, or existing
#' labels and definitions. [categorize_age()] also classifies ages. [interval_definitions()]
#' retrieves those definitions, including unused categories. See [age_group class][age_group-class]
#' for the representation and supported operations.
#' @section Reusable classification definitions:
#' An `agecraft_scheme` contains named `agecraft_interval` definitions with identity,
#' purpose, provenance and coverage information. It represents a reusable
#' collection of age definitions, metadata and provenance. It may contain
#' overlaps and may be complete or incomplete, independently. A partition
#' in the mathematical sense requires complete coverage and no overlaps within
#' its effective domain. The constructor's `allow_overlap = FALSE` prohibits
#' overlaps but permits gaps; check `summary(x)$complete` separately. Its domain
#' can be inferred from the interval span or specified explicitly; completeness
#' is calculated. Use [age_scheme()] to construct one and [interval_definitions()]
#' to retrieve its interval definitions. Schemes and groups contain intervals;
#' neither inherits from the interval class. Its class reference also covers
#' inspection, formatting and citation export. [mixed_age_scheme()] extends
#' schemes with original bands in differing units and saved fixed-duration
#' conversion rules; classification uses normalized elapsed-day coordinates.
#' @section How the classes work together:
#' Start with `agecraft_age` values and define categories with an `agecraft_interval` vector
#' or an `agecraft_scheme`. Pass them to [categorize_age()] to obtain `agecraft_group`
#' assignments. The result retains category definitions, but not original ages
#' or scheme provenance. Keep those inputs separately for later reclassification
#' or attribution. [classify_age_scheme()] provides all memberships as a data
#' frame when categories can overlap.
#' @seealso [age_group class][age_group-class] for categorical assignment behavior;
#'   [age()], [age_interval()], [age_scheme()] for constructor and class contracts.
#' @examples
#' ages <- age(c(2, 10, 30, NA), unit = "year")
#' ages
#' bands <- age_interval(by = c(0, 5, 18, Inf), unit = "year")
#' names(bands) <- c("Preschool", "School age", "Adult")
#' as.data.frame(bands)
#' groups <- age_group(ages, by = bands)
#' groups
#' as.character(groups)
#' interval_definitions(groups)
#' scheme <- age_scheme(bands, "example", "Example age bands")
#' scheme
#' age_group(ages, by = scheme)
#' @name agecraft-classes
NULL
