# Keep arbitrary values literal: braces in user input must never be evaluated.
# Find the outermost agecraft entry point, including S3 methods, on failure only.
age_diagnostic_call <- function() {
  frames <- sys.calls()
  for (i in seq_along(frames)) {
    fn <- sys.function(i)
    if (is.function(fn) && identical(environment(fn), asNamespace("agecraft"))) {
      return(frames[[i]])
    }
  }
  NULL
}

age_abort <- function(..., class = "agecraft_error", problem = NULL,
                      remedy = NULL, arg = NULL, call = age_diagnostic_call(),
                      count = NULL, counts = NULL, details = NULL) {
  text <- paste0(...)
  bullets <- c(if (is.null(arg)) "{text}" else "{.arg {arg}}: {text}",
               if (!is.null(details)) c("!" = "{details}"),
               if (!is.null(problem)) c(x = "{problem}"),
               if (!is.null(remedy)) c(i = "{remedy}"))
  cli::cli_abort(bullets, class = unique(c(class, "agecraft_error")), call = call,
                 count = count, counts = counts)
}

age_warn <- function(..., class = "agecraft_warning", problem = NULL,
                     remedy = NULL, arg = NULL, call = age_diagnostic_call(),
                     counts = NULL, details = NULL) {
  text <- paste0(...)
  bullets <- c(if (is.null(arg)) "{text}" else "{.arg {arg}}: {text}",
               if (!is.null(details)) c("!" = "{details}"),
               if (!is.null(problem)) c(x = "{problem}"),
               if (!is.null(remedy)) c(i = "{remedy}"))
  cli::cli_warn(bullets, class = unique(c(class, "agecraft_warning")), call = call, counts = counts)
}

age_inform <- function(text) cli::cli_inform("{text}")

# Format only a small representative sample, never the complete input vector.
age_problem_values <- function(indices, values = NULL) {
  sample <- utils::head(indices, 5L)
  out <- paste0("Indices: ", paste(sample, collapse = ", "))
  if (!is.null(values)) {
    shown <- substr(as.character(values[sample]), 1L, 80L)
    out <- paste0(out, "; values: ", paste(shown, collapse = ", "))
  }
  if (length(indices) > length(sample)) {
    out <- paste0(out, "; ", length(indices) - length(sample), " more")
  }
  paste0(out, ".")
}
