#!/usr/bin/env bash
# Injects the version selector into every HTML page of a docs tree: a
# one-line <script> tag pointing at /version-banner.js (a repository-root
# file shared by all trees) with the tree's release in data-ver. The
# selector names the release, links to the
# latest reference, offers a dropdown of archived versions (read from
# versions.json at view time), and restyles pages of superseded releases
# as archived. Idempotent: pages that already carry the tag are left
# alone. Pages without a </body> tag (dokka's navigation.html fragments,
# never rendered standalone) are skipped. Usage:
#   inject-version-banner.sh <tree-dir> <tag>
# where <tree-dir> is "." for the site root or "versions/<tag>". Run from
# the repository root of exposed-api-docs.

set -euo pipefail

TREE=$1   # docs tree to inject into
TAG=$2    # release the tree was generated from

BASE=/exposed-api-docs
BLOB=$(mktemp)
trap 'rm -f "$BLOB"' EXIT

cat >"$BLOB" <<EOF
<script id="exposed-version-banner" src="$BASE/version-banner.js" data-ver="$TAG"></script>
EOF

export BLOB
find "$TREE" -name '*.html' -type f \
  -not -path '*/versions/*' -not -path '*/.git/*' -not -path '*/.github/*' \
  -exec perl -0777 -pi -e 'BEGIN { open my $b, "<", $ENV{BLOB} or die "banner blob missing"; local $/; $blob = <$b> } unless (/exposed-version-banner/) { s{</body>}{$blob</body>}i }' {} +
echo "[banner] injected into $TREE ($TAG)"
