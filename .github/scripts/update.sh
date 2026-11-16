#!/usr/bin/env bash
# Rewrites the docs root with the tree in <src> (generated from <tag>):
# archives the current root under versions/<old tag>/ — unless the new tag is
# a newer patch of the same line, which simply supersedes it — prunes old
# lines, refreshes versions/index.html, and commits. Pushes are left to the
# caller. Run from the repository root of exposed-api-docs.

set -euo pipefail

SRC=${1%/}/   # freshly generated docs/api tree; trailing slash = copy its contents
TAG=$2        # release tag the tree was generated from

OLD=$(cat VERSION)
OLD_LINE=${OLD%.*}
TAG_LINE=${TAG%.*}

if [ "$OLD" != "$TAG" ]; then
  if [ "$OLD_LINE" = "$TAG_LINE" ]; then
    # A newer patch of the same line supersedes the old one; drop it.
    find . -mindepth 1 -maxdepth 1 \
      ! -name versions ! -name .git ! -name .github ! -name .gitignore \
      ! -name .nojekyll ! -name README.md ! -name VERSION ! -name exposed-src \
      -exec rm -rf {} +
  else
    rm -rf "versions/$OLD"
    mkdir -p "versions/$OLD"
    find . -mindepth 1 -maxdepth 1 \
      ! -name versions ! -name .git ! -name .github ! -name .gitignore \
      ! -name .nojekyll ! -name README.md ! -name VERSION ! -name exposed-src \
      -exec mv {} "versions/$OLD/" \;
  fi
fi

rsync -a --delete \
  --exclude .git --exclude .github --exclude README.md --exclude VERSION \
  --exclude .nojekyll --exclude .gitignore --exclude versions --exclude exposed-src \
  "$SRC" ./
echo "$TAG" > VERSION

# Keep the newest release of each minor line, at most six lines (seven
# versions total incl. the root - the GitHub Pages ~1 GB site cap); the site
# root always holds the newest release overall.
mkdir -p versions
ALL=$(ls versions | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' || true)
KEEP=$(printf '%s\n' "$ALL" | sort -t. -k1,1nr -k2,2nr -k3,3nr | awk -F. '!seen[$1"."$2]++' | head -6 || true)
for v in $ALL; do
  if ! printf '%s\n' "$KEEP" | grep -qx "$v"; then
    rm -rf "versions/$v"
  fi
done

bash .github/scripts/gen-versions-index.sh

git add -A
if git diff --cached --quiet; then
  echo "regeneration produced no changes; docs already reflect $TAG"
else
  git commit -m "chore: Update API docs to $TAG"
fi
