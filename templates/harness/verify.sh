#!/usr/bin/env bash
# The one command that decides whether work in this repository is done.
# Exit 0 = done. Agents run it before they report; the Stop hook runs it too.
# Keep it under a few minutes, and make sure it passes before you turn it on.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

echo "Edit .agents/verify.sh: it does not check anything yet, so nothing was verified."; exit 78

# npm run typecheck
# npm test
# Start the app and check one real request, not only the unit tests:
# npm run build && node scripts/smoke.mjs
