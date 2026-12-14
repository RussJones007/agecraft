# Implementation review

Production changes are confined to R/Age_calculation.r, R/age-interval-classify.R, src/calendar-age.cpp and generated R/RcppExports.R/src/RcppExports.cpp.

1. Construct classified groups directly from integer identifiers. Category-sized factor handling and empty-group validation retain complete level/definition invariants and duplicate-label compatibility. Observation names and legacy observation-unit attributes are restored exactly as before.

2. Reuse native binary interval search for disjoint numeric classification. One scalar search helper now serves both the existing fused calendar loop and existing-age classification. R checks current definition eligibility and policy; the general implementation remains the diagnostic/overlap/interval fallback. Native loops check interrupts every 65,536 observations and return compact integer codes.

3. Replace temporary difftime/POSIXct construction for ordinary fixed-duration inputs with vectorized numeric seconds arithmetic. All argument validation, recycling, warnings, negative-date masking, class construction and floor behavior remain. Subclasses retain dispatch.

The build ignore file also excludes the worktree .git file. The initial package check included that file and reported a third note; the packaging correction removes it without affecting installed behavior. The original check log is preserved separately and the complete check was repeated.

The change adds one private native entry point and one private R eligibility helper, plus a shared scalar search helper. It adds no runtime dependency, cache, public interface, formal class or alternate scheme representation. It removes observation-sized label reconstruction. Generated wrappers should be maintained with Rcpp::compileAttributes().

Rejected alternatives: arithmetic regular-bin indexing (boundary errors), removing scheme validation (mutable S3 safety), an additional matching-unit shortcut (already cheap), whole-day Date arithmetic (rounding-convention risk), and a separate native elapsed engine (extra implementation for a smaller remaining bottleneck). Existing overlap enumeration and all-membership output remain with ivs.

Future work could investigate scalar reference-date recycling and native policy masks, but neither is justified here without new profiling and independent correctness evidence. Do not infer published scheme provenance or analytical equivalence from speed comparisons.

The maintainer approved integration on 2026-12-14, and the branch through 36fd3b5 was merged into main for development version 0.1.0.9006. The correctness_and_regression.md report records the investigation validation; version-specific integration checks are recorded in docs/CURRENT_STATE.md. Saved performance results retain their measured 0.1.0.9005 source identities. Reproduce using README.md, acceptance.sh and final_validation.sh, and regenerate all six reports with Rscript benchmarks/elapsed_and_classification/render_reports.R.
