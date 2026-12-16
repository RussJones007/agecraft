# Private research exclusion audit

Audit date: 2026-12-14. No history rewrite or force push was performed.

## Current checkout and package

The actual research directory is `vignettes/References/` (capital R).
Both spellings are now ignored by Git; `.Rbuildignore` retains the existing
capitalized exclusion and adds the requested lowercase exclusion.
`git rm -r --cached -- vignettes/References` removed 27 index entries,
without deleting local files. The 27 files total 46,980,218 bytes; SHA-256
manifests before and after untracking match exactly.

Inspection of vignette sources found no direct research-directory rendering
dependencies. `v09-understanding-age.Rmd` and both background QMD drafts
use `age_background_v2.bib`, outside the excluded directory. Both tracked
bibliographies and all citation text remain unchanged; bibliography PDF URLs
are external references, not local rendering inputs.

`R CMD build --no-manual .` succeeded, including vignette creation.
The resulting `agecraft_0.1.0.9005.tar.gz` contains neither spelling of the
research directory and retains `vignettes/age_background_v2.bib`.
Strict `R CMD check --no-manual --as-cran` stopped because suggested package
`mudnester` is unavailable. Repeating with `_R_CHECK_FORCE_SUGGESTS_=false`
completed with zero errors, zero warnings and four notes. Tests: 6,622 passes,
zero failures/warnings, one skipped mudnester integration test. Examples,
package vignettes and rebuilding vignette outputs all passed from the tarball
without research materials. Notes concern CRAN incoming metadata/URL checks,
the existing top-level `experiments` directory, `purrr_eval` foreign-call
registration, and a compiler flag. Logs are retained locally under
`/tmp/agecraft-private-exclusion/`.

## Historical exposure

The repository is public. Across locally available branches and tags, the
research paths identify 27 unique blobs totaling 46,980,218 bytes: 26 PDF
materials (including the unusually named `Arapaho Child Life.,pdf`) and one
Markdown research document. Two commits introduced them:

- `c8d1a9feeff206b209d94f943460a5ff35713d34`, December 10, 2026: 25 files.
- `cfe1b9b26a2756fabdacadfe7cf644cc9ee311b0`, December 11, 2026: two additional files.

After fetching origin, all three advertised remote branches (`main`,
`benchmarking`, `architecture/shared-scheme`) still contain all 27 files at
their tips. This exclusion commit on `revision/validated-age-schemes` does
not remove them from those branches or from its own ancestry. Old commit
and blob identifiers continue to expose the materials.

Eleven local branch tips contain the research directory before this change;
`age_scheme`, `arithmetic`, and `refactor/age-class-names` have no matching
path history. Inspected tags `archive/master`, `archive/units-inheritance`,
`v0.1.0`, and local-only `v0.1.0.9025` have no matching path history.
The remote advertises the first three tags. GitHub reported zero forks;
this does not establish that nobody cloned or downloaded the files.

GitHub has one release, `v0.1.0`, with an uploaded Windows ZIP, and 17
unexpired Actions artifacts (Windows binaries and platform check results).
There are also 17 Actions cache entries. Their payloads were not inspected;
absence of research files from them is not established. The release tag
predates the two introducing commits, but uploaded assets must be audited
independently. GitHub-generated source archives of affected branch/commit
snapshots include tracked files irrespective of `.Rbuildignore`.

## Proposed purge procedure — requires separate explicit approval

1. Pause collaborator pushes and automated publishing. Back up the local
   research directory outside the repository, verify hashes, and keep a
   restricted backup of Git refs/objects for recovery. Do not run cleanup in
   this working checkout or its linked worktrees.
2. Inventory all remote/local branches, tags, pull-request refs, forks,
   releases, Actions artifacts, caches, and deployed documentation. Include
   local-only development branches so they cannot later reintroduce blobs.
   Search historical renames and duplicate blob content at other paths too.
3. In a fresh disposable mirror, use a current `git-filter-repo` supporting
   sensitive-data removal. A starting command, not executed here, is:

   ```sh
   git filter-repo --sensitive-data-removal --invert-paths --path vignettes/References/ --path vignettes/references/
   ```

   Include every other discovered historical path. Preserve legitimate `.bib`
   files. Verify affected objects are unreachable across all intended refs,
   compare unrelated trees, rebuild and check the package, and review the
   changed-ref and commit maps before any remote update.
4. Obtain explicit approval for the exact rewritten refs and force updates.
   Coordinate branch protection exceptions and update all affected branches
   and tags together. Review signed tags/commits and release associations;
   rewriting can invalidate signatures. Do not blindly mirror-push internal
   refs. Keep unaffected tags unchanged where possible.
5. Separately inspect and, with authorization, remove contaminated release
   assets, Actions artifacts/caches and published sites. Rebuild clean assets;
   changing Git refs does not clean uploaded ZIPs or workflow outputs.
6. Follow GitHub’s sensitive-data removal process for pull-request refs,
   cached views and server-side retention. Support assistance is subject to
   GitHub eligibility; private research is not automatically eligible.
7. Require collaborators to reclone or carefully clean their refs; do not
   merge old histories. Retain local research only in ignored/private storage.
   Verify remote branches, tags, archives and artifacts again. Existing clones,
   downloads and third-party caches cannot be recalled by rewriting Git.

Reference: [GitHub: Removing sensitive data from a repository](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository).
