# Processing and interoperability

Mixed-unit storage preserves originally reported units for neonatal/infant records,
pediatric surveillance, vital statistics and heterogeneous imports. It lets analysts
count unusual unit labels, review reporting practices and export original measures
without converting everything to years. It cannot recover within-unit fractions
from completed source reports or prove that a reported age agrees with a birth date.
Such checks need dates and a stated rounding policy.

`mixed_columns()` and `from_columns()` demonstrate lossless value/unit exchange
for supported canonical units. `dispatch-probes.R` demonstrates reporting counts
and joins using both columns as keys. Grouping by unit and summarizing native values
is meaningful; a mean over days, months and years is not defined without explicit
normalization. With exact fixed normalization, existing age summaries/classification
can be reused; calendar normalization retains the approximation guard.

| Operation | A attributes | B record | C adaptive | D boundary definition |
|---|---|---|---|---|
| Subset | Explicit synchronization method | vctrs fields stay paired | Decode and recompress | Small definition only |
| Concatenate/assign | Custom base methods | vctrs infrastructure | Needs more methods; table bind can corrupt units | Revalidate combined coverage in context |
| Recycle | Needs synchronized reconstruction | vctrs | Needs synchronized reconstruction | Date wrapper uses vctrs sizes |
| Reporting equality | Generic numeric path unsafe | Explicit value + unit proxy | Numeric path unsafe | Definition identity only |
| Duration comparison | Explicit helper | Explicit helper | Explicit helper | Fixed or birth-resolved coordinates |
| Sort/min/max | Explicit normalization/context | Generic order rejected | Generic numeric sort unsafe | Resolve before ivs order |
| Missing observations | Numeric NA + valid unit | Fields, raw sentinel repaired on extraction | Numeric NA + compact code | Missing dates produce NA assignments |
| Format/export | Separate columns | Record formatter, pillar | Separate columns | Labels retain both endpoint units |

The exact probe outcomes are in results/tidyverse.csv; results/operations.csv also tests sort, extrema, means, relational/equality operators, missingness, normalized classification and unit-specific aggregation. Tibble, mutate, filtering,
enframe, pack/unpack and round-trip columns work in the tested B workflow. Row
binding preserves fields. Raw and integer code records both require a policy for
missing-unit restoration; raw 0 and integer NA are mapped to a placeholder year
only for otherwise missing rows. This is not evidence that missing source units
are valid input: validated constructors reject them.

B's conservative comparison proxy errors for chronological ordering. In the
installed dplyr/vctrs versions, arrange, group_by/summarise and left_join can request
ordering and therefore error even though record equality is defined. Defining a
reporting-key order could enable these workflows, but it must be clearly distinct
from chronological order. Separate value/unit columns already support reporting
counts and joins without that overload. Missing values use a collapsed equality key for vctrs missingness, while their stored original units remain available in separate columns. The prototype does not silently invent a
calendar total order to make these operations run.

A/C probes show why successful execution alone is insufficient. Numeric fallback
can merge different reporting units in grouping/joins or sort by magnitudes while
ignoring units. A bind_rows desynchronizes metadata lengths. C bind_rows can retain
a class while replacing all unit codes with years. These are rejected probe
outcomes, not supported functionality. A full A/C implementation needs vctrs
proxy/restore, common-type/cast, replacement, missingness and operation methods;
compact storage does not remove those responsibilities. Base `[[`, repetition and
arbitrary attribute mutation are outside these minimal prototypes' contracts.

The existing homogeneous age class remains the appropriate compute column after
explicit normalization. No prototype changes its S3 dispatch, ivs representation,
ordered-factor assignments, dependency contracts or production APIs.
