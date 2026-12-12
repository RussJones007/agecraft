# Shared scheme implementation baseline and plan

Production baseline: `389fe0a37263a05ccd81f33b17ae801825c011bf` (local and
origin/main after fetch). Review: `fc791885688e27e59e5aac4997d71078f9cf3400`.
Implementation branch: `architecture/shared-scheme`. Starting tree clean.
Review retained at `docs/BIRTH_COHORT_ARCHITECTURE_REVIEW.md`.

Current workers: age_scheme_assess, age_scheme_coverage, age_scheme_update,
age_scheme_definition. Public scheme APIs retain their current names.
Historical scheme_groups -> scheme_intervals (age_intervals is the common
accessor); age_group interval constructor -> age_interval (age_group now means
assignments); validate_age_group -> validate_age_interval;
compare_age_groups -> compare_age_intervals; age_cat_iv -> categorize_age.
Historical age_scheme S3 tag -> agecraft_scheme. No aliases will be restored.

Milestones: baseline; shared assessment and typed coverage; shared transactions
and citation; superclass and legacy forwarding; reusable contracts and paired
benchmarks; documentation and final checks. Each gets its own tested commit.
Only intentional representation difference is the new parent tag on construction.
Existing objects remain unchanged on inspection and retain their class on edits.
No interval/group parent, cohort class, policy rename, or bare-ivs change.

Baseline serialized fixtures and outputs precede production edits. Benchmarks use
the existing bench helper, 15 warmed iterations, 100,000 observations/20 bands.
