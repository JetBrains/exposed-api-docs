# Repository inventory

Facts about this repository for reviewers and maintainers, last updated
2026-11-25.

## Purpose and layout

Serves the versioned Dokka API reference for Exposed on GitHub Pages,
built with the legacy "deploy from branch" pipeline from the `site`
branch. The `main` branch holds the scripts and documents (this file, the
README, the workflows) and requires a pull request with an approving
review for every change; the two publishing pipelines below push
fast-forward commits to `site`, which never receives anything else.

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

Reviewed commits:

- `f6693f482` — bulk import of the 1.6.1 reference tree and the
  publishing scripts.
- `87fd07385` — older-line hotfix mode: publish under `versions/`
  without touching the root.
- `ec7220286` — floating version selector on every page.
- `381b88c77` — kotlin-playground pinned with a subresource-integrity
  hash on the archived pages that embed it.
- `4541fd0d9` — versions window narrowed from six lines to four.
- `089f94e37` — this repository inventory.

A secret scan over the full remote history (re-run 2026-11-24) found no
credentials or tokens in any commit.

## Publishing pipeline

- Primary: `JetBrains/Exposed` `.github/workflows/publish-api-docs.yml`,
  a daily schedule plus manual dispatch. It runs on `main` there — an
  environment restricted to `main` cannot gate a `release`-triggered
  run — and resolves the newest release from the release list. The
  secret-free Gradle build job produces a workflow artifact; the
  publishing job mints a short-lived installation token of the
  `exposed-api-docs-publisher` GitHub App and pushes with it. The App's
  private key lives as the `API_DOCS_APP_PRIVATE_KEY` secret of the
  `api-docs-publish` environment (restricted to the `main` branch of
  JetBrains/Exposed), and its App ID as the `API_DOCS_APP_ID` variable
  there; the job itself carries no GITHUB_TOKEN permissions.
- Fallback: `.github/workflows/update-api-docs.yml` in this repository,
  manual `workflow_dispatch`, `GITHUB_TOKEN` only; its publishing job is
  the only one with `contents: write`.
- `.github/scripts/update.sh` performs the tree swap, archiving,
  pruning, and selector injection, and commits. It never pushes: the
  calling workflow does, in its own step, and no credential sits in the
  environment of the step that runs the script. `INVENTORY.md` and the
  `docs-new` staging directory are excluded from the rsync and archival
  lists, so a publish run can neither delete nor archive them.
- Renovate (`renovate.json`, github-actions manager only) keeps the
  pinned action SHAs current.

## Rules and accepted risk

- Rulesets: `protect-main` requires a pull request with one approving
  review on `main` and blocks deletions and force pushes, with no bypass
  actors; `protect-site` blocks deletions and force pushes on `site`
  (the publishing pipelines push fast-forward commits there);
  `protect-tags` blocks tag updates, deletions, and force pushes.
  Publishing to a dedicated branch rather than to `main` is why neither
  the App nor the fallback's `GITHUB_TOKEN` needs any bypass power.
- Accepted risk: the published site is generated from the Exposed
  source at release tags, so whoever controls the content of a tagged
  Exposed release commit controls the JavaScript served from the shared
  `jetbrains.github.io` origin. Bounded by: release tags are cut by
  Exposed maintainers only, and both publishing pipelines run from
  reviewed code on `main`.

## Third-party content

The only third-party script is `kotlin-playground`, pinned to
`kotlin-playground@1.34.0` from unpkg.com with a subresource-integrity
hash on every page that embeds it (the archived 1.0.0 and 1.1.1 trees,
7897 pages). The root and newer trees embed no CDN script.
