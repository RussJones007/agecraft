# Rscript scripts/validation/audit-documentation.R OUTPUT_DIR
# Audit help structure for every function export and render all help topics.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)
output <- normalizePath(args[1])
devtools::load_all(quiet = TRUE)
files <- list.files("man", pattern = "\\.Rd$", full.names = TRUE)
rd <- lapply(files, tools::parse_Rd)
names(rd) <- basename(files)
get_tag <- function(x, tag) Filter(function(y) identical(attr(y, "Rd_tag"), tag), x)
flat <- function(x) paste(as.character(unlist(x)), collapse = "")
rows <- lapply(sort(getNamespaceExports("agecraft"), method = "radix"), function(n) {
  index <- which(vapply(
    rd,
    function(x) {
      n %in% vapply(get_tag(x, "\\alias"), flat, "")
    },
    logical(1)
  ))
  stopifnot(length(index) == 1L)
  x <- rd[[index]]
  params <- unlist(lapply(get_tag(x, "\\arguments"), function(a) {
    vapply(get_tag(a, "\\item"), function(i) flat(i[[1]]), "")
  }))
  arguments <- names(formals(getExportedValue("agecraft", n)))
  data.frame(
    name = n,
    topic = names(rd)[index],
    missing_args = paste(setdiff(arguments, trimws(unlist(strsplit(params, ",")))), collapse = ", "),
    description = length(get_tag(x, "\\description")) > 0L,
    value = length(get_tag(x, "\\value")) > 0L,
    examples = length(get_tag(x, "\\examples")) > 0L,
    seealso = length(get_tag(x, "\\seealso")) > 0L
  )
})
inventory <- do.call(rbind, rows)
write.csv(inventory, file.path(output, "function-help.csv"), row.names = FALSE)
stopifnot(
  all(inventory$missing_args == ""),
  all(inventory$description),
  all(inventory$value),
  all(inventory$examples),
  all(inventory$seealso)
)
for (i in seq_along(rd)) {
  tools::checkRd(rd[[i]])
  name <- tools::file_path_sans_ext(names(rd)[i])
  writeLines(
    trimws(capture.output(tools::Rd2txt(rd[[i]])), which = "right"),
    file.path(output, paste0(name, ".txt"))
  )
  tools::Rd2HTML(rd[[i]], out = file.path(output, paste0(name, ".html")))
}
writeLines(trimws(capture.output(sessionInfo()), which = "right"), file.path(output, "sessionInfo.txt"))
print(inventory, row.names = FALSE)
