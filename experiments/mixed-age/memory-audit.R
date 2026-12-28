devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
# Reuse constructor/distribution definitions without executing the timing grid.
script <- readLines("experiments/mixed-age/benchmark.R")
start <- grep("^set.seed", script)[1]
end <- grep("^rows <-", script)[1] - 1L
eval(parse(text = script[start:end]))
rows <- list()
for (n in sizes) {
  for (distribution in distributions) {
    message(n, " ", distribution)
    codes <- make_units(n, distribution)
    units <- unit_dictionary[codes]
    values <- runif(n)
    for (name in names(constructors)) {
      x <- constructors[[name]](values, units)
      rows[[length(rows) + 1L]] <- data.frame(
        n,
        distribution,
        representation = name,
        bytes = as.double(utils::object.size(x)),
        lobstr_bytes = as.double(lobstr::obj_size(x))
      )
      rm(x)
      gc(FALSE)
    }
  }
}
write.csv(do.call(rbind, rows), "experiments/mixed-age/results/objects-audited.csv", row.names = FALSE)
