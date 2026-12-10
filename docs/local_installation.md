# Local build and installation — 2026-12-10

Built and installed Agecraft **0.1.0** for this PC's Linux x86-64 environment.
Phase 6 is deferred at the maintainer's request. No website or public package
release was published.

## Build and installed copy

- Package source revision: `9b593ed` (Phase 5 complete).
- R: 4.6.2 (2026-10-29), platform `x86_64-pc-linux-gnu`.
- Previous default-library version: 0.1.0.9025.
- Installed version: 0.1.0.
- Installation directory: `/home/russ/R/x86_64-pc-linux-gnu-library/4.5/agecraft`.
- Native library: `libs/agecraft.so` within that installation.

The installation uses the existing first entry in `.libPaths()`. Its directory
is named `4.5`; the R executable used to build and verify this binary is 4.6.2.
The version remains the maintainer-approved 0.1.0 release target.

## Local artifacts

The source archive includes rebuilt vignettes. The binary contains the installed
package and native code compiled on this machine. Both are retained under the
Git-ignored `build/` directory rather than committed to source control.

| Artifact | Path | SHA-256 |
| --- | --- | --- |
| Source | `build/agecraft_0.1.0.tar.gz` | `af4c99492e71f72635e2118a5c0804928f9a69e1e1a8b026522d496e7684f1ec` |
| Linux binary | `build/agecraft_0.1.0_R_x86_64-pc-linux-gnu.tar.gz` | `7b565ab74062ab18c8d0ff4b751169dfc7b56a55bca9f436e62338934ec426e2` |

Ran `R CMD build` from `build/`, then `R CMD INSTALL --build` on the source archive
using `build/local-install-library` as a staging library. Installed the resulting
binary into the configured user library with `R CMD INSTALL --library=...`.
The installer verified the binary's SHA-256 sums.

## Verification

A fresh R process loaded the installed package from the user library and checked:

- Version 0.1.0 and the reviewed public function exports.
- Direct birth/reference date classification and retained category definitions.
- Default March 1 and optional February 28 leap-day anniversaries.
- The overlap predicate and the loaded native-library path.
- All nine installed vignettes, including the cultural/measurement background.
- The metadata-based citation, without warnings.

All checks passed. This is an installation smoke check; the unchanged package's
full 4,616-assertion suite and package-check results are recorded in the
[Phase 5 report](phase5_documentation_report.md), not rerun for this installation.
Existing downstream tarr.pop version/unit coordination remains separate.

Local logs and the verification script are in `build/`: `source-build.log`,
`binary-build.log`, `local-install.log`, `local-install-verification.log`, and
`verify-local-install.R`. Restart an R session that already loaded an older
Agecraft version to use the new installation.
