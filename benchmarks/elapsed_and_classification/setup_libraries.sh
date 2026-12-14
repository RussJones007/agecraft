#!/bin/sh
# Run from the optimization checkout root. Does not alter the original checkout.
set -eu
source_dir=$(mktemp -d /tmp/agecraft-elapsed-source.XXXXXX)
mkdir -p /tmp/agecraft-elapsed-baseline /tmp/agecraft-elapsed-optimized
git archive 93032cc88db3beae2ece27d69cc559cf38f78878 | tar -x -C "$source_dir"
R CMD INSTALL --preclean --library=/tmp/agecraft-elapsed-baseline "$source_dir"
R CMD INSTALL --preclean --library=/tmp/agecraft-elapsed-optimized .
printf 'Baseline source retained at %s\n' "$source_dir"
