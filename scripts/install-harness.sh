#!/usr/bin/env bash
# Install the big-task harness (docs/delegation.md) into another repository,
# for Claude Code and Codex at once.
#
# Usage: scripts/install-harness.sh <path-to-target-repo>
#
# Safe to run again. It never overwrites .agents/verify.sh or a settings file:
# a missing hook is merged into existing settings with jq. The hook script and
# the skill are replaced, because they belong to agents-md.

set -euo pipefail

src=$(cd "$(dirname "$0")/.." && pwd)
target=$(git -C "${1:?usage: install-harness.sh <target-repo>}" rev-parse --show-toplevel)
kit=$src/templates/harness
skill=ai-native-big-tasks
cd "$target"

mkdir -p .agents/hooks .agents/skills .claude/skills .codex
cp "$kit/verify-on-stop.sh" .agents/hooks/verify-on-stop.sh
chmod +x .agents/hooks/verify-on-stop.sh
if [ -e .agents/verify.sh ]; then echo "kept    .agents/verify.sh"
else cp "$kit/verify.sh" .agents/verify.sh; chmod +x .agents/verify.sh; echo "added   .agents/verify.sh  <- edit this one"; fi

rm -rf ".agents/skills/$skill"
cp -R "$src/skills/$skill" ".agents/skills/$skill"
# Codex reads .agents/skills, Claude Code reads .claude/skills.
[ -e ".claude/skills/$skill" ] || ln -s "../../.agents/skills/$skill" ".claude/skills/$skill"

add_hook() { # settings file, snippet
  if [ ! -e "$1" ]; then cp "$2" "$1"; echo "added   $1"
  elif grep -q 'verify-on-stop\.sh' "$1"; then echo "kept    $1 (hook already there)"
  elif command -v jq >/dev/null; then
    jq -s '.[0] as $a | .[1] as $b | $a | .hooks.Stop = (($a.hooks.Stop // []) + $b.hooks.Stop)' "$1" "$2" >"$1.tmp"
    mv "$1.tmp" "$1"; echo "merged  $1"
  else echo "TODO    install jq, or add the Stop hook from $2 to $1 by hand"; fi
}
add_hook .claude/settings.json "$kit/claude-hooks.json"
add_hook .codex/hooks.json "$kit/codex-hooks.json"

cat <<'EOF'

Next:
  1. Put your real checks in .agents/verify.sh and run it until it passes.
  2. Commit .agents, .claude and .codex.
  3. Codex skips new or changed hooks until you trust them: open Codex here
     once and run /hooks. Claude Code asks you to trust the folder.
EOF
