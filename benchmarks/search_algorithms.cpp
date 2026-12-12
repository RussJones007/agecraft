// Exploratory search comparison only: production retains binary search.
#include <Rcpp.h>
#include <algorithm>
// [[Rcpp::export(rng = false)]]
Rcpp::IntegerVector benchmark_search(Rcpp::NumericVector values,
                                    Rcpp::NumericVector starts,
                                    Rcpp::NumericVector ends, bool linear) {
  Rcpp::IntegerVector out(values.size(), NA_INTEGER);
  for (R_xlen_t i = 0; i < values.size(); ++i) {
    if (i % 65536 == 0) Rcpp::checkUserInterrupt();
    if (Rcpp::NumericVector::is_na(values[i])) continue;
    R_xlen_t index = 0;
    if (linear) {
      while (index < starts.size() && starts[index] <= values[i]) ++index;
    } else {
      index = std::upper_bound(starts.begin(), starts.end(), values[i]) - starts.begin();
    }
    if (index > 0 && values[i] < ends[index - 1]) out[i] = index;
  }
  return out;
}
