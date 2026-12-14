#include <Rcpp.h>
#include <cmath>
// Keep the two Date-to-second multiplications before subtraction, as difftime.
// [[Rcpp::export(rng = false)]]
Rcpp::NumericVector elapsed_experiment(Rcpp::NumericVector start,
 Rcpp::NumericVector end, double scale, double divisor, bool completed) {
 Rcpp::NumericVector out(Rcpp::no_init(start.size()));
 for(R_xlen_t i=0;i<start.size();++i) {
  if(i%65536==0) Rcpp::checkUserInterrupt();
  double a=start[i]*scale;
  double b=end[i]*scale;
  double value=(b-a)/divisor;
  out[i]=completed?std::floor(value):value;
 }
 return out;
}
