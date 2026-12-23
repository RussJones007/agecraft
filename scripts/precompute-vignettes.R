# Run from the checkout root: Rscript scripts/precompute-vignettes.R
# The .Rmd.orig file is authoritative; package builds render the precomputed .Rmd.
devtools::load_all(quiet = TRUE)
output <- "vignettes/v01-getting-started.Rmd"
knitr::knit("vignettes/v01-getting-started.Rmd.orig", output = output)
# Printed factors and tables can pad lines; keep generated Markdown diff-clean.
writeLines(trimws(readLines(output), which = "right"), output)
