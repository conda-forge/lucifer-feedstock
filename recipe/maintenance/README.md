# Bmad rebuild PRs

Lucifer's `BMAD_RELEASE` is the minimum source build target. The recipe
instead pins the published `nompi` release used to build the shared library.
Rebuild rather than allowing an existing binary to load an untested release.

After the updater lands upstream, sync a maintainer fork's default branch.
On that fork only, copy `recipe/maintenance/update-bmad.yml` to
`.github/workflows/update-bmad.yml`, `git add -f` that workflow file, and
commit and push it to the fork's default branch. The feedstock reserves
top-level configuration for conda-smithy, so upstream ships a template only.
Enable Actions and the scheduled workflow on the fork, and set its Actions variable
`ENABLE_BMAD_UPDATES=true`. In that fork set the Actions secret `BMAD_PR_TOKEN`
to a credential allowed to read and create PRs on `conda-forge/lucifer-feedstock`
(subject to organization approval). It is used by `gh` for PRs; Git pushes use
the fork's own `GITHUB_TOKEN`. No token or scheduled write job is needed on the
upstream feedstock. Use one fork; start with **Run workflow** (preview enabled
by default) to verify candidate selection without pushing or opening a PR.
Until this setup lands on upstream `main`, scheduled runs also only preview.

The daily check starts from upstream `main`. It selects the newest dated
release with a `main`-label `nompi` package for linux-64, osx-64 and osx-arm64.
Update that list if the feedstock changes platforms. Availability is not a
solver or ABI check: let feedstock CI build the HDF5 variants and run the
tracking example before merging. Only one update PR is open at a time; close
an incompatible candidate to skip it. The next check can propose a newer one.

To run the same recipe edit manually from the feedstock root:

```bash
set -o pipefail
curl -fsSL https://api.anaconda.org/package/conda-forge/bmad | ruby recipe/maintenance/update-bmad.rb
git diff -- recipe/recipe.yaml
```
