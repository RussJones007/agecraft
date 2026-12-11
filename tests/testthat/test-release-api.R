test_that("the reviewed 0.1.0 public API remains frozen during release preparation", {
  expected <- readRDS(test_path("fixtures", "release-api-0.1.0.rds"))
  exports <- sort(getNamespaceExports("agecraft"), method = "radix")
  expect_identical(exports, expected$exports)
  signatures <- lapply(exports, function(n) formals(getExportedValue("agecraft", n)))
  names(signatures) <- exports
  expect_identical(signatures, expected$formals)
  methods <- getNamespaceInfo("agecraft", "S3methods")[, 1:3, drop = FALSE]
  methods <- unname(methods[order(methods[, 1], methods[, 2], methods[, 3], method = "radix"), , drop = FALSE])
  expect_identical(methods, expected$s3_methods)
  method_names <- sort(unique(methods[, 3]), method = "radix")
  method_formals <- lapply(method_names, function(n) formals(get(n, asNamespace("agecraft"))))
  names(method_formals) <- method_names
  expect_identical(method_formals, expected$method_formals)
  g <- age_interval(0, Inf, unit = "year")
  names(g) <- "All ages"
  hierarchies <- lapply(list(age = age(), age_interval = age_interval(),
                            age_group = age_group(character(), age_interval()),
                            age_scheme = age_scheme(g, "audit", "Audit")), class)
  expect_identical(hierarchies, expected$class_hierarchy)
  data_names <- unname(utils::data(package = "agecraft")$results[, "Item"])
  expect_identical(sort(data_names, method = "radix"),
                   sort(names(expected$data), method = "radix"))
  for (n in names(expected$data)) {
    expect_identical(getExportedValue("agecraft", n), expected$data[[n]])
  }
})

test_that("table workflows retain class definitions and validate incompatible binding", {
  skip_if_not_installed("tibble")
  skip_if_not_installed("dplyr")
  a <- age(c(0.5, 7, NA), "year")
  bands <- age_interval(breaks = c(0, 5, 18, Inf), unit = "year")
  names(bands) <- c("Preschool", "School", "Adult")
  observed <- age_interval(c(0, 5, NA_real_), c(1, 10, NA_real_), unit = "year")
  grouped <- categorize_age(a, by = bands)
  df <- data.frame(id = 1:3, age = a, interval = observed, category = grouped)
  for (column in c("age", "interval", "category")) {
    expect_identical(tibble::as_tibble(df)[[column]], df[[column]])
    expect_identical(dplyr::filter(df, id != 2)[[column]], df[[column]][c(1, 3)])
    expect_identical(dplyr::arrange(df, dplyr::desc(id))[[column]], df[[column]][3:1])
    expect_identical(vctrs::vec_rbind(df, df)[[column]], c(df[[column]], df[[column]]))
    expect_identical(dplyr::bind_rows(df, df)[[column]], c(df[[column]], df[[column]]))
  }
  expect_identical(dplyr::mutate(df, age = age + 1)$age, a + 1)
  summary <- dplyr::summarise(dplyr::group_by(df, category), count = dplyr::n(), .groups = "drop")
  expect_identical(group_intervals(summary$category), bands)
  wrong <- df
  wrong$age <- age(c(0.5, 7, NA), "day")
  expect_error(vctrs::vec_rbind(df, wrong), "incompatible units")
  expect_error(dplyr::bind_rows(df, wrong), "incompatible units")
  wrong <- df
  names(bands) <- c("Different", "School", "Adult")
  wrong$category <- categorize_age(a, by = bands)
  expect_error(vctrs::vec_rbind(df, wrong), "definitions|matching|same")
  expect_identical(unserialize(serialize(df, NULL)), df)
})
