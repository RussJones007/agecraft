# Mixed-unit scheme performance

Run `Rscript benchmarks/mixed-unit-scheme/benchmark.R` from the checkout root.
Requires the development-only bench package; no new package dependency is added.

Synthetic paired comparisons use identical normalized day bands and assert
classification output equality at every size. `results.csv` records medians,
minimum times, R allocations, iteration and garbage-collection counts.
`object-sizes.csv` uses base object.size. Session information and the exact saved
conversion policy accompany the measurements. The final run was isolated from
package checks/test runs; GC still causes timing variability. Construction
compares preexisting ordinary intervals against parsing/converting mixed source
bands, so it includes the intentional extra work. Validation runs cover each
class's full contract.

See [the implementation report](../../docs/mixed_unit_scheme.md) for the
architecture choice, interpretation, limitations and results table. No timing
thresholds are imposed on tests.
