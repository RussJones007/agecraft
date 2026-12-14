// Reuse baseline calendar utilities in the same translation unit.
// [[Rcpp::depends(RcppDate)]]
// [[Rcpp::plugins(cpp11)]]
#include "calendar-utils.h"

// [[Rcpp::export(rng = false)]]
Rcpp::IntegerVector mixed_classify_cpp(Rcpp::NumericVector birth,
    Rcpp::NumericVector reference, Rcpp::NumericVector values,
    Rcpp::IntegerVector codes, bool march_first = true) {
  const R_xlen_t n = birth.size(), k = values.size();
  if ((reference.size() != 1 && reference.size() != n) || k < 2 || codes.size() != k)
    Rcpp::stop("Invalid vector sizes");
  const double days[] = {0, 1.0/86400, 1.0/1440, 1.0/24, 1, 7};
  for (R_xlen_t j = 0; j < k; ++j) {
    if (codes[j] < 1 || codes[j] > 7 || std::isnan(values[j]) || values[j] < 0 ||
        (j + 1 < k && !std::isfinite(values[j])) ||
        (std::isfinite(values[j]) && (values[j] != std::trunc(values[j]) || values[j] > 100000)))
      Rcpp::stop("Unsupported experimental boundary");
  }
  Rcpp::IntegerVector out(n, NA_INTEGER);
  for (R_xlen_t i = 0; i < n; ++i) {
    if (i % 65536 == 0) Rcpp::checkUserInterrupt();
    double b = birth[i], r = reference[reference.size() == 1 ? 0 : i];
    if (std::isnan(b) || std::isnan(r)) continue;
    if (!supports_day_count(b) || !supports_day_count(r)) Rcpp::stop("Unsupported native date");
    if (r < b) continue;
    const date::year_month_day civil{date::sys_days{date::days{static_cast<int>(b)}}};
    double previous = 0;
    for (R_xlen_t j = 0; j < k; ++j) {
      double boundary;
      if (std::isinf(values[j])) boundary = R_PosInf;
      else if (codes[j] <= 5) boundary = b + values[j] * days[codes[j]];
      else {
        const int steps = static_cast<int>(values[j]) * (codes[j] == 7 ? 12 : 1);
        const double target_year = std::floor((static_cast<int>(civil.year()) * 12.0 +
          static_cast<unsigned>(civil.month()) - 1 + steps) / 12.0);
        if (target_year < static_cast<int>(date::year::min()) ||
            target_year > static_cast<int>(date::year::max()))
          Rcpp::stop("Anniversary outside calendar range");
        auto month = civil.year() / civil.month() + date::months{steps};
        if (!month.year().ok()) Rcpp::stop("Anniversary outside calendar range");
        boundary = anniversary(month, civil.day(), codes[j] == 7 && march_first).time_since_epoch().count();
      }
      if (j > 0) {
        if (boundary <= previous) Rcpp::stop("Context-dependent reversed or zero-width interval");
        if (r >= previous && r < boundary) out[i] = static_cast<int>(j);
      }
      previous = boundary;
    }
  }
  return out;
}
