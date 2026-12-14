#!/bin/sh
set -eu
root=benchmarks/elapsed_and_classification
sh "$root/acceptance.sh" > /tmp/agecraft-acceptance.log 2>&1
Rscript "$root/external.R" baseline /tmp/agecraft-elapsed-baseline > /tmp/agecraft-external-baseline.log 2>&1
Rscript "$root/external.R" optimized /tmp/agecraft-elapsed-optimized > /tmp/agecraft-external-optimized.log 2>&1
Rscript "$root/profiling/profile.R" optimized /tmp/agecraft-elapsed-optimized > /tmp/agecraft-profile-optimized.log 2>&1
Rscript "$root/profiling/memory.R" optimized /tmp/agecraft-elapsed-optimized >> /tmp/agecraft-profile-optimized.log 2>&1
for variant in baseline optimized; do
 for operation in classification elapsed; do
  /usr/bin/time -v -o "$root/results/peak_${variant}_${operation}.txt" Rscript "$root/peak.R" "$variant" "$operation" "/tmp/agecraft-elapsed-$variant"
 done
done
Rscript -e 'devtools::test()' > /tmp/agecraft-elapsed-full-tests.log 2>&1
Rscript -e 'devtools::check(document=FALSE, check_dir="/tmp/agecraft-elapsed-check")' > /tmp/agecraft-elapsed-check.log 2>&1
Rscript "$root/collect_validation.R"
Rscript "$root/verify_api.R" baseline /tmp/agecraft-elapsed-baseline
Rscript "$root/verify_api.R" optimized /tmp/agecraft-elapsed-optimized
