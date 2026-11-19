# Exposed API reference

Generated API reference (Dokka) for [Exposed](https://github.com/JetBrains/Exposed),
published at https://jetbrains.github.io/exposed-api-docs/

**Do not edit by hand.** Everything in this repository except this file, `VERSION`,
`.nojekyll`, `.gitignore`, and `.github/` is generated from JetBrains/Exposed.

## Layout

- Site root — API reference of the **newest** release; deep links always mean "latest".
- `versions/<tag>/` — archived API references: the newest patch release of each
  minor line before the current one (up to six lines — the published site must
  stay under the GitHub Pages ~1 GB cap), pruned automatically as releases ship.
  Listed at [versions/](versions/index.html).
- Every generated page carries a floating version selector: a one-line script
  tag injected by `.github/scripts/inject-version-banner.sh`, loading
  `version-banner.js` (this repository-root file, protected from tree
  replacement like this README). It reads `versions.json` — regenerated on
  every publish — to list archived versions, and marks pages of superseded
  releases as archived.
- `VERSION` — release tag the site root was generated from.

## Updates

Primary: the [Publish API docs](https://github.com/JetBrains/Exposed/blob/main/.github/workflows/publish-api-docs.yml)
workflow in JetBrains/Exposed, triggered when a GitHub release is published. It
regenerates the docs at the release tag and pushes here; GitHub Pages (serving
this branch) republishes on the push. A newer release replaces the site root;
a hotfix on an older line is published under `versions/<tag>/` instead, so the
root always shows the newest release.

Fallback: run "Update API docs" from the Actions tab of this repository
(**Force** rebuilds even when `VERSION` already matches the latest release).

Manual: `git checkout <tag> && ./gradlew dokkaGenerate` in JetBrains/Exposed, then
`bash .github/scripts/update.sh docs/api <tag>` in a clone of this repository,
then `git push`.
