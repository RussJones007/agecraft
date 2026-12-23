# Branch integration performance evidence

See `docs/branch_integration_0.1.0.9010.md` for interpretation and validation.
`benchmark.R` reuses the existing benchmark helper and mixed-unit workloads.
Run from the checkout root with a label, installed-library path and output stem:

```sh
Rscript benchmarks/branch-integration-0.1.0.9010/benchmark.R main /tmp/main-lib /tmp/main-1
Rscript benchmarks/branch-integration-0.1.0.9010/benchmark.R integrated /tmp/integrated-lib /tmp/integrated-1
Rscript benchmarks/branch-integration-0.1.0.9010/benchmark.R revision /tmp/revision-lib /tmp/revision-1
```

Repeat main/integrated in ABBA order, sequentially, using starting commits from
the report and optimized installed builds. The revision label runs mapping only.
The original-run summarizer names its temporary inputs explicitly; raw CSVs and
the equality result are retained here so the published comparison is reviewable.
All timed iterations include GC. Allocations measure R-visible cumulative bytes,
not peak RSS. No timing threshold is installed as a test.
