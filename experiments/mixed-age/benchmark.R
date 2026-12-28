# Run from repository root. Full grid includes 10 million; override MIXED_MAX_N.
devtools::load_all(quiet = TRUE)
source("experiments/mixed-age/prototypes.R")
Rcpp::sourceCpp("experiments/mixed-age/mixed-classify.cpp")
root <- Sys.getenv("MIXED_RESULTS_DIR", "experiments/mixed-age/results")
dir.create(root, recursive = TRUE, showWarnings = FALSE)
set.seed(260613)
max_n <- as.double(Sys.getenv("MIXED_MAX_N", "10000000"))
sizes <- 10^(1:7)
sizes <- sizes[sizes <= max_n]
distributions <- c("homogeneous", "95pct_year", "equal", "random", "runs", "epidemiologic")
make_units <- function(n, distribution) {
  switch(
    distribution,
    homogeneous = rep(7L, n),
    `95pct_year` = {
      x <- rep(7L, n)
      i <- seq_len(max(1L, as.integer(n * .05)))
      x[i] <- rep_len(1:6, length(i))
      sample(x)
    },
    equal = rep_len(1:7, n),
    random = sample.int(7, n, TRUE),
    runs = rep(1:7, length.out = n)[order(rep(1:7, length.out = n))],
    epidemiologic = sample(c(4L, 5L, 6L, 7L), n, TRUE, prob = c(.005, .005, .04, .95))
  )
}
constructors <- list(
  baseline = function(v, u) agecraft::age(v, "year"),
  A_raw = function(v, u) attr_age(v, u, "raw"),
  A_integer = function(v, u) attr_age(v, u, "integer"),
  A_double = function(v, u) attr_age(v, u, "double"),
  A_character = function(v, u) attr_age(v, u, "character"),
  A_factor = function(v, u) attr_age(v, u, "factor"),
  B_raw = function(v, u) record_age(v, u, "raw"),
  B_integer = function(v, u) record_age(v, u, "integer"),
  C_adaptive = adaptive_age
)
rows <- list()
memory <- list()
failures <- list()
ix <- 0L
im <- 0L
measure <- function(fun, n, distribution, representation, operation) {
  tryCatch(
    {
      b <- bench::mark(fun(), iterations = 3, min_time = 0, check = FALSE, memory = TRUE, filter_gc = FALSE)
      ix <<- ix + 1L
      rows[[ix]] <<- data.frame(
        n = n,
        distribution = distribution,
        representation = representation,
        operation = operation,
        seconds = as.double(b$median),
        allocated_bytes = as.double(b$mem_alloc),
        gc = sum(b$n_gc),
        iterations = b$n_itr
      )
    },
    error = function(e) {
      failures[[length(failures) + 1L]] <<- data.frame(
        n = n,
        distribution = distribution,
        representation = representation,
        operation = operation,
        error = conditionMessage(e)
      )
    }
  )
}
flush <- function() {
  write.csv(do.call(rbind, rows), file.path(root, "timings.csv"), row.names = FALSE)
  write.csv(do.call(rbind, memory), file.path(root, "objects.csv"), row.names = FALSE)
  if (length(failures)) {
    write.csv(do.call(rbind, failures), file.path(root, "benchmark-errors.csv"), row.names = FALSE)
  }
}
for (n in sizes) {
  for (distribution in distributions) {
    message("n=", n, " distribution=", distribution)
    codes <- make_units(n, distribution)
    units <- unit_dictionary[codes]
    values <- runif(n, 0, 90)
    idx <- seq.int(1L, n, by = 2L)
    for (name in names(constructors)) {
      ctor <- constructors[[name]]
      x <- ctor(values, units)
      im <- im + 1L
      memory[[im]] <- data.frame(
        n = n,
        distribution = distribution,
        representation = name,
        bytes = as.double(utils::object.size(x)),
        lobstr_bytes = as.double(lobstr::obj_size(x))
      )
      measure(function() ctor(values, units), n, distribution, name, "validated_constructor")
      if (name == "baseline") {
        measure(
          function() agecraft:::new_age(values, "year"),
          n,
          distribution,
          name,
          "internal_constructor_validates"
        )
      } else if (grepl("^A", name)) {
        measure(
          function() new_attr_age(values, codes, attr(x, "storage")),
          n,
          distribution,
          name,
          "internal_constructor"
        )
      } else if (grepl("^B", name)) {
        measure(
          function() new_record_age(values, codes, if (name == "B_raw") "raw" else "integer"),
          n,
          distribution,
          name,
          "internal_constructor"
        )
      }
      measure(function() x[idx], n, distribution, name, "subset")
      if (name == "baseline" || grepl("^B", name)) {
        measure(function() vctrs::vec_c(x, x), n, distribution, name, "concatenate")
        measure(function() vctrs::vec_assign(x, idx, x[1]), n, distribution, name, "assignment")
        measure(function() vctrs::vec_recycle(x[1], n), n, distribution, name, "recycling")
        measure(function() vctrs::vec_equal(x, x), n, distribution, name, "identity_comparison")
      } else if (grepl("^A", name)) {
        measure(function() c(x, x), n, distribution, name, "concatenate")
        measure(
          function() {
            y <- x
            y[idx] <- x[1]
            y
          },
          n,
          distribution,
          name,
          "assignment"
        )
      }
      if (name == "baseline") {
        measure(
          function() as_age(x, "month", allow_approx = TRUE),
          n,
          distribution,
          name,
          "normalize_approx_month"
        )
        measure(
          function() categorize_age(x, by = age_interval(by = c(0, 1, 5, 18, 65, Inf), unit = "year")),
          n,
          distribution,
          name,
          "classification_homogeneous"
        )
        measure(function() record_age(as.numeric(x), "year"), n, distribution, name, "homogeneous_to_mixed")
      } else {
        measure(function() normalize_mixed(x, "month", TRUE), n, distribution, name, "normalize_approx_month")
        measure(function() mixed_compare(x, x), n, distribution, name, "same_unit_comparison")
      }
      if (n <= 1000000 && (name == "baseline" || grepl("^B", name))) {
        measure(
          function() dplyr::summarise(dplyr::group_by(tibble::tibble(age = x), age), count = dplyr::n()),
          n,
          distribution,
          name,
          "group_summarise"
        )
        measure(
          function() dplyr::filter(tibble::tibble(age = x), !is.na(age)),
          n,
          distribution,
          name,
          "filter"
        )
      }
      rm(x)
      gc(FALSE)
    }
    # Avoid redundant date runs across distributions; no input-unit vector needed.
    if (distribution == "homogeneous") {
      birth <- as.Date("1980-01-01") + sample(0:16000, n, TRUE)
      shared <- as.Date("2026-01-01")
      reference <- shared + sample(0:366, n, TRUE)
      s <- mixed_scheme()
      for (kind in c("shared", "individual")) {
        ref <- if (kind == "shared") shared else reference
        measure(
          function() mixed_classify_cpp(as.numeric(birth), as.numeric(ref), s$value, s$code),
          n,
          kind,
          "D_native",
          "direct_classification"
        )
        measure(function() classify_dates_r(birth, ref, s), n, kind, "D_R", "direct_classification")
        measure(
          function() classify_staged(birth, ref, s),
          n,
          kind,
          "staged_native_units",
          "mixed_classification"
        )
        measure(
          function() {
            categorize_age_from_dates(
              birth,
              ref,
              by = age_interval(by = c(0, 1, 5, 18, 65, Inf), unit = "year")
            )
          },
          n,
          kind,
          "baseline",
          "date_classification_homogeneous"
        )
      }
      measure(
        function() context_intervals(s, as.Date("2020-02-29")),
        n,
        "definition",
        "D_ivs",
        "interval_scheme_validation"
      )
      rm(birth, reference)
    }
    flush()
    gc(FALSE)
  }
}
writeLines(capture.output(sessionInfo()), file.path(root, "session-info.txt"))
writeLines(capture.output(Sys.info()), file.path(root, "machine.txt"))
