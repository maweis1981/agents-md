#!/usr/bin/env bash
# The one command that decides whether work in this repository is done.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
scripts/check-bilingual.sh docs
scripts/check-links.sh
scripts/test-harness.sh
