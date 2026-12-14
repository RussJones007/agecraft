# Measured memory and allocations

Object sizes use utils::object.size() on materialized double values, including unit attributes. Decimal MB (1,000,000 bytes), not MiB. objects-audited.csv also retains lobstr::obj_size(). On this R/lobstr build, lobstr omits large numeric-vector unit attributes in some cases (A raw reads about 8 MB while object.size includes its 1 MB raw attribute). Treat that difference as a measurement limitation, not compression. Shared strings and dictionaries can be counted differently by these tools; neither value is process resident memory.

| distribution | representation | MB | relative_to_homogeneous |
|---|---|---|---|
| homogeneous | baseline | 8.0006 | 1.0000 |
| homogeneous | A_raw | 9.0007 | 1.1250 |
| homogeneous | A_integer | 12.0010 | 1.5000 |
| homogeneous | A_double | 16.0010 | 1.9999 |
| homogeneous | A_character | 16.0010 | 1.9999 |
| homogeneous | A_factor | 12.0020 | 1.5001 |
| homogeneous | B_raw | 9.0008 | 1.1250 |
| homogeneous | B_integer | 12.0010 | 1.5000 |
| homogeneous | C_adaptive | 8.0007 | 1.0000 |
| 95pct_year | baseline | 8.0006 | 1.0000 |
| 95pct_year | A_raw | 9.0007 | 1.1250 |
| 95pct_year | A_integer | 12.0010 | 1.5000 |
| 95pct_year | A_double | 16.0010 | 1.9999 |
| 95pct_year | A_character | 16.0010 | 2.0000 |
| 95pct_year | A_factor | 12.0020 | 1.5001 |
| 95pct_year | B_raw | 9.0008 | 1.1250 |
| 95pct_year | B_integer | 12.0010 | 1.5000 |
| 95pct_year | C_adaptive | 8.7786 | 1.0972 |
| equal | baseline | 8.0006 | 1.0000 |
| equal | A_raw | 9.0007 | 1.1250 |
| equal | A_integer | 12.0010 | 1.5000 |
| equal | A_double | 16.0010 | 1.9999 |
| equal | A_character | 16.0010 | 2.0000 |
| equal | A_factor | 12.0020 | 1.5001 |
| equal | B_raw | 9.0008 | 1.1250 |
| equal | B_integer | 12.0010 | 1.5000 |
| equal | C_adaptive | 9.0007 | 1.1250 |
| random | baseline | 8.0006 | 1.0000 |
| random | A_raw | 9.0007 | 1.1250 |
| random | A_integer | 12.0010 | 1.5000 |
| random | A_double | 16.0010 | 1.9999 |
| random | A_character | 16.0010 | 2.0000 |
| random | A_factor | 12.0020 | 1.5001 |
| random | B_raw | 9.0008 | 1.1250 |
| random | B_integer | 12.0010 | 1.5000 |
| random | C_adaptive | 9.0007 | 1.1250 |
| runs | baseline | 8.0006 | 1.0000 |
| runs | A_raw | 9.0007 | 1.1250 |
| runs | A_integer | 12.0010 | 1.5000 |
| runs | A_double | 16.0010 | 1.9999 |
| runs | A_character | 16.0010 | 2.0000 |
| runs | A_factor | 12.0020 | 1.5001 |
| runs | B_raw | 9.0008 | 1.1250 |
| runs | B_integer | 12.0010 | 1.5000 |
| runs | C_adaptive | 8.0014 | 1.0001 |
| epidemiologic | baseline | 8.0006 | 1.0000 |
| epidemiologic | A_raw | 9.0007 | 1.1250 |
| epidemiologic | A_integer | 12.0010 | 1.5000 |
| epidemiologic | A_double | 16.0010 | 1.9999 |
| epidemiologic | A_character | 16.0010 | 2.0000 |
| epidemiologic | A_factor | 12.0020 | 1.5001 |
| epidemiologic | B_raw | 9.0008 | 1.1250 |
| epidemiologic | B_integer | 12.0010 | 1.5000 |
| epidemiologic | C_adaptive | 8.7661 | 1.0957 |

## Existing mixed reporting output

| n | legacy_named_numeric_bytes | B_raw_bytes |
|---|---|---|
| 1000 | 16376 | 9848 |
| 100000 | 1600400 | 900850 |
| 1000000 | 16000000 | 9000800 |

The existing age_auto_unit output stores completed ages with per-element unit names. Raw records retain the same reported values and units in about 9 MB versus 16 MB for the named numeric output at one million. Assertions verify this conversion preserves the already-completed report; it cannot restore discarded fractions.

The homogeneous baseline stores less information. Ratios quantify the cost of retaining original units, not equivalent output semantics. Character unit vectors use pointers to shared strings; their per-element pointer payload is still eight bytes on this machine. Factors use integer codes and levels. Raw codes require one byte; integer codes four; double codes eight.

Adaptive homogeneous vectors approach the baseline object size. RLE is useful for long contiguous runs, but random low-cardinality labels still need per-element codes. This prototype scans and may expand codes during construction/subsetting; object size savings do not establish execution savings.

timings.csv and supplement.csv report bench aggregate allocated_bytes and GC counts. These include result and temporary R allocations. Object size and allocated bytes answer different questions; subtracting object sizes is not a reliable peak-memory estimate. Native malloc allocations are not comprehensively tracked by R's allocator. Peak RSS and simultaneous-process memory were not measured. No peak-memory claim is made.

See memory.svg for object-size scaling and allocation.svg for operation allocation at one million observations. Three measured iterations retain GC events; allocations are profiled by bench separately from timed iterations. C++ direct classification produces one integer result vector and no per-observation intermediate age vectors; staged routes retain several native-unit coordinates. Inspect the allocation rows for absolute differences.
