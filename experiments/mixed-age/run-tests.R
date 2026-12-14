devtools::load_all(quiet = TRUE)
Rcpp::sourceCpp("experiments/mixed-age/mixed-classify.cpp")
testthat::test_file("experiments/mixed-age/test-prototypes.R", reporter = "summary", stop_on_failure = TRUE)
