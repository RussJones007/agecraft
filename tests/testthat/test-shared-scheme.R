# Fixture adapters keep coordinate construction out of behavioral contracts.
scheme_contract <- function(fixture) {
  make <- fixture$make
  g <- fixture$intervals
  s <- make(g(c(0, 5), c(5, 10)))
  expect_true(is.list(s))
  expect_equal(length(s$intervals), 2L)
  expect_true(summary(s)$complete)
  expect_false(has_overlaps(s))
  expect_error(make(g(numeric(), numeric())))
  expect_error(make(g(c(0, NA), c(5, NA))))
  bad <- g(c(0, 5), c(5, 10))
  names(bad) <- c('same', 'same')
  expect_error(make(bad), 'unique nonblank')
  for (overlap in c(FALSE, TRUE)) {
    for (complete in c(FALSE, TRUE)) {
      x <- make(
        g(c(0, if (overlap) 4 else 5), c(5, 10)),
        allow_overlap = TRUE,
        domain = c(0, if (complete) 10 else 12)
      )
      expect_identical(summary(x)$complete, complete)
      expect_identical(has_overlaps(x), overlap)
    }
  }
  for (bounds in list(list(c(0, 0), c(10, 10)), list(c(0, 2), c(10, 5)))) {
    x <- make(g(bounds[[1]], bounds[[2]]), allow_overlap = TRUE)
    expect_true(has_overlaps(x))
    expect_true(summary(x)$complete)
  }
  expect_error(make(s$intervals, verified = TRUE), 'require source')
  expect_error(make(s$intervals, source = ''), 'nonblank')
  original <- serialize(s, NULL)
  expect_error(s$id <- '!invalid')
  expect_identical(serialize(s, NULL), original)
  edited <- s
  edited$notes <- 'A note'
  expect_null(edited$derived_from)
  edited$domain <- c(0, 12)
  expect_identical(edited$derived_from$id, s$id)
  expect_false(edited$verified)
  expect_false(edited$complete)
  expect_identical(class(edited), class(s))
  expect_identical(unserialize(serialize(edited, NULL)), edited)
  fixture$boundaries(s)
}

test_that('age schemes satisfy reusable scheme contracts', {
  scheme_contract(list(
    make = function(intervals, ...) {
      age_scheme(intervals, 'contract', 'Contract', ..., warn_overlap = FALSE, warn_incomplete = FALSE)
    },
    intervals = function(start, end) {
      x <- age_interval(start, end, unit = 'year')
      names(x) <- paste0('category', seq_along(x))
      x
    },
    boundaries = function(s) {
      x <- suppressWarnings(categorize_age(age(c(0, 5, 10, NA)), by = s))
      expect_identical(as.integer(x), c(1L, 2L, NA_integer_, NA_integer_))
    }
  ))
})

test_that('shared coverage retains Date coordinates', {
  start <- as.Date(c('2000-01-01', '2000-01-05'))
  end <- as.Date(c('2000-01-03', '2000-01-10'))
  g <- ivs::iv(start, end)
  # Only a typed iv fixture; no calendar scheme class or numeric overlap worker.
  coverage <- interval_scheme_coverage(g, NULL, function(x) FALSE)
  expect_s3_class(coverage$domain, 'Date')
  expect_identical(coverage$domain, c(start[1], end[2]))
  expect_identical(ivs::iv_start(coverage$gaps), end[1])
  expect_identical(ivs::iv_end(coverage$gaps), start[2])
  expect_false(coverage$covered)
  explicit <- interval_scheme_coverage(g, c(start[1] - 1, end[2] + 1), function(x) FALSE)
  expect_s3_class(ivs::iv_start(explicit$gaps), 'Date')
  expect_error(age_scheme(g, 'dates', 'Dates'), 'age_interval')
  expect_error(
    age_scheme(get_age_scheme('cdc_ilinet_2025')$intervals, 'dates', 'Dates', domain = c(start[1], end[2])),
    'numeric bounds'
  )
})

