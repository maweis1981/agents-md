# CLAUDE.md

> Entry point for Claude Code in **<project-name>**.
> This project follows the [agents-md](https://github.com/maweis1981/agents-md)
> AI-native development standard (`v0.1.x`).

If you are Claude Code (or any AI agent) reading this file, follow the
rules below on every change. Hard rules are non-negotiable.

---

## Hard rules

1. **Never push to `main`.** Work on an `ai/<feature>` branch.
2. **Modify locally as much as you want; commit infrequently.** One
   commit per stable, coherent feature.
3. **Commit messages** follow Conventional Commits:
   `type: short summary` (`feat`, `fix`, `refactor`, `docs`, `chore`,
   `test`, `perf`, `build`, `ci`, `style`, `revert`). No `wip`, `tmp`,
   `update`, `fix`, `asdf`.
4. **One PR = one feature.** Open as a draft. Squash merge only.
5. **No `on: push` full deploys.** PR-only / manual dispatch only.
6. **DB migrations**: direct connection. Runtime: pooled connection.
   No "one migration per prompt"; aggregate schema changes first.
7. **Search before generating** — reuse components / utils / schemas
   instead of creating parallel ones.
8. **Cap retries at 3**, with a new hypothesis each time. Then stop
   and surface the failure.
9. **No polling loops.** Use webhooks / queues / events.
10. **Track material work in Issues.** Start only Ready work, keep
    Project status truthful, and link the implementation PR.

## Issue and Project tracking

- Find or create the canonical Issue in the repository that owns the
  primary deliverable before material implementation.
- For cross-repository outcomes, use one parent Issue and linked
  repository-specific sub-issues; declare dependencies explicitly.
- Confirm Definition of Ready, set ownership, record blockers, and update
  Status when reality changes.
- Link the Pull Request and mark Done only after Definition of Done is met.
- Without human authority, do not create a new commitment by changing
  Priority, Iteration, Target date, scope, or acceptance criteria.

## Project specifics (edit me)

- **Stack**: <e.g. Next.js + Prisma + Neon, deployed on Vercel>.
- **Migrations**: <e.g. `pnpm prisma migrate dev` with `DIRECT_URL`>.
- **Tests**: <e.g. `pnpm test`>.
- **Lint / type-check**: <e.g. `pnpm lint && pnpm typecheck`>.
- **Preview deploy**: <e.g. automatic on PR via Vercel>.
- **Production deploy**: <e.g. on merge to `main`>.

## Big tasks

- `.agents/verify.sh` decides whether work is done. Run it before you
  report; a Stop hook runs it too. Never weaken it to make it pass.
- Before planning: restate the task as outcome, limits and proof, read
  the code, then ask only what would change the design.
- After three failed attempts, stop. Start the report with `NOT VERIFIED`.
- Report what you ran, what you did not check, decisions you made alone,
  and the change that is hardest to undo.

## Pre-push checklist (run through every time)

- [ ] Branch is `ai/<feature>`.
- [ ] Commit message follows the format.
- [ ] No secrets / `.env` / credentials in the diff.
- [ ] Local tests / type-check pass.
- [ ] No infinite loops or pollers left running.
- [ ] If a migration: verified on a non-production DB; reversible or
      rollback documented.
- [ ] You are not pushing solely to see if CI passes.

## When in doubt

Stop. Surface the question. Do not guess at Git history changes,
migrations, deployments, or anything else with cross-system effects.

## Reference

Full spec: <https://github.com/maweis1981/agents-md/blob/main/STANDARDS.md>.
中文: <https://github.com/maweis1981/agents-md/blob/main/STANDARDS.zh-CN.md>.
Workflow: <https://github.com/maweis1981/agents-md/blob/main/docs/github-issues-projects.md>.
