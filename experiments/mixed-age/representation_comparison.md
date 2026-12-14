# Storage and class design

All observation prototypes retain double values and canonical unit codes. No new
superclass or production abstraction is introduced. All experimental formal S3
classes carry the `agecraft_` prefix and are sourced locally, not exported.

| Representation | Payload at one million | Main benefit | Principal cost |
|---|---:|---|---|
| Existing homogeneous numeric | 8 MB | Optimized compute vector | One unit only |
| A numeric + raw attribute | 9 MB | Small heterogeneous payload | Every vector operation must synchronize metadata |
| A numeric + integer/factor | 12 MB | Conventional missing-code support | Four bytes per unit plus levels for factor |
| A numeric + double | 16 MB | No conversion of numeric codes | Wastes unit storage |
| A numeric + character | About 16 MB plus shared strings | Readable exchange | Pointer payload and string handling |
| B raw rcrd | 9 MB plus record overhead | Paired fields through vctrs | Raw has no NA; deliberate sentinel handling |
| B integer rcrd | 12 MB plus record overhead | Natural missing code | Extra 3 MB per million |
| C homogeneous scalar | 8 MB plus scalar metadata | Avoids repeated unit codes | Multiple internal modes |
| C long runs | 8 MB + run values/lengths | Compact runs | Decode/recompress on vector operations |
| C random units | About 9 MB | Raw fallback | Mode selection scan still costs time |
| D small boundary definition | Independent of observation count | Direct exact date classification | Context-specific validation and separate date API |

The existing mixed reporting output uses numeric values with character unit names: measured at about 16 MB per million. Converting those completed reports to B raw retains their reported values and labels in about 9 MB, with assertions in legacy-reporting.R. This is a real reporting-storage benefit, distinct from the 8 MB homogeneous baseline. It does not recover the fractions already discarded by age_auto_unit().

These are payload expectations, not substituted for actual measurement. See
memory_results.md and objects-audited.csv for measured object overhead and the
lobstr discrepancy. One byte is practical for seven units: codes 1..7 and 0 as
missing restoration sentinel leave ample capacity. An external dictionary must
be versioned rather than assuming code meanings forever. Missing source units
are rejected; a missing observation can retain its originally reported unit.

## Class relationships

**Subclass of age:** inherited methods assume one scalar unit. Merely adding a
per-element attribute cannot make conversions, comparison or restoration safe.
The deliberately invalid mock-up in dispatch-probes.R demonstrates inherited
conversion using the scalar year attribute despite heterogeneous code metadata.
A real subclass would need to override/audit the relevant inherited methods and
cross-type dispatch. It offers little method reuse beyond utilities.

**Sibling sharing private utilities:** B is a record sibling using the same
conversion and calendar algorithms. This gives an honest invariant boundary:
original reporting units belong to observations, while chronological conversion
is explicit. Constructors and extraction are small; equality, order, casts,
formatting and arithmetic policies still require deliberate methods. This is the
most plausible general reporting-vector architecture if a product need warrants it.

**Unified age with alternative storage:** scalar/raw/RLE modes could avoid a new
public type, but every existing method and serialized object assumption would
need review. Scalar numeric and record payloads have different vctrs base types;
a single tag does not solve common-type/cast dispatch. Adaptive compression within
a numeric vector also incurs synchronization obligations. The experiment shows
no need to impose that compatibility risk on the optimized homogeneous class.

**Independent class with explicit conversion:** B currently follows this choice.
It reuses functions, not inappropriate inheritance. Explicit conversion to
homogeneous age is easy after resolving unit semantics. Casts between raw/integer
record classes and automatic combination with homogeneous age are deliberately
not provided; they require a public promotion and loss policy. An eventual sibling
could share selected utilities without introducing a superclass.

## Complexity and synchronization

A's custom subset, concatenation and assignment methods work for their tested base
operations but do not establish full vctrs restoration. C's compact storage saves
payload for homogeneous vectors and long runs, but expansion and recompression
add scans and temporary allocation. The RLE selection heuristic compares payload bytes, not header overhead, so small objects can lose space even when the payload estimate favors RLE. Three-bit packing could theoretically hold seven codes plus a missing sentinel in 0.375 MB per million, versus 1 MB for raw, but would require specialized extraction/slicing and cannot be an ordinary equal-length rcrd field. That roughly 0.625 MB saving per million is not measured here and does not justify another prototype layer on the demonstrated evidence. Its successful class retention in bind_rows
conceals corrupted unit values. Complete A/C vector support would require most
of the same protocol work as B, with more invariants to maintain.

B raw fields are supported by new_rcrd and native slicing/binding/recycling.
The raw missing sentinel needs a small extraction policy. These are demonstrated
advantages over the minimal A/C implementations, not proof that B is production
ready. Its conservative chronology proxy blocks some dplyr grouping/join paths;
reporting order and chronological order must be separated explicitly. Keeping
value/unit columns is presently a simpler interoperability choice.

D avoids all per-observation unit storage for classification. It preserves the
existing homogeneous engine and changes only the small definition/input workflow.
Its mixed calendar boundaries need contextual validity; generic ivs methods cannot
operate on unresolved labels. Context-resolved ivs reuse is demonstrated rather
than replacing ivs or manufacturing a global duration approximation.
