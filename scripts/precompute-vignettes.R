# Run from the checkout root: Rscript scripts/precompute-vignettes.R
# The .orig files are authoritative; package builds render the precomputed .rmd files.
devtools::load_all(quiet = TRUE)

# function to read and  output the rmd file
orig_2_rmd <- function(orig_fn) {
  rmd_fn <- stringr::str_replace(orig_fn, "\\.orig$", ".rmd")
  # Keep plot files beside the generated vignette so relative image links resolve.
  previous_base_dir <- knitr::opts_knit$get("base.dir")
  previous_fig_path <- knitr::opts_chunk$get("fig.path")
  on.exit(
    {
      knitr::opts_knit$set(base.dir = previous_base_dir)
      knitr::opts_chunk$set(fig.path = previous_fig_path)
    },
    add = TRUE
  )
  knitr::opts_knit$set(base.dir = paste0(normalizePath(dirname(orig_fn)), "/"))
  # R CMD check treats a vignette directory named figure as a knitr leftover.
  knitr::opts_chunk$set(fig.path = "figures/")
  ret <- knitr::knit(input = orig_fn, output = rmd_fn)
  # Printed factors and tables can pad lines; keep generated Markdown diff-clean.
  writeLines(trimws(readLines(rmd_fn), which = "right"), rmd_fn)
  return(ret)
}

orig <- list.files("vignettes", pattern = "\\.orig$", full.names = TRUE)
lapply(orig, orig_2_rmd)
rm()
