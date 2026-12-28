# Preserve initial measurements and assemble the final reviewed timing/object tables.
p <- "experiments/mixed-age/results"
t <- read.csv(file.path(p, "timings.csv"))
initial <- subset(t, operation == "validated_constructor")
if (!file.exists(file.path(p, "constructors-initial.csv"))) {
  write.csv(initial, file.path(p, "constructors-initial.csv"), row.names = FALSE)
}
fresh <- read.csv(file.path(p, "constructors-final.csv"))
stopifnot(nrow(fresh) == 378L)
write.csv(
  rbind(subset(t, operation != "validated_constructor"), fresh),
  file.path(p, "timings.csv"),
  row.names = FALSE
)
m <- read.csv(file.path(p, "objects.csv"))
if (!file.exists(file.path(p, "objects-initial.csv"))) {
  if (!"lobstr_bytes" %in% names(m)) {
    names(m)[names(m) == "bytes"] <- "lobstr_bytes"
  }
  write.csv(m, file.path(p, "objects-initial.csv"), row.names = FALSE)
}
write.csv(read.csv(file.path(p, "objects-audited.csv")), file.path(p, "objects.csv"), row.names = FALSE)
# Normalize terminal whitespace in textual evidence; numerical CSVs stay unchanged.
for (file in list.files(p, pattern = "[.](txt|log)$", recursive = TRUE, full.names = TRUE)) {
  lines <- readLines(file, warn = FALSE)
  writeLines(sub("[ \t]+$", "", lines), file)
}
