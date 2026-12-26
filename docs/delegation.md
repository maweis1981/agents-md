# Delegating Big Tasks

> How to hand an agent a whole outcome, and know whether it got there.
> Same setup for Claude Code and Codex.
> 中文：[`delegation.zh-CN.md`](./delegation.zh-CN.md)

The other chapters limit what an agent may do. This one is about giving it
more. The limit on task size is rarely the model. It is whether the agent
can check its own work without you.

## Hard rules

1. **One command decides "done".** Every repository has
   `.agents/verify.sh`. Exit 0 means done; nothing else does.
2. **A hook runs it, not the agent's memory.** The agent cannot end its
   turn while the command fails.
3. **Three attempts, then stop and say `NOT VERIFIED`.** Same cap as
   [`agent-behavior.md`](./agent-behavior.md) §3.
4. **Never weaken the check to pass it.**
5. **A task states outcome, limits and proof.** Steps only when the steps
   themselves matter, such as a release.
6. **Prose is not protection.** A path that must never change gets a
   permission rule or a hook, not a sentence in `AGENTS.md`.

## The brief

```text
Outcome: exporting 20,000 rows takes under 100 ms.
Limits:  same output as today; do not touch src/billing/.
Proof:   .agents/verify.sh passes; show the time before and after.
Before you plan, read the code and ask me what would change the design.
```

Start one level above your usual request: not "fix this test" but "find why
our tests are flaky and fix the causes". Read the first few results closely
before you widen the area.

## Setup

```bash
git clone --depth 1 https://github.com/maweis1981/agents-md /tmp/agents-md
/tmp/agents-md/scripts/install-harness.sh .
# then put your real checks in .agents/verify.sh
```

| Piece | Claude Code | Codex |
| --- | --- | --- |
| Project rules | `CLAUDE.md`, or `AGENTS.md` when there is no `CLAUDE.md` | `AGENTS.md` |
| Stop hook | `.claude/settings.json` | `.codex/hooks.json` |
| Skill | `.claude/skills/` (link) | `.agents/skills/` |
| Script and check | `.agents/hooks/verify-on-stop.sh`, `.agents/verify.sh` | the same files |
| One-off target | `/goal <condition>` | `/goal <condition>` |
| Before it works | trust the folder | trust the folder, then the hook in `/hooks` |

A repository that has only `CLAUDE.md` gives Codex no rules. Keep the text
in one file: make `CLAUDE.md` import it with `@AGENTS.md`, or link one name
to the other.

## What the hook does

- Compares the content of the work tree with the last version that passed.
  Unchanged code is not tested again, and committing does not hide a failure.
- On failure, hands the agent the last 30 lines and the attempt number.
- After three attempts, lets the agent stop and tells the user the work is
  not verified.

It answers with JSON on stdout, not with exit code 2. Claude Code treats
exit 2 as a harmless error when stdout is empty and stderr contains
`No such file` or `can't open`, and failing tests print such lines often.
We reproduced this on Claude Code 2.1.358: the turn ended with failing tests.

## Known limits

- The check covers only what you put in it. Green is not proof of correct.
- If the check fails before the agent starts, it will try to fix failures
  you did not ask about. Begin from a passing state.
- Codex skips an untrusted or changed hook. In `codex exec` it did so
  without a message (0.180.0). Trust it in `/hooks` after each update.
- `codex exec` does not print the hook's own `NOT VERIFIED` notice, so the
  agent is told to write it in its last message. Do not rely on that alone
  in automation: run `.agents/verify.sh` again yourself, or in CI.
- Hooks need `bash` and `git`. On Windows use Git Bash or WSL.

## Review

Ask for the report in
[the skill](../skills/ai-native-big-tasks/SKILL.md), then read the change
that is hardest to undo: auth, billing, deletion, migrations. For those, a
fresh agent should first try to disprove the claims. In an agent team the
stricter [cross-model judge](./agent-teams.md) applies.

## Recurring work

Automate a chore once you have asked for it twice: one chore, one
repository, draft PRs, and "do nothing" as a valid result. Watch the merge
rate. If people reject most of the PRs, fix the instructions or stop.

## Sources

- Addy Osmani, [How to hand Claude Code bigger work](https://x.com/addyosmani/status/2136723307953262903)
- Claude Code docs: [hooks](https://code.claude.com/docs/en/hooks), [memory](https://code.claude.com/docs/en/memory)
- Codex docs: [hooks](https://learn.chatgpt.com/docs/hooks), [skills](https://learn.chatgpt.com/docs/build-skills), [long-running work](https://learn.chatgpt.com/docs/long-running-work)
