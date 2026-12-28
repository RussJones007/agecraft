devtools::load_all(quiet = TRUE)
packages <- c(
  "bench",
  "lobstr",
  "vctrs",
  "ivs",
  "dplyr",
  "tidyr",
  "tibble",
  "pillar",
  "Rcpp",
  "RcppDate",
  "testthat"
)
stopifnot(all(vapply(packages, requireNamespace, logical(1), quietly = TRUE)))
root <- "experiments/mixed-age/results"
writeLines(capture.output(sessionInfo()), file.path(root, "session-info-confirmation.txt"))
writeLines(capture.output(Sys.info()), file.path(root, "machine-confirmation.txt"))
write.csv(
  data.frame(
    package = packages,
    version = vapply(packages, function(x) as.character(packageVersion(x)), character(1))
  ),
  file.path(root, "package-versions.csv"),
  row.names = FALSE
)
