test_that('overlap permission is a strict logical independent of completeness', {
  g <- age_interval(c(0, 5), c(5, 10), unit = 'year')
  names(g) <- c('A', 'B')
  for (bad in list(NA, logical(), c(TRUE, FALSE), 0, 1, 'FALSE', 'partition', NULL)) {
    expect_error(age_scheme(g, 'policy', 'Policy', allow_overlap = bad),
                 'allow_overlap must be TRUE or FALSE')
  }
  expect_identical(formals(age_scheme)$allow_overlap, FALSE)
  expect_false('type' %in% names(formals(age_scheme)))
  expect_error(age_scheme(g, 'policy', 'Policy', type = 'partition'), 'unused argument')
  for (allowed in c(FALSE, TRUE)) for (complete in c(FALSE, TRUE)) {
    s <- age_scheme(g, 'policy', 'Policy', allow_overlap = allowed,
      domain = c(0, if (complete) 10 else 12), warn_incomplete = FALSE)
    expect_identical(s$allow_overlap, allowed)
    expect_identical(s$complete, complete)
    info <- summary(s)
    expect_identical(info$allow_overlap, allowed)
    expect_identical(info$complete, complete)
    expect_false(any(c('type', 'covered') %in% names(info)))
    expect_false('type' %in% names(s))
    saved <- serialize(s, NULL)
    expect_error(s$allow_overlap <- NA, 'allow_overlap')
    expect_identical(serialize(s, NULL), saved)
  }
  overlap <- age_interval(c(0, 4), c(5, 10), unit = 'year')
  names(overlap) <- c('A', 'B')
  s <- age_scheme(overlap, 'policy', 'Policy', allow_overlap = TRUE, warn_overlap = FALSE)
  saved <- serialize(s, NULL)
  expect_error(s$allow_overlap <- FALSE, 'must not overlap')
  expect_identical(serialize(s, NULL), saved)
  expect_true(is.logical(list_age_schemes()$allow_overlap))
  expect_false('type' %in% names(list_age_schemes()))
})

test_that('saved development policies are read quietly and upgraded only on edits', {
  for (old_policy in c('partition', 'classification')) {
    current <- get_age_scheme('cdc_ilinet_2025')
    old <- unclass(current)
    names(old)[names(old) == 'allow_overlap'] <- 'type'
    old$type <- old_policy
    class(old) <- class(current)
    saved <- serialize(old, NULL)
    expect_identical(validate_age_scheme(old), old)
    expect_identical(summary(old)$allow_overlap, old_policy == 'classification')
    expect_false('covered' %in% names(summary(old)))
    expect_identical(print(old), old)
    expect_match(format(old), paste0('allow_overlap=', old_policy == 'classification'), fixed = TRUE)
    expect_identical(attr(as.data.frame(old), 'scheme_metadata')$allow_overlap,
                     old_policy == 'classification')
    expect_identical(serialize(old, NULL), saved)
    expect_error(old$type <- 'classification', 'known scheme fields')
    edited <- old; edited$notes <- 'Description'
    expect_identical(edited$allow_overlap, old_policy == 'classification')
    expect_false('type' %in% names(edited))
    expect_null(edited$derived_from)
    expect_identical(class(edited), class(old))
    expect_identical(unserialize(serialize(edited, NULL)), edited)
    changed <- old
    changed$allow_overlap <- old_policy != 'classification'
    expect_identical(changed$derived_from$id, old$id)
    expect_false(changed$verified)
  }
})