test_that('serialized schemes preserve metadata and behavior', {
  s <- get_age_scheme("cdc_ilinet_2025")
  path <- tempfile(fileext = ".rds")
  on.exit(unlink(path))
  saveRDS(s, path)
  restored <- readRDS(path)
  expect_identical(restored, s)
  expect_identical(summary(restored), summary(s))
  expect_identical(as.data.frame(restored), as.data.frame(s))
  expect_identical(utils::toBibtex(restored), utils::toBibtex(s))
  ages <- age(c(0, 1, 20, NA))
  expect_identical(categorize_age(ages, by = restored), categorize_age(ages, by = s))
})

test_that('new parent dispatch preserves concrete behavior and scalar storage', {
  s <- get_age_scheme('cdc_ilinet_2025')
  expect_identical(class(s), c('agecraft_scheme', 'agecraft_interval_scheme'))
  expect_false(inherits(s, 'ivs_iv'))
  expect_false(inherits(s, 'vctrs_vctr'))
  expect_identical(s[[1]], s$intervals)
  expect_identical(s[1], unclass(s)[1])
  expect_identical(utils::toBibtex(s), toBibtex.agecraft_interval_scheme(s))
  expect_identical(has_overlaps(s), has_overlaps.agecraft_interval_scheme(s))
  expect_identical(getS3method('print', 'agecraft_scheme'), print.agecraft_scheme)
  for (setter in list(
    function(x) {
      x$notes <- 'note'
      x
    },
    function(x) {
      x[['notes']] <- 'note'
      x
    },
    function(x) {
      x['notes'] <- list('note')
      x
    }
  )) {
    out <- setter(s)
    expect_identical(class(out), class(s))
    expect_identical(out$notes, 'note')
  }
  expect_identical(unserialize(serialize(s, NULL)), s)
  expect_error(
    interval_scheme_assess(structure(unclass(s), class = 'agecraft_interval_scheme')),
    'no applicable method'
  )
})

test_that('public exports and signatures match the pre-change snapshot', {
  baseline <- readRDS(test_path('fixtures', 'scheme-baseline-api.rds'))
  names(baseline$age_scheme)[names(baseline$age_scheme) == 'type'] <- 'allow_overlap'
  baseline$age_scheme$allow_overlap <- FALSE
  fields <- as.list(baseline$age_scheme)
  names(fields)[names(fields) == "organization"] <- "provenance"
  fields <- append(fields, list(publication_date = NULL), after = match("version", names(fields)))
  baseline$age_scheme <- as.pairlist(fields)
  baseline$validate_age_scheme <- NULL
  baseline$group_intervals <- NULL
  baseline$scheme_intervals <- NULL
  baseline$age_schemes <- NULL
  baseline["list_age_schemes"] <- list(NULL)
  # Apply the intentional grouping API changes to the historical snapshot.
  names(baseline$age_interval)[names(baseline$age_interval) == 'breaks'] <- 'by'
  baseline$age_interval <- as.pairlist(c(as.list(baseline$age_interval), list(lower = 0, upper = 80)))
  baseline$age <- as.pairlist(alist(x = double(), end = Sys.Date(), unit = "year", ... = ))
  # Apply the intentional argument-naming refinement to the historical snapshot.
  baseline$age_interval_to_char <- as.pairlist(alist(
    intervals = ,
    sep = get_symbols(intervals)[["sep"]] %||% "-",
    above = get_symbols(intervals)[["above"]] %||% " +",
    below = get_symbols(intervals)[["below"]] %||% "0",
    all_ages = "All"
  ))
  baseline$valid_age_interval_symbol <- as.pairlist(alist(labels = ))
  baseline$age_group <- as.pairlist(alist(x = character(), by = age_interval(by = 10, above = " +"), ... = ))
  names(baseline)[names(baseline) == "age_intervals"] <- "interval_definitions"
  baseline$categorize_age <- as.pairlist(alist(ages = , by = age_interval(by = 10, above = " +")))
  baseline$age_cat$upper <- 80
  baseline$age.cat$.upper <- 80
  baseline$map_age_intervals <- as.pairlist(alist(source = , target = , unit = NULL))
  exports <- sort(setdiff(getNamespaceExports('agecraft'), c('mixed_age_scheme', 'is_mixed_age_scheme')))
  expect_identical(exports, sort(names(baseline)))
  for (n in exports) {
    x <- getExportedValue('agecraft', n)
    expect_identical(if (is.function(x)) formals(x) else NULL, baseline[[n]], info = n)
  }
})

