#!/usr/bin/env bash
# Test templates/harness/verify-on-stop.sh and install-harness.sh in a
# throwaway repository. No network, no model.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp"; git init -q -b main; git config user.email t@example.invalid; git config user.name t
mkdir .claude; echo '{"permissions":{"deny":["Read(.env)"]}}' >.claude/settings.json
fail() { echo "✗ $1" >&2; exit 1; }
hook() { printf '{"session_id":"s1","stop_hook_active":%s}' "$1" | bash .agents/hooks/verify-on-stop.sh; }
has() { case "$2" in *"$1"*) ;; *) fail "$3 (got: $2)";; esac; }

"$root/scripts/install-harness.sh" . >/dev/null
has "not check anything yet" "$(hook false)" "unedited template must say it verified nothing"
printf 'echo run >>"$(git rev-parse --git-dir)/runs"\n[ -f ok ] || { printf "No such file: \\"ok\\"\\tтест 中文\\\\n\\n"; exit 1; }\n' >.agents/verify.sh
"$root/scripts/install-harness.sh" . >/dev/null
grep -q 'ok' .agents/verify.sh || fail "a second install must keep verify.sh"
if command -v jq >/dev/null; then
  jq -e '.permissions.deny[0] and (.hooks.Stop|length==1)' .claude/settings.json >/dev/null || fail "settings merge"
  hook false | jq -e '.decision=="block" and (.reason|contains("中文"))' >/dev/null || fail "block must be valid JSON"
fi
has "attempt 1 of 3" "$(hook false)" "first failure blocks, and a new turn restarts the count"
git add -A; git commit -qm x
has "attempt 2 of 3" "$(hook true)" "committing must not hide a failure"
has "last attempt" "$(hook true)" "third failure asks for an honest report"
has "NOT VERIFIED" "$(hook true)" "fourth stop is allowed, with a notice"
touch ok; rm .git/runs
[ -z "$(hook false)" ] || fail "passing code must be let through"
git add -A; git commit -qm y; hook false
[ "$(wc -l <.git/runs)" -eq 1 ] || fail "unchanged code must not be checked twice"
[ -z "$(git status --porcelain)" ] || fail "the hook must leave the work tree clean"
echo "✓ harness: hook and installer behave as documented"
