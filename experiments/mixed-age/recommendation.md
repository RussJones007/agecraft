# Recommendation

Prefer outcome **3: support mixed-unit intervals and schemes only**, through a
separate, explicit date-classification workflow while retaining the optimized
homogeneous age vector. This is an architectural direction for review, not
production implementation or authorization to merge.

The demonstrated benefit is exact whole-calendar/fixed-duration boundary
classification without fractional-year normalization or per-observation unit
storage. At one million shared-reference observations, native D took about
117 ms and allocated 12 MB, compared with 358 ms/704 MB for native-unit staging
and 668 ms/1.09 GB for materializing those coordinates into a mixed record vector.
The refreshed native and staged measurements come from separate runs and are exploratory. At ten million, native D took about 1.15 seconds/120 MB versus 6.82 seconds/7.04 GB for native-unit staging. The current
homogeneous fused path remains efficient in its simpler year-only control workload;
D does not replace it. D's benefit is support for a different scheme, with exact
anniversary rules and substantially lower allocation than staged mixed processing.

No general mixed representation fixes floating-point arithmetic, truncation of
source reports, or calendar ambiguity. Correctness depends on explicit semantics.
The illustrative boundary scheme passes both leap policies across a Gregorian
cycle, but arbitrary mixed schemes cannot be presumed valid independently of birth.
An eventual API must expose contextual validation and reject unresolved ordering.

For retaining original surveillance reports, separate value/unit columns already
support export, reporting-key grouping and joins. B raw rcrd is the best candidate
**if** a future demonstrated need justifies a single reporting column: about 9 MB
per million versus 12 MB for integer fields and 8 MB for homogeneous ages, with
field pairing preserved through vctrs operations. It still needs reporting versus
chronological ordering policy, cross-type casts, missing-unit policy, arithmetic,
full tidyverse integration and production diagnostics. Measured raw-record slicing is also efficient (about 2.9 ms for a half-vector subset at one million random units versus 35 ms for C). Relative to the existing named-numeric mixed reporting output, B raw reduces storage from about 16 MB to 9 MB per million while preserving completed reports. Those are demonstrated reasons to prefer B if a single reporting column is required. The unresolved general-operation requirements make
adopting a general class now harder to justify than retaining portable columns.
This is not a rejection of B's useful reporting capabilities.

A has the same raw payload as B but shifts synchronization into custom methods;
probes expose unsafe generic grouping/joins and broken row binding. C improves
homogeneous, concentrated and long-run storage, but decoding/recompression and
multiple storage invariants add work; its table binding can silently replace units.
The saved unit bytes do not justify introducing those risks into the existing age
class. Double/character codes use about twice the homogeneous numeric payload;
factors add no semantic benefit over integer dictionary codes in this experiment.

## Decision matrix

Ratings are qualitative evidence judgments, not a weighted numerical score.
Critical correctness is a gate: no architecture is endorsed for operations with
unresolved calendar semantics. All preserve compatibility **in this isolated
experiment**; production integration risks differ.

| Criterion / priority | A attributes | B record | C adaptive | D mixed boundaries |
|---|---|---|---|---|
| Numerical/calendar correctness / Critical | Explicit helpers safe; numeric fallbacks unsafe | Safe explicit comparisons; chronology restricted | Explicit helpers safe; fallback/binding unsafe | Demonstrated Date/whole-boundary subset; context required |
| Backward compatibility / Critical | Independent safe; subclass/unification risky | Independent sibling safe | Unified production age would be risky | Existing homogeneous path preserved |
| Maintainability / High | Many metadata-sensitive methods | Best general-vector candidate; semantic methods remain | Multiple modes and reconstruction paths | Small definitions; contextual validation remains necessary |
| Mixed interval support / High | Storage alone insufficient | Storage alone insufficient | Storage alone insufficient | Directly demonstrated |
| Additional processing / High | Source units preserved | Strong reporting identity/field pairing | Source units plus compression | Exact pediatric date classification |
| Execution performance / High | See measured constructor/operation grid | See grid; no blanket speed advantage | Compression scans/expansion measured | Native materially beats equivalent staged mixed scheme |
| Memory efficiency / High | Raw 9 MB/million | Raw 9, integer 12 MB/million | Near 8 MB for homogeneous/long runs | No observation unit payload; low classification allocation |
| Tidyverse / High | Unsafe binding/grouping/joins | Binding/filtering work; generic ordering/grouping/join restricted | Corrupted binding and unsafe fallbacks | Ordinary integer output; production group wrapper deferred |
| API simplicity / High | Looks numeric but unit rules differ | Honest reporting-vector invariant | One public type, complex internal invariants | Explicit birth/reference/definition workflow |
| Reuse / High | Conversion helpers | Conversion + vctrs record infrastructure | Conversion helpers; custom compression | Existing anniversary utilities + context-resolved ivs |
| ivs compatibility / High | No global chronological order | No global chronological order | No global chronological order | Fixed/context-resolved coordinates reusable |
| Implementation complexity / Medium | High protocol burden | Moderate storage, significant semantics | Highest storage-state burden | Moderate for bounded Date scope; high for unrestricted mixed schemes |

## Conditions for any later production work

Review and authorize the public scope first. D needs a reviewed definition schema,
contextual/global validation contract, Date/POSIXct policy, fractional-boundary
policy, fallback/diagnostics, provenance, scheme combination and standard assignment
output. Reuse production ivs intervals only after resolving an ordered coordinate.
Do not add a superclass, change existing age storage, or silently approximate mixed
calendar comparisons. Existing functions, version and main remain unchanged here.