test_that('definition keys preserve coordinate identity', {
  s <- get_age_scheme('cdc_ilinet_2025')
  expect_identical(interval_scheme_definition(s)$coordinate_class, 'agecraft_scheme')
  expect_identical(interval_scheme_definition(s)$definition, age_scheme_definition(s))
  g <- ivs::iv(as.Date('2000-01-01'), as.Date('2001-01-01'))
  data <- unclass(s)
  data$intervals <- g
  expect_error(interval_scheme_definition(s, data), 'age_interval')
  expect_error(vctrs::vec_ptype_common(s$intervals, g))
})

test_that('parent methods inherit without calling age validators directly', {
  s <- get_age_scheme('cdc_ilinet_2025')
  class(s) <- 'agecraft_interval_scheme'
  # Stand-in extension hooks test dispatch independently of a second domain class.
  calls <- 0L
  local_mocked_bindings(
    interval_scheme_assess = function(x) {
      calls <<- calls + 1L
      list(overlaps = FALSE, covered = TRUE, domain_inferred = TRUE, gaps = ivs::iv(numeric(), numeric()))
    },
    interval_scheme_definition_key = function(x, data) {
      list(
        start = ivs::iv_start(data$intervals),
        end = ivs::iv_end(data$intervals),
        labels = names(data$intervals),
        domain = data$domain,
        allow_overlap = data$allow_overlap
      )
    }
  )
  expect_s3_class(utils::toBibtex(s), 'Bibtex')
  expect_false(has_overlaps(s))
  for (setter in list(
    function(x) {
      x$notes <- 'Inherited'
      x
    },
    function(x) {
      x[['notes']] <- 'Inherited'
      x
    },
    function(x) {
      x['notes'] <- list('Inherited')
      x
    }
  )) {
    out <- setter(s)
    expect_identical(out$notes, 'Inherited')
    expect_identical(class(out), 'agecraft_interval_scheme')
  }
  expect_identical(calls, 8L)
})

test_that('shared definition envelopes preserve typed keys', {
  local_mocked_bindings(interval_scheme_definition_key = function(x, data) data)
  dates <- as.Date(c('2000-01-01', '2001-01-01'))
  x <- structure(list(), class = 'private_fixture')
  key <- interval_scheme_definition(x, list(start = dates, domain = dates))
  expect_identical(key$definition$start, dates)
  expect_identical(key$definition$domain, dates)
  y <- structure(list(), class = 'other_private_fixture')
  expect_false(identical(key, interval_scheme_definition(y, list(start = dates, domain = dates))))
})

test_that('typed coverage workers distinguish overlap from completeness', {
  origin <- as.Date('2000-01-01')
  pairwise <- function(x) {
    starts <- ivs::iv_start(x)
    ends <- ivs::iv_end(x)
    pairs <- utils::combn(seq_along(x), 2L)
    any(
      starts[pairs[1, ]] < ends[pairs[2, ]] &
        starts[pairs[2, ]] < ends[pairs[1, ]]
    )
  }
  for (overlap in c(FALSE, TRUE)) {
    for (complete in c(FALSE, TRUE)) {
      g <- ivs::iv(origin + c(0, if (overlap) 4 else 5), origin + c(5, 10))
      domain <- origin + c(0, if (complete) 10 else 12)
      out <- interval_scheme_coverage(g, domain, pairwise)
      expect_identical(out$overlaps, overlap)
      expect_identical(out$covered, complete)
      expect_identical(out$domain, domain)
      expect_s3_class(ivs::iv_start(out$gaps), 'Date')
    }
  }
})
