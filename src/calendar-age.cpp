#include <Rcpp.h>
#include <date.h>
#include <cmath>
#include <algorithm>
#include <climits>

namespace {

// Sorted, present, disjoint definitions are checked by the R caller.
R_xlen_t interval_index(double value, const Rcpp::NumericVector& starts,
                       const Rcpp::NumericVector& ends) {
  const auto upper = std::upper_bound(starts.begin(), starts.end(), value);
  const R_xlen_t index = upper - starts.begin();
  return index > 0 && value < ends[index - 1] ? index : 0;
}

date::sys_days anniversary(date::year_month month, date::day birth_day,
                           bool roll_to_first) {
  const auto birthday = month / birth_day;
  if (birthday.ok()) {
    return date::sys_days{birthday};
  }

  const date::sys_days month_end{month / date::last};
  return roll_to_first ? month_end + date::days{1} : month_end;
}

bool supports_day_count(double day) {
  // Leave room for the next yearly anniversary at the upper end.
  static const auto first = date::sys_days{date::year::min() / date::January / 1};
  static const auto last =
    date::sys_days{(date::year::max() - date::years{1}) / date::December / 31};
  return day >= first.time_since_epoch().count() &&
    day <= last.time_since_epoch().count() && day == std::trunc(day);
}

// One scalar arithmetic path for standalone ages and fused classification.
double calendar_age_value(double birth_day, double reference_day,
                          bool yearly, bool fractional, bool march_first) {
  const date::months step{yearly ? 12 : 1};
  const bool roll_to_first = yearly && march_first;
  const date::year_month_day birth{
    date::sys_days{date::days{static_cast<int>(birth_day)}}
  };
  const date::sys_days reference_date{date::days{static_cast<int>(reference_day)}};
  const date::year_month_day reference{reference_date};
  const auto birth_month = birth.year() / birth.month();
  auto last_month = reference.year() / (yearly ? birth.month() : reference.month());
  auto last_birthday = anniversary(last_month, birth.day(), roll_to_first);
  if (reference_date < last_birthday) {
    last_month -= step;
    last_birthday = anniversary(last_month, birth.day(), roll_to_first);
  }

  const int completed = (last_month - birth_month).count() / step.count();
  double age = completed;
  if (fractional && reference_date != last_birthday) {
    const auto next_birthday = anniversary(last_month + step, birth.day(), roll_to_first);
    const double elapsed = (reference_date - last_birthday).count();
    const double span = (next_birthday - last_birthday).count();
    age += elapsed / span;
  }
  return age;
}

} // namespace

// [[Rcpp::export(rng = false)]]
SEXP calendar_age_cpp(Rcpp::NumericVector start, Rcpp::NumericVector end,
                      bool yearly, bool fractional, bool march_first) {
  const R_xlen_t size = start.size();
  if (end.size() != size) {
    Rcpp::stop("calendar_age_cpp requires equal-length date vectors");
  }

  Rcpp::NumericVector ages(Rcpp::no_init(size));

  for (R_xlen_t i = 0; i < size; ++i) {
    if (i % 65536 == 0) {
      Rcpp::checkUserInterrupt();
    }
    const double birth_day = start[i];
    const double reference_day = end[i];
    if (std::isnan(birth_day) || std::isnan(reference_day)) {
      ages[i] = NA_REAL;
      continue;
    }
    if (!supports_day_count(birth_day) || !supports_day_count(reference_day)) {
      return R_NilValue;
    }

    ages[i] = calendar_age_value(birth_day, reference_day, yearly,
                                 fractional, march_first);
  }
  return ages;
}

// [[Rcpp::export(rng = false)]]
SEXP calendar_classify_cpp(Rcpp::NumericVector start, Rcpp::NumericVector end,
                           bool yearly, bool march_first,
                           Rcpp::NumericVector starts, Rcpp::NumericVector ends,
                           bool allow_unmatched = true) {
  const R_xlen_t size = start.size();
  if (end.size() != size || starts.size() != ends.size()) {
    Rcpp::stop("calendar_classify_cpp requires equal-length paired vectors");
  }
  const R_xlen_t groups = starts.size();
  if (groups > INT_MAX) return R_NilValue;
  Rcpp::IntegerVector indices(Rcpp::no_init(size));
  bool unmatched = false;
  for (R_xlen_t i = 0; i < size; ++i) {
    if (i % 65536 == 0) Rcpp::checkUserInterrupt();
    const double birth_day = start[i];
    const double reference_day = end[i];
    indices[i] = NA_INTEGER;
    if (std::isnan(birth_day) || std::isnan(reference_day)) continue;
    if (!supports_day_count(birth_day) || !supports_day_count(reference_day)) {
      return R_NilValue;
    }
    const double age = calendar_age_value(birth_day, reference_day, yearly,
                                          true, march_first);
    const R_xlen_t index = interval_index(age, starts, ends);
    if (index > 0) {
      indices[i] = static_cast<int>(index);
    } else {
      if (!allow_unmatched) return R_NilValue;
      unmatched = true;
    }
  }
  return Rcpp::List::create(Rcpp::Named("indices") = indices,
                            Rcpp::Named("unmatched") = unmatched);
}

// [[Rcpp::export(rng = false)]]
SEXP age_classify_cpp(Rcpp::NumericVector values, Rcpp::NumericVector starts,
                      Rcpp::NumericVector ends, bool allow_unmatched) {
  if (starts.size() != ends.size() || starts.size() > INT_MAX) return R_NilValue;
  Rcpp::IntegerVector indices(Rcpp::no_init(values.size()));
  for (R_xlen_t i = 0; i < values.size(); ++i) {
    if (i % 65536 == 0) Rcpp::checkUserInterrupt();
    indices[i] = NA_INTEGER;
    if (std::isnan(values[i])) continue;
    const R_xlen_t index = interval_index(values[i], starts, ends);
    if (index > 0) indices[i] = static_cast<int>(index);
    else if (!allow_unmatched) return R_NilValue;
  }
  return indices;
}
