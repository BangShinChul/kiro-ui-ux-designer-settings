#!/usr/bin/env bash
# Run axe-core accessibility audit against a live URL
# Usage: ./run-axe.sh <url>
set -euo pipefail
URL="${1:?url required}"

if [[ ! "$URL" =~ ^https?:// ]]; then
  echo "Error: target must be an http(s) URL. For static file analysis, use ESLint a11y plugins directly." >&2
  exit 1
fi

npx --yes --no-install @axe-core/cli "$URL" --exit 2>/dev/null \
  || npx --yes @axe-core/cli "$URL" --exit
