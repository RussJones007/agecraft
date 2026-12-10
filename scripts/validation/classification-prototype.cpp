// Benchmark-only kernels. Not compiled into or exported by the package.
// Appended to src/calendar-age.cpp by benchmark-release.R; inputs are validated
// by that harness. Starts must be sorted and disjoint must be truthful.
#include <algorithm>

// [[Rcpp::export(rng = false)]]
Rcpp::IntegerVector phase2_match_cpp(Rcpp::NumericVector ages,
                                    Rcpp::NumericVector starts,
                                    Rcpp::NumericVector ends,
                                    bool disjoint, int multiple = 0) {
  Rcpp::IntegerVector out(ages.size(), NA_INTEGER);
  if (starts.size() == 0) return out;
  int conflicts = 0;
  for (R_xlen_t i = 0; i < ages.size(); ++i) {
    if (i % 65536 == 0) Rcpp::checkUserInterrupt();
    const double value = ages[i];
    if (std::isnan(value)) continue;
    if (disjoint) {
      const auto found = std::upper_bound(starts.begin(), starts.end(), value);
      const R_xlen_t j = found - starts.begin() - 1;
      if (j >= 0 && value < ends[j]) out[i] = j + 1;
    } else {
      int hits = 0;
      for (R_xlen_t j = 0; j < starts.size(); ++j) {
        if (starts[j] <= value && value < ends[j]) {
          ++hits;
          if (hits == 1 || multiple == 2) out[i] = j + 1;
        }
      }
      if (hits > 1) ++conflicts;
    }
  }
  if (multiple == 0 && conflicts) Rcpp::stop("multiple matches");
  return out;
}

// Composes the existing calendar kernel and numeric matching in C++.
// It deliberately retains the intermediate age vector: this is not a fused
// date-boundary algorithm or a new implementation of calendar anniversaries.
// [[Rcpp::export(rng = false)]]
Rcpp::IntegerVector phase2_dates_cpp(Rcpp::NumericVector birth,
                                    Rcpp::NumericVector reference,
                                    Rcpp::NumericVector starts,
                                    Rcpp::NumericVector ends,
                                    bool yearly, bool march_first) {
  Rcpp::Shield<SEXP> values(calendar_age_cpp(birth, reference, yearly, true, march_first));
  if (Rf_isNull(values)) Rcpp::stop("calendar input requires R fallback");
  return phase2_match_cpp(Rcpp::NumericVector(values), starts, ends, true, 0);
}
