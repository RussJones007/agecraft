# Run from the repository root after installing the working version:
# Rscript scripts/validation/render-vignettes.R OUTPUT_DIR [LIBRARY]
# Copies inputs out of the checkout and uses a fresh R process per vignette.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% 1:2)
root <- normalizePath(getwd())
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)
output <- normalizePath(args[1])
lib <- if (length(args) == 2L) normalizePath(args[2]) else .libPaths()
inputs <- list.files(file.path(root, "vignettes"), pattern = "\\.Rmd$", full.names = TRUE)
rows <- lapply(inputs, function(input) {
  name <- basename(input)
  work <- file.path(output, tools::file_path_sans_ext(name))
  dir.create(work, showWarnings = FALSE)
  stopifnot(all(file.copy(
    c(input, file.path(root, "vignettes", c("vignette.css", "age_background_v2.bib"))),
    work,
    overwrite = TRUE
  )))
  cat("Rendering", name, "\n")
  result <- callr::r(
    function(input, lib) {
      .libPaths(c(lib, .libPaths()))
      knitr::opts_chunk$set(error = FALSE, cache = FALSE)
      rmarkdown::render(input, quiet = TRUE, envir = new.env(parent = globalenv()), clean = TRUE)
    },
    args = list(input = file.path(work, name), lib = lib)
  )
  data.frame(
    vignette = name,
    output = result,
    status = "passed: fresh R process, cache disabled, unexpected errors stop"
  )
})
write.csv(do.call(rbind, rows), file.path(output, "render-results.csv"), row.names = FALSE)
