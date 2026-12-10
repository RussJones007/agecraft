# Run from the repository root; writes inventory/evidence, never changes APIs.
# Rscript scripts/validation/audit-public-api.R OUTPUT_DIR
devtools::load_all(quiet = TRUE)
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)
exports <- sort(getNamespaceExports("agecraft"), method = "radix")
rd_files <- list.files("man", pattern = "[.]Rd$", full.names = TRUE)
aliases <- lapply(rd_files, function(path) {
  rd <- tools::parse_Rd(path)
  vapply(Filter(function(x) identical(attr(x, "Rd_tag"), "\\alias"), rd),
         function(x) paste(unlist(x), collapse = ""), character(1))
})
names(aliases) <- basename(rd_files)
inventory <- data.frame(
  name = exports,
  signature = vapply(exports, function(n) {
    x <- getExportedValue("agecraft", n)
    if (is.function(x)) sub(" NULL$", "", paste(deparse(args(x)), collapse = " ")) else
      paste(class(x), collapse = "/")
  }, character(1)),
  help = vapply(exports, function(n) paste(names(aliases)[vapply(aliases, function(x) n %in% x,
                                                               logical(1))], collapse = "; "), character(1))
)
stopifnot(all(nzchar(inventory$help)))
write.csv(inventory, file.path(args[1], "exports.csv"), row.names = FALSE)
data_names <- sort(unname(utils::data(package = "agecraft")$results[, "Item"]), method = "radix")
write.csv(data.frame(name = data_names,
                     preset_count = vapply(data_names, function(n) length(getExportedValue("agecraft", n)), integer(1))),
          file.path(args[1], "data-objects.csv"), row.names = FALSE)
s3 <- getNamespaceInfo("agecraft", "S3methods")[, 1:3, drop = FALSE]
s3 <- s3[order(s3[, 1], s3[, 2], s3[, 3], method = "radix"), , drop = FALSE]
colnames(s3) <- c("generic", "class", "method")
stopifnot(all(vapply(s3[, 3], function(n) is.function(get(n, asNamespace("agecraft"))), logical(1))))
methods <- as.data.frame(s3, stringsAsFactors = FALSE)
methods$signature <- vapply(s3[, 3], function(n)
  sub(" NULL$", "", paste(deparse(args(get(n, asNamespace("agecraft")))), collapse = " ")), character(1))
write.csv(methods, file.path(args[1], "s3-methods.csv"), row.names = FALSE)
g <- age_interval(breaks = c(0, 5, Inf), unit = "year")
names(g) <- c("Young", "Older")
objects <- list(age = age(c(1, NA)), age_interval = g,
                age_group = categorize_age(age(c(1, NA)), by = g),
                age_scheme = age_scheme(g, "audit", "Audit"))
write.csv(data.frame(name = names(objects),
                     storage = vapply(objects, typeof, character(1)),
                     classes = vapply(objects, function(x) paste(class(x), collapse = "/"), character(1)),
                     inherits_vctrs_vctr = vapply(objects, inherits, logical(1), "vctrs_vctr")),
          file.path(args[1], "classes.csv"), row.names = FALSE)
packages <- c("agecraft", "vctrs", "dplyr", "tibble", "data.table", "tarr.pop", "S7")
versions <- vapply(packages, function(p) {
  tryCatch(as.character(utils::packageVersion(p)), error = function(e) "unavailable")
}, character(1))
write.csv(data.frame(package = packages, version = versions),
          file.path(args[1], "versions.csv"), row.names = FALSE)
writeLines(capture.output(sessionInfo()), file.path(args[1], "sessionInfo.txt"))
cat(length(exports), "exports documented;", nrow(s3), "registered S3 methods resolved\n")
