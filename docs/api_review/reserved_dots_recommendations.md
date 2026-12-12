# Reserved dots: focused recommendation

No existing dots-handling contract was changed in this refinement. See the
[complete inventory](reserved_dots_inventory.csv) of exported functions and
registered methods with dots. This is a source inventory, not evidence that every
forwarded argument is consumed by a downstream method.

The observed `as_age(2, unti = "day")` issue remains: a misspelling is ignored and
numeric construction defaults to years. The `as_age` generic must allow extension
methods to receive dots. Recommend checking empty dots in the built-in numeric,
age, units and default methods, after reviewing calls/extensions, rather than
blocking dots globally in the generic. This tightening requires maintainer approval.

Existing as_age_interval methods have no dots, so unknown arguments are already
rejected. Several existing interval/group display and scheme inspection methods
ignore dots, including format.age_interval, as.character.age_interval,
summary.age_scheme, print.age_scheme and as.data.frame.age_scheme. Bare-ivs
compatibility display/summary also ignore dots. For reserved arguments, recommend
method-level rlang::check_dots_empty() in a separate compatibility change. Do not
silently impose it here.

Other dots have legitimate roles: format.age forwards numeric formatting options;
print.age_group forwards print options; factor methods use NextMethod; rep.age_group
uses repetition arguments; c.age_group takes vectors as its actual data. vctrs
methods implement external extension protocols, so broad validation can obstruct
legitimate dispatch. Keep those contracts and inspect downstream behavior before
any new restriction. Inventory rows with NextMethod or forwarding are not blanket
recommendations to reject dots.

The new age_intervals generic dispatches freely; its four supplied methods require
empty dots. New summaries and scheme formatting reject unknown dots. The age
summary's digits and quantile.type are explicit supported arguments; its print and format
methods accept explicit digits. The two new summaries also explicitly accept
maxsum from summary.data.frame; interval summaries accept its digits argument. Unit methods follow base::units(x), with no
dots formal. Compatibility accessors keep their original no-dots signatures.

Inherited factor conversion as_age_interval(age_group_object) remains unchanged:
it parses labels and is not definition extraction, potentially dropping units.
Use age_intervals() for definitions. Explicitly blocking inherited coercion would
be a separate compatibility decision. Likewise, do not add units replacement,
cut.age, new coverage set generics, classification consolidation or new deprecations
as part of a dots correction.
