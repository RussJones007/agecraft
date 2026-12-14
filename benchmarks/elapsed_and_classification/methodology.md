# Measurement methods

The starting production revision is local main `93032cc` (0.1.0.9005).
The mixed-age branch is separate experimental work, not part of this baseline.
No main commits postdate that development version at the start of this study.
Historical comparative figures are context supplied in the task. A filesystem
search did not locate comparative_summary.md, comparative_performance.md, or
comparative_methodology.md. The two similarly named reports under
experiments/mixed-age concern a different investigation. Original comparative
scripts beyond the untracked pilot directory were unavailable; this study reuses
the tracked benchmark helpers, fixtures, search prototype and prior reports.
It cannot claim exact reproduction of the unavailable external study.

Inputs use seed 20261214 and are generated outside timed calls. Public workflows
include validation, metadata and dispatch. Each case has three warmups and fifteen
GC-inclusive repetitions (five at ten million). Median, quartiles, throughput,
R-visible cumulative allocation and GC counts/rates are saved in CSV. Allocation
is not peak RSS. Selected separate-process runs measure maximum resident set
size with /usr/bin/time; these include interpreter, libraries and fixtures.
Stage timings are separate calls and are not additive percentages of total time.
Rprof samples are descriptive and include profiler overhead.

Scalability covers 100 through ten million rows. Full scenario coverage is capped
at one million to keep overlapping membership output practical; ten million covers
all five elapsed units/three returns and conventional classification. Scenarios
include scalar and varying references, Date and POSIXct, sorted/unsorted/repeated
ages, boundaries, missing observations, irregular bounds, gaps and overlap.
Category count varies independently: 3, 5, 11, 22, 111 and 1000. These synthetic
schemes represent broad, pediatric-sized, ten-year, five-year and individual-year
complexity; they are not published clinical definitions.

The long sweep runs in fixed order for reproducibility and incremental resume.
It is screening evidence; selected acceptance cases run in fresh processes in
both variant orders to address temporal drift. External algorithms return less
metadata and are explicitly labeled. Units/calendar meanings are checked before
comparing values. No timing threshold is used as a correctness test.

Benchmark scripts require installed development packages already available on this
host. Runtime dependencies and public signatures are unchanged. Source artifacts
from previous investigations remain untouched.
