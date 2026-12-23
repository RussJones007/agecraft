# Run from the package root: Rscript scripts/build.r
# Build only; does not change the version, install packages, or change bspm.

source("scripts/precompute-vignettes.R")
devtools::document()
devtools::check(document = FALSE)
source_pkg <- devtools::build(vignettes = TRUE, binary = FALSE)
binary_pkg <- devtools::build(pkg = source_pkg, binary = TRUE)
