---
name: ai-native-big-tasks
description: Use when a task is bigger than one obvious edit — a feature, a migration, "make X fast", "fix all the flaky tests", or any run the user will not watch — to agree on the outcome first, prove it at the end, and report what was not checked.
---

# AI-Native Big Tasks

Skip this for a one-file fix or a question. Works the same in Claude Code
and Codex.

## 1. Restate the task as outcome, limits, proof

Write three lines before you plan:

- **Outcome**: what is true when this is done, with a number if there is one.
- **Limits**: what must not change (files, output, API, spend).
- **Proof**: the command or page that shows it. Default: `.agents/verify.sh`.

If the user gave steps instead of an outcome, keep the steps that are
constraints and ask what result they serve.

## 2. Read the code, then ask what is still open

- Ask only questions whose answer would change the design. One at a time,
  most important first, each with your best guess.
- Stop asking when the rest no longer matters. Sum up what was decided.
- If the user is away, take the safer option and record it (step 4). Stop
  only for spend, deletion, deployment, or anything that cannot be undone.

## 3. Make the check work before you change anything

- Run `.agents/verify.sh`. If it already fails, say so and settle that first.
- If it is missing or still the template, find out how the project is
  started and tested, write the script, and show it to the user.
- It should start the real thing at least once. Passing unit tests do not
  prove that the app starts.

## 4. Work, and keep notes

- Keep `implementation-notes.md` (untracked, or in the PR description):
  every departure from the agreement, the option you took, and why.
- Read it first when you resume.
- Never weaken, skip or delete a check to make it pass.

## 5. Have someone else try to break it

For auth, billing, data deletion, migrations and concurrency:

- Give a fresh subagent or session the claims and the diff, not your
  reasoning. Ask it to disprove each claim by running the code.
- Report only the findings that survive, with the command that was run.

## 6. Report so the user knows where to look

1. The outcome, with before and after.
2. What you ran, and its result.
3. What you did **not** check.
4. Decisions you made alone.
5. The change that is hardest to undo. Ask the user to review that one.
6. What access or information you were missing.

If the check still fails, the first words are `NOT VERIFIED`.

## Reference

`docs/delegation.md` in the agents-md repo.
