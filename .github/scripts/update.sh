#!/usr/bin/env bash
# Publishes the tree in <src> (generated from <tag>): a release newer than
# the current root replaces it - the superseded root is archived under
# versions/<old tag>/ (or dropped, if the new tag is a newer patch of the
# same line) - while an older release (a hotfix on a previous line) lands
# directly under versions/<tag>/ with the root untouched. Prunes old lines,
# refreshes versions/index.html, injects the version selector into the
# published tree, and commits. Pushes are left to the caller. Run from the
# repository root of exposed-api-docs.

set -euo pipefail

SRC=${1%/}/   # freshly generated docs/api tree; trailing slash = copy its contents
TAG=$2        # release tag the tree was generated from

OLD=$(cat VERSION)
NEWEST=$(printf '%s\n%s\n' "$OLD" "$TAG" | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)

if [ "$NEWEST" != "$TAG" ]; then
  # Older than the root's release - a hotfix on a previous line. The root
  # keeps serving the newest release; this tag becomes its line's entry.
  rm -rf "versions/$TAG"
  mkdir -p "versions/$TAG"
  rsync -a --delete \
    --exclude .git --exclude .github --exclude README.md --exclude VERSION \
    --exclude .nojekyll --exclude .gitignore \
    "$SRC" "versions/$TAG/"
  bash .github/scripts/inject-version-banner.sh "versions/$TAG" "$TAG"
else
  if [ "$OLD" != "$TAG" ]; then
    if [ "${OLD%.*}" = "${TAG%.*}" ]; then
      # A newer patch of the same line supersedes the old one; drop it.
      # docs-new = staging of the freshly generated tree; it is never archived.
      find . -mindepth 1 -maxdepth 1 \
        ! -name versions ! -name .git ! -name .github ! -name .gitignore \
        ! -name .nojekyll ! -name README.md ! -name INVENTORY.md ! -name VERSION \
        ! -name exposed-src ! -name docs-new ! -name version-banner.js ! -name versions.json \
        -exec rm -rf {} +
    else
      rm -rf "versions/$OLD"
      mkdir -p "versions/$OLD"
      find . -mindepth 1 -maxdepth 1 \
        ! -name versions ! -name .git ! -name .github ! -name .gitignore \
        ! -name .nojekyll ! -name README.md ! -name INVENTORY.md ! -name VERSION \
        ! -name exposed-src ! -name docs-new ! -name version-banner.js ! -name versions.json \
        -exec mv {} "versions/$OLD/" \;
      # The superseded root never carried a selector (only fresh trees get
      # one); inject it now that the tree is archived.
      bash .github/scripts/inject-version-banner.sh "versions/$OLD" "$OLD"
    fi
  fi
  rsync -a --delete \
    --exclude .git --exclude .github --exclude README.md --exclude INVENTORY.md \
    --exclude VERSION --exclude .nojekyll --exclude .gitignore --exclude versions \
    --exclude exposed-src --exclude docs-new \
    --exclude version-banner.js --exclude versions.json \
    "$SRC" ./
  echo "$TAG" > VERSION
  bash .github/scripts/inject-version-banner.sh . "$TAG"
fi

# Keep the newest release of each minor line, at most four lines (five
# versions total incl. the root - the GitHub Pages ~1 GB site cap); the site
# root always holds the newest release overall.
mkdir -p versions
ALL=$(ls versions | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' || true)
KEEP=$(printf '%s\n' "$ALL" | sort -t. -k1,1nr -k2,2nr -k3,3nr | awk -F. '!seen[$1"."$2]++' | head -4 || true)
for v in $ALL; do
  if ! printf '%s\n' "$KEEP" | grep -qx "$v"; then
    rm -rf "versions/$v"
  fi
done

bash .github/scripts/gen-versions-index.sh

git add -A
if git diff --cached --quiet; then
  echo "publishing $TAG produced no changes; docs already reflect it"
else
  git commit -m "chore: Update API docs to $TAG"
fi
