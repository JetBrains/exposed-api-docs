#!/usr/bin/env bash
# Regenerates versions/index.html from the archives present in versions/.
# Run from the repository root of exposed-api-docs.

set -euo pipefail

CURRENT=$(cat VERSION)
ARCHIVES=$(ls versions | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -t. -k1,1nr -k2,2nr -k3,3nr || true)

{
  cat <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Exposed API reference — versions</title>
<style>
body { font: 15px/1.6 -apple-system, BlinkMacSystemFont, "Segoe UI", system-ui, sans-serif;
       max-width: 40rem; margin: 3rem auto; padding: 0 1.2rem; color: #1a1a1a; }
h1, h2 { font-weight: 600; }
ul { list-style: none; padding: 0; }
li { padding: .35rem 0; }
</style>
</head>
<body>
<h1>Exposed API reference</h1>
<p>Latest release: <strong>$CURRENT</strong> — <a href="../">API reference</a></p>
<h2>Archived versions</h2>
<ul>
EOF
  for v in $ARCHIVES; do
    echo "  <li><a href=\"$v/\">Exposed $v</a></li>"
  done
  cat <<'EOF'
</ul>
<p>Archives keep the newest patch release of each minor line before the current one, up to six lines.</p>
<p><a href="../">Back to the latest API reference</a></p>
</body>
</html>
EOF
} > versions/index.html

# Machine-readable counterpart of the page above, consumed by the version
# selector injected by inject-version-banner.sh.
BASE=/exposed-api-docs
{
  printf '{"current":"%s","versions":[' "$CURRENT"
  sep=
  for v in $ARCHIVES; do
    printf '%s{"tag":"%s","path":"%s/versions/%s/"}' "$sep" "$v" "$BASE" "$v"
    sep=,
  done
  printf ']}\n'
} > versions.json
