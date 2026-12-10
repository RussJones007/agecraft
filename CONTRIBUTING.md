# Contributing to agecraft

Report bugs and propose improvements through the
[GitHub issue tracker](https://github.com/RussJones007/agecraft/issues).
For a bug, include a small runnable example, expected and observed results,
`packageVersion("agecraft")`, and `sessionInfo()`. Use synthetic records instead
of personal birth dates or confidential data.

Before changing a public interface, describe the use case and compatibility
implications in an issue. Release preparation keeps version 0.1.0's reviewed
interface stable. Wrappers and data aliases remain under the
[API policy](docs/API_POLICY.md).

Work on a branch and open a pull request. Read [AGENTS.md](AGENTS.md), the relevant
class design documents, and the [coding](docs/coding_guidelines.md) and
[documentation](docs/documentation.md) guidelines. Preserve the S3 classes,
ivs interval representation, and exact left-closed/right-open boundaries.
Add focused regression tests for behavior changes and edit roxygen sources
rather than generated help.

From the repository root:

```r
devtools::document()
devtools::test()
devtools::check(document = FALSE)
```

Describe the change, compatibility implications, and validation in the pull
request. Keep optional integrations separate from core dependencies. For a
proposed published age scheme, supply its exact boundaries, unit, issuer,
source edition, and reference; a familiar name alone does not verify provenance.
