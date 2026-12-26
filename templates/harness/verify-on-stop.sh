#!/usr/bin/env bash
# Stop hook for Claude Code and Codex: the agent cannot end its turn while
# .agents/verify.sh fails. Needs only bash and git.
#
# - Code that already passed is not checked again. State is the content of the
#   work tree, so committing it does not hide or repeat a check.
# - After MAX_BLOCKS failed attempts in one turn the agent may stop, and the
#   user is told that the work is NOT verified.
# - The answer is JSON on stdout, not exit code 2: Claude Code ignores exit 2
#   when stdout is empty and stderr contains "No such file", which ordinary
#   test output often does.
set -u
MAX_BLOCKS=${VERIFY_MAX_BLOCKS:-3}

input=$(cat)
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0

json() { # escape stdin for a JSON string
  LC_ALL=C tr -d '\000-\010\013-\037\177' |
    awk 'BEGIN{ORS=""} {gsub(/\\/,"\\\\"); gsub(/"/,"\\\""); gsub(/\t/,"\\t"); if (NR>1) print "\\n"; print}'
}
notice() { printf '{"systemMessage":"%s"}\n' "$(printf '%s' "$1" | json)"; exit 0; }

[ -f .agents/verify.sh ] || notice "No .agents/verify.sh in this repository: this work was not verified."

state=$(git rev-parse --absolute-git-dir)/agent-verify
mkdir -p "$state" 2>/dev/null || notice "Cannot write $state: this work was not verified."

# Hash the work tree (tracked and untracked, without ignored files) through a
# temporary index, so the real one is untouched.
index=$state/index.$$
trap 'rm -f "$index" "$index.lock"' EXIT
cp "$(git rev-parse --git-path index)" "$index" 2>/dev/null
tree=$(GIT_INDEX_FILE=$index git add -A >/dev/null 2>&1 && GIT_INDEX_FILE=$index git write-tree 2>/dev/null)
[ -n "$tree" ] && [ "$(cat "$state/green" 2>/dev/null)" = "$tree" ] && exit 0

session=$(printf '%s' "$input" | tr -d '\n' | sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([A-Za-z0-9_-]*\)".*/\1/p')
count=$state/blocks.${session:-none}
# A new user turn starts a new count.
printf '%s' "$input" | tr -d '\n' | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true' || rm -f "$count"

out=$(bash .agents/verify.sh 2>&1 </dev/null); code=$?
if [ "$code" -eq 0 ]; then
  printf '%s\n' "$tree" >"$state/green"
  rm -f "$count"
  exit 0
fi
# 78: verify.sh is still the unedited template.
[ "$code" -eq 78 ] && notice "$out"

n=$(( $(cat "$count" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "$n" >"$count"
if [ "$n" -gt "$MAX_BLOCKS" ]; then
  rm -f "$count"
  notice "NOT VERIFIED: .agents/verify.sh still fails after $MAX_BLOCKS attempts (exit $code). Read the output before you use this work."
fi

last=""
[ "$n" -eq "$MAX_BLOCKS" ] && last=" This is the last attempt: if it still fails, start your final message with NOT VERIFIED and say what fails."
reason="Not done yet: .agents/verify.sh failed (exit $code, attempt $n of $MAX_BLOCKS). Read the output, name the cause, fix the code and do not weaken the check. If it cannot be fixed within this task, say so plainly.$last Last lines:
$(printf '%s\n' "$out" | tail -n 30)"
printf '{"decision":"block","reason":"%s"}\n' "$(printf '%s' "$reason" | json)"
