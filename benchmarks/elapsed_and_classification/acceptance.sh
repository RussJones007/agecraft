#!/bin/sh
set -eu
root=benchmarks/elapsed_and_classification
Rscript "$root/acceptance.R" baseline /tmp/agecraft-elapsed-baseline 1
Rscript "$root/acceptance.R" optimized /tmp/agecraft-elapsed-optimized 1
Rscript "$root/acceptance.R" optimized /tmp/agecraft-elapsed-optimized 2
Rscript "$root/acceptance.R" baseline /tmp/agecraft-elapsed-baseline 2
