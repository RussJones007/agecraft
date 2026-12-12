# Observed generic behavior

The example vectors contain fractional age values, two named category intervals, and a missing observation. The scheme is a single reusable definition. See observations.csv for exact expressions and complete output. An error can be the correct outcome of an unsupported operation; successful list behavior is not an analytical scheme method. Base coercers are explicitly qualified, separately from generics-package probes.

| Operation | age | age_interval | age_group | age_scheme |
| --- | --- | --- | --- | --- |
| `print` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | age_scheme |
| `format` | character | character | character | character |
| `summary` | Error: `summary.age()` not implemented. | numeric | integer | summary_age_scheme |
| `as.character` | character | character | character | character |
| `as.numeric` | numeric | Error: Can't convert `x` <age_interval [year]> to <double>. | numeric | Error: 'list' object cannot be coerced to type 'double' |
| `as.double` | numeric | Error: Can't convert `x` <age_interval [year]> to <double>. | numeric | Error: 'list' object cannot be coerced to type 'double' |
| `as.integer` | integer | integer | integer | Error: 'list' object cannot be coerced to type 'integer' |
| `as.factor` | factor | factor | age_group/ordered/factor | Error: unimplemented type 'list' in 'orderVector1' |
| `as.ordered` | ordered/factor | ordered/factor | age_group/ordered/factor | Error: unimplemented type 'list' in 'orderVector1' |
| `generic.factor` | Error: Can't convert `x` <age (year)> to <factor<>>. | factor | factor | Error: unimplemented type 'list' in 'orderVector1' |
| `generic.ordered` | Error: Can't convert `x` <age (year)> to <ordered<>>. | ordered/factor | ordered/factor | Error: unimplemented type 'list' in 'orderVector1' |
| `as.data.frame` | data.frame | data.frame | data.frame | data.frame |
| `names` | c("one", "two", "unknown") | c("Young", "Older") | c("one", "two", "unknown") | c("intervals", "id", "name", "type", "domain", "complete", "purpose",  "organization", "source" |
| `units` | Error: no applicable method for 'units' applied to an object of class "c('age', 'vctrs_vctr', 'double')" | Error: no applicable method for 'units' applied to an object of class "c('age_interval', 'ivs_iv', 'vctrs_rcrd', 'vctrs_vctr')" | Error: no applicable method for 'units' applied to an object of class "c('age_group', 'ordered', 'factor')" | Error: no applicable method for 'units' applied to an object of class "age_scheme" |
| `levels` | NULL | NULL | c("Young", "Older") | NULL |
| `slice` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | list |
| `extract` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr |
| `c` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | list |
| `rep` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | list |
| `length` | 3L | 2L | 3L | 14L |
| `unique` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | ordered/factor | list |
| `duplicated` | logical | logical | logical | logical |
| `anyDuplicated` | logical | logical | integer | integer |
| `is.na` | logical | logical | logical | logical |
| `anyNA` | logical | logical | logical | logical |
| `sort` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | Error: unimplemented type 'list' in 'greater' |
| `order` | integer | integer | integer | Error: unimplemented type 'list' in 'greater' |
| `min` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | ordered/factor | Error: invalid 'type' (list) of argument |
| `max` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | ordered/factor | Error: invalid 'type' (list) of argument |
| `mean` | age/vctrs_vctr/double | Error: `vec_math.age_interval()` not supported. | numeric; warning | numeric; warning |
| `median` | age/vctrs_vctr/double | Error: `median.age_interval()` not implemented. | Error: need numeric data | Error: 'x' must be atomic |
| `sum` | Error: This mathematical operation is not defined for ages; use as.numeric() | Error: `vec_math.age_interval()` not supported. | Error: 'sum' not defined for ordered factors | Error: invalid 'type' (list) of argument |
| `plus` | age/vctrs_vctr/double | Error: <age_interval [year]> + <double> is not permitted | logical; warning | Error: non-numeric argument to binary operator |
| `equal` | logical | logical | logical | Error: comparison of these types is not implemented |
| `rds` | Exact serialized round trip: TRUE | Exact serialized round trip: TRUE | Exact serialized round trip: TRUE | Exact serialized round trip: TRUE |
| `data.frame` | data.frame | data.frame | data.frame | data.frame |
| `tibble` | tbl_df/tbl/data.frame | tbl_df/tbl/data.frame | tbl_df/tbl/data.frame | Error: All columns in a tibble must be vectors. |
| `units.replace` | Error: no applicable method for 'units<-' applied to an object of class "c('age', 'vctrs_vctr', 'double')" | Error: no applicable method for 'units<-' applied to an object of class "c('age_interval', 'ivs_iv', 'vctrs_rcrd', 'vctrs_vctr')" | Error: no applicable method for 'units<-' applied to an object of class "c('age_group', 'ordered', 'factor')" | Error: no applicable method for 'units<-' applied to an object of class "age_scheme" |
| `names.replace` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | age_scheme |
| `replace` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | age_scheme |
| `replace2` | age/vctrs_vctr/double | age_interval/ivs_iv/vctrs_rcrd/vctrs_vctr | age_group/ordered/factor | age_scheme |
