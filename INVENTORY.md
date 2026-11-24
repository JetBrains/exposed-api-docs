# Repository inventory

Facts about this repository for reviewers and maintainers, last updated
2026-11-24.

## Purpose and layout

Serves the versioned Dokka API reference for Exposed on GitHub Pages,
built with the legacy "deploy from branch" pipeline from the `main`
branch.

- Site root: the API reference of the newest release. `VERSION` records
  the release tag it was generated from.
- `versions/<tag>/`: the newest patch of each older minor line, up to
  four lines before pruning (five trees including the root, well under
  the ~1 GB Pages site cap; ~650 MB steady state).
- `versions/index.html`, `versions.json`: generated directory of the
  archived lines (`gen-versions-index.sh`).
- `version-banner.js`: injected into every generated page before
  `</body>`; renders the version selector and restyles archived pages
  (`inject-version-banner.sh`).

## History

Three commits, all reviewed:

- `f6693f482` — bulk import of the 1.6.1 reference tree and the
  publishing scripts.
- `87fd07385` — older-line hotfix mode: publish under `versions/`
  without touching the root.
- `ec7220286` — floating version selector on every page.

A secret scan over the full remote history (re-run 2026-11-24) found no
credentials or tokens in any commit.

## Publishing pipeline

- Primary: `JetBrains/Exposed` `.github/workflows/publish-api-docs.yml`,
  triggered when a release is published. Runs a secret-free Gradle build
  job and pushes through the `API_DOCS_TOKEN` environment secret
  (environment `api-docs-publish`, restricted to the `main` branch).
- Fallback: `.github/workflows/update-api-docs.yml` in this repository,
  manual `workflow_dispatch`, `GITHUB_TOKEN` only; its publish job is the
  only one with `contents: write`.
- `.github/scripts/update.sh` performs the tree swap, archiving,
  pruning, and selector injection, and commits. It never pushes; the
  calling workflow does.

## Third-party content

The only third-party script is `kotlin-playground`, pinned to
`kotlin-playground@1.34.0` from unpkg.com with a subresource-integrity
hash on every page that embeds it (the archived 1.0.0 and 1.1.1 trees,
7897 pages). The root and newer trees embed no CDN script.
