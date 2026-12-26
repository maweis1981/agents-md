# AI-Native Development Standards

> Version `0.2.0` — AI-specific & platform-engineering expansion
>
> A specification for AI Agent behavior on Git, GitHub, CI/CD,
> databases and serverless infrastructure during high-velocity
> "vibe coding" development.
>
> 中文版本：[`STANDARDS.zh-CN.md`](./STANDARDS.zh-CN.md)

> **Canonical source.** This file is the single source of truth for
> the rules. Files under `docs/` expand on individual chapters;
> packages under `skills/` re-encode the same rules for AI agent
> consumption. When any of them disagree with this file, **this file
> wins** and the others must be updated.

---

## Goals

This standard constrains how AI Agents (Cursor, Claude Code, OpenAI
Agents, Devin, Windsurf and similar) commit, branch, deploy, migrate
and operate during a fast-moving development cycle.

It exists to:

- Prevent GitHub API rate-limit storms
- Prevent CI/CD storms
- Keep commit history readable
- Lower deploy cost
- Keep production stable
- Improve human ↔ AI collaboration efficiency

---

## 1. Core principles

### 1.1 Agents must not commit frequently

Forbidden:

- Committing on every file modification
- Committing on every prompt iteration
- Deploying on every code generation

Why: GitHub API limits, Actions cost explosion, deploy storms, polluted
history, unreadable diffs.

### 1.2 A commit is a "stable snapshot"

A commit is **not** the agent's thinking process. It is the state of
the system at a stable checkpoint.

### 1.3 Agents may modify frequently — but must commit infrequently

Allowed:

- High-frequency local modification
- Multi-round agent self-repair
- Continuous automated refactoring

Required:

- **Delay the commit** until the change is coherent.

---

## 2. Standard workflow (mandatory)

```
Create feature branch
    ↓
AI modifies locally, many rounds
    ↓
Once feature is complete: a single commit
    ↓
Push to feature branch
    ↓
Open PR
    ↓
Squash merge
    ↓
Land in main
```

---

## 3. Branching (mandatory)

### 3.1 Agents must not operate on `main` directly

Forbidden:

```bash
git checkout main
git push origin main
```

### 3.2 Agents must use a feature branch

Naming:

```
ai/<feature-name>
```

Examples:

```
ai/auth-system
ai/memory-agent
ai/landing-redesign
ai/chat-workflow
ai/vector-search
```

### 3.3 One feature ⇒ one branch

Forbidden: bundling unrelated features into the same branch.

### 3.4 Long-lived agent branches are forbidden

Agent branches must be **short-lived**. As soon as the feature is
coherent, merge.

---

## 4. Commits

### 4.1 No automatic commits

Disable:

- Auto Commit
- Auto Sync
- Auto Push

### 4.2 Commit frequency

Forbidden: commit on every change.
Recommended: one commit per stable, coherent feature.

### 4.3 Commit granularity

Allowed (good size):

- complete onboarding flow
- complete payment system
- complete auth module

Forbidden (too small):

- fix typo
- fix padding
- update prompt
- change color
- fix import

### 4.4 Commit message format

```
type: feature summary
```

Allowed `type` values: `feat`, `fix`, `refactor`, `docs`, `chore`,
`test`, `perf`, `build`, `ci`, `style`, `revert`.

Examples:

```
feat: complete onboarding workflow
feat: implement ai memory system
fix: resolve websocket reconnect issue
refactor: simplify vector search pipeline
```

### 4.5 Forbidden commit messages

```
update
fix
changes
wip
tmp
asdf
.
test
new
```

---

## 5. Push

### 5.1 No high-frequency push

Forbidden: pushing after every commit.

### 5.2 A push requires at least one of

- Feature complete
- Tests pass
- Page renders correctly
- Migration verified
- Deployment-ready

### 5.3 High-frequency modifications must stay local

Prefer local edits over remote pushes during exploration.

---

## 6. Pull requests

### 6.1 All AI branches merge through a PR

Forbidden: direct merge into `main`.

### 6.2 Squash merge is mandatory

GitHub repository settings:

```
Allow squash merging   = ON
Allow merge commit     = OFF
```

### 6.3 One PR = one feature

Forbidden: a single PR bundling multiple unrelated features.

### 6.4 A PR must be rollback-safe

- Schema is reversible
- Env vars are backwards-compatible
- Migration is safe to roll back

---

## 7. CI / CD (critical)

### 7.1 No push-triggered full deploy

Forbidden:

```yaml
on:
  push:
```

### 7.2 Recommended triggers

```yaml
on:
  pull_request:
# or
on:
  workflow_dispatch:
```

### 7.3 Agent branches never deploy to production

Allowed for agent branches:

- preview deploy
- staging deploy

### 7.4 Production deploys come from `main` only

### 7.5 High-frequency agent edits must be debounced

CI/CD must be:

- merged-triggered
- delay-triggered
- batched

Forbidden: build on every push.

---

## 8. Database (Neon / PostgreSQL)

### 8.1 Migrations must use a direct connection

Forbidden: running migrations through a pooled connection.

### 8.2 App runtime uses pooled connections

Allowed for:

- serverless runtime
- edge runtime
- AI chat API

### 8.3 No high-frequency migrations

Forbidden: running a migration after every schema tweak.
Recommended: aggregate schema changes, then migrate.

### 8.4 Neon branch usage

A Neon branch is a **database timeline**, not a git branch. Don't conflate
the two.

### 8.5 Import branch becomes production directly

Forbidden: trying to "merge" a Neon branch into `main`.
Recommended: swap `DATABASE_URL` instead.

---

## 9. Agent behavior constraints

### 9.1 Modify existing files first

Forbidden: generating large numbers of pointless new files.

### 9.2 Avoid duplication

No duplicate:

- components
- utilities
- schemas
- prompts

### 9.3 Search before generating

Before writing new code, an agent must search the codebase for an
existing:

- implementation
- API
- hook
- component

### 9.4 No infinite repair loops

Required:

- cap retries
- emit a reason for failure
- request human intervention

### 9.5 No continuous polling

Forbidden:

```js
while (true) {
  checkTask()
}
```

Recommended: event-driven, webhook-driven, queue-driven.

---

## 10. Serverless / AI infra

### 10.1 AI workflows are event-driven by default

Recommended triggers: messages, queues, webhooks.
Forbidden: always-on resident agents.

### 10.2 Databases must support scale-to-zero

Recommended: Neon, Turso, PlanetScale.

### 10.3 APIs are stateless

Short connections. Forbidden: permanent DB connections from short-lived
agents.

---

## 11. Recommended stack

**Git**: Feature branch · Squash merge · Conventional Commits
**CI/CD**: GitHub Actions · Preview deploy · PR-triggered build
**Database**: Neon · PostgreSQL · pgvector
**Runtime**: Vercel · Edge Functions · Serverless Functions
**ORM**: Prisma · Drizzle

---

## 12. Final principle of AI coding

**Agents may generate code at very high frequency.
The system must commit state at very low frequency.**

The end goals:

- High development velocity
- Low system churn
- High maintainability
- Low operating cost

---

## 13. Recommended project layout

```
project/
├── app/
├── components/
├── lib/
├── prompts/
├── workflows/
├── agents/
├── prisma/
├── scripts/
└── docs/
```

---

## 14. Recommended GitHub settings

### Branch protection on `main`

- Require PR
- Require review
- Require status checks
- Disable force push

### Merge strategy

- Enable: Squash merge
- Disable: Merge commit

---

## 15. Agent execution checklist (before push)

Before any push, the agent must verify:

- [ ] Feature is complete
- [ ] No obvious errors
- [ ] No duplicate files
- [ ] No infinite agent loops left running
- [ ] Migration has been verified
- [ ] Commit message is compliant
- [ ] Branch name is correct
- [ ] Will not trigger a deploy storm
- [ ] Will not leave a resident DB connection
- [ ] Can be squash-merged cleanly

---

## 16. Future direction

AI coding will gradually shift from:

`commit-driven`

toward:

`state-driven` · `semantic-diff-driven` · `workflow-driven`

Git itself was not designed for AI agent collaboration. Over time we
expect to see:

- semantic version control
- AST diff
- intent diff
- workflow snapshots
- AI-native IDE infrastructure

**This standard is, for now, the compatibility layer between AI coding
and traditional Git workflows.**

See [`docs/outlook.md`](./docs/outlook.md) for the long view.

---

## 17. AI-specific concerns

The original 16 sections cover Git, GitHub, CI, DB and serverless
hygiene — concerns that apply whether or not AI is involved. The
sections below cover concerns that arise *because* AI is involved.
Each has a dedicated chapter under `docs/`:

- **17.1 Secrets & credentials.** No long-lived PATs; OIDC short-term
  tokens; no `.env` in commits; pre-commit secret scanning. See
  [`docs/secrets.md`](./docs/secrets.md).
- **17.2 Prompts as code.** Versioned, reviewed, paired with evals,
  no inline > 10 lines. See [`docs/prompts.md`](./docs/prompts.md).
- **17.3 Evals for AI features.** Every prompt has a suite; PRs run
  it; regressions block merge; thresholds in repo. **When used as an
  LLM-as-judge, the judge model must come from a different family
  than the output it scores** — see the "Cross-model judge" section
  of `docs/evals.md`. See [`docs/evals.md`](./docs/evals.md).
- **17.4 Observability & cost guardrails.** Trace every LLM call,
  log prompt version + token + cost, redact PII, set per-session
  budget, run a circuit breaker. See
  [`docs/observability.md`](./docs/observability.md).
- **17.5 Machine-readable vendor docs.** Prefer fetching a vendor's
  `.md` endpoint (e.g. Vercel's `/design.md` and `/design.dark.md`,
  or an `llms.txt` index) over scraping HTML; when you are the
  vendor, publish your own at predictable paths. See
  [`docs/machine-readable-docs.md`](./docs/machine-readable-docs.md).

## 18. Platform engineering

- **18.1 IDP integration.** Connecting `agents-md` to Backstage /
  Harness IDP / Port / Cortex. See
  [`docs/idp-integration.md`](./docs/idp-integration.md).
- **18.2 CODEOWNERS & review routing.** AI diffs need extra review
  on high-blast-radius paths. See
  [`docs/codeowners.md`](./docs/codeowners.md).
- **18.3 Documentation freshness.** Couple doc paths to code paths;
  enforce same-PR doc updates; delete stale docs. See
  [`docs/doc-freshness.md`](./docs/doc-freshness.md).
- **18.4 DORA metrics, AI-adapted.** Keep all four DORA metrics;
  redefine Lead Time and Deployment Frequency to match AI cadence;
  split AI-authored from human-authored series. See
  [`docs/dora.md`](./docs/dora.md).

## 19. GitHub Issues and Projects workflow

GitHub Issues are the authoritative records for planned development work.
GitHub Projects provide planning metadata and views over those Issues; Pull
Requests provide implementation and review evidence. The same status,
priority, iteration, or scope decision MUST NOT be maintained in competing
locations.

### 19.1 Tracking and ownership

- An agent MUST find or create an Issue before material implementation work.
- The Issue MUST live in the repository that owns the primary deliverable.
- An agent MUST search for an existing Issue and MUST NOT create unlinked
  duplicates merely for board visibility.
- Cross-repository outcomes MUST use one parent Issue and repository-specific
  sub-issues. Dependencies MUST be explicit.
- Each implementation Pull Request MUST link to its Issue under the existing
  Pull Request and merge rules in this standard.

### 19.2 Fields and lifecycle

Use Project fields for structured values that are filtered, grouped, reported,
or automated. The recommended minimum is Status, Priority, Size or Estimate,
Iteration, and Area. A Target date MAY be added for a real deadline. Labels
MUST NOT duplicate those fields.

The baseline lifecycle is:

```text
Backlog -> Ready -> In Progress -> In Review -> Done
```

Teams MAY rename states but MUST preserve these meanings:

- **Backlog:** retained but uncommitted work.
- **Ready:** actionable, prioritized, owned, and unblocked work that satisfies
  Definition of Ready.
- **In Progress:** work actively owned and being implemented.
- **In Review:** reviewable implementation awaiting required review, checks,
  or acceptance.
- **Done:** work satisfying Definition of Done, including required merge and
  dependency completion.

Status MUST reflect current reality. Blockers MUST identify the blocker,
responsible party, and next review point; blocked work MUST NOT be hidden by
moving it to Backlog. Teams SHOULD set explicit WIP limits for In Progress and
In Review and SHOULD finish or unblock existing work before starting more.

### 19.3 Ready, Done, and iterations

Ready requires a clear outcome, observable acceptance criteria, known
ownership, identified dependencies, relevant security and rollout
considerations, an actionable size, authorized Priority, and no unresolved
scope contradiction. An underspecified Backlog item is not authorization to
invent product behavior.

Done requires satisfied acceptance criteria; completed code, tests,
documentation, migrations, and safeguards where applicable; passed checks and
reviews; the required merge or documented equivalent; resolved required
sub-issues and dependencies; and verifiable completion evidence in the Issue.
Cancelled or superseded work MUST be recorded as such, not as delivered.

Iterations are commitment windows, not Backlog containers. Only Ready work
SHOULD enter an Iteration. Incomplete work MUST be reviewed before it is moved
forward; scope, priority, estimate, risk, and ownership must be reconfirmed.

### 19.4 Automation and agent authority

Automation MAY add matching Issues, initialize Backlog status, mirror observed
Pull Request progress, and archive old Done items. It MUST NOT invent or assign
Priority, Iteration, Target date, acceptance criteria, or product scope without
an authorized policy. Automated transitions SHOULD be reversible and
auditable.

An agent MAY make clerical updates that reflect verified reality: add the
Issue to a Project, set ownership, link evidence, update Status, and record or
clear a blocker. Without explicit authority, an agent MUST NOT:

- create a new product or delivery commitment by changing Priority, Iteration,
  Target date, scope, or acceptance criteria;
- remove required cross-repository work;
- mark work Done before all completion conditions are met;
- close unresolved work to improve metrics; or
- infer approval from silence, assignment, or automation.

When Issue content, fields, and repository state conflict, the agent MUST
preserve evidence, identify the contradiction, and request a human decision.

For complete operating checklists, neutral multi-repository examples,
recommended views, and planning cadence, see
[`docs/github-issues-projects.md`](./docs/github-issues-projects.md).

---

## 20. Agent teams (orchestrated multi-agent runs)

Sections 1–19 describe a single agent. When you run multiple agents
in parallel (Lauren Tan / Cursor 2.0 / Grok Build / Claude Code
worktrees pattern), new failure modes appear that single-agent rules
don't cover. This section sets the orchestration contract.

### 20.1 Three mandatory roles

Every multi-agent run has:

- **Chief of Staff** — plans, assigns, monitors, aggregates. Does
  NOT write code.
- **Executor(s)** — do the work in their own isolated worktree /
  container. One task per Executor.
- **Judge(s)** — score Executor output against a pre-written
  rubric. Different model family from the Executor.

Flat "N equal agents sharing files" is forbidden.

### 20.2 Isolated workspaces

Each Executor runs in its own `git worktree` (or container / remote
VM). Agents MUST NOT share a working directory. Chief of Staff
aggregates Executor patches via `git format-patch`, not by having
Executors commit to a shared branch.

### 20.3 Cross-model judge

A Judge uses a different model family than the Executor it judges;
different vendor preferred when eval cost allows. Two-vote quorum
from different vendors beats a single strong Judge on disagreement-
cheap tasks. The Judge sees only the rubric and the output —
never the original task prompt, plan, or Executor self-report.

See §17.3 for the full cross-model judge contract.

### 20.4 Budget cap on Chief of Staff

Chief of Staff MUST have a hard budget cap (tokens + dollars + wall
time). On exceed: halt the whole fleet, surface to human. An
uncapped orchestrator burns through a quota in minutes.

### 20.5 Human reviews the aggregate

Human review happens on the aggregated Chief-of-Staff PR, not on
each Executor's intermediate branch. The Judge is how volume
scales; human review is the meta-gate. Executors MUST NOT open
their own PRs to `main`.

### 20.6 When not to use agent teams

For single-file changes under ~50 LOC, orchestration overhead
exceeds the work. Use a single agent. Agent teams pay off when at
least three of:

- Subtasks are genuinely independent.
- Each subtask ≥ 10 minutes of agent work.
- Rubric is writable before work starts.
- Human can't meaningfully review each subtask individually.
- Aggregated cost is bounded by a budget cap.

For the full chapter — Chief of Staff / Executor / Judge contracts,
5-layer validation stack, worktree lifecycle, anti-patterns,
minimum viable implementation — see
[`docs/agent-teams.md`](./docs/agent-teams.md).

---

## 21. Delegating big tasks

- Every repository MUST have one command that decides "done":
  `.agents/verify.sh`. Exit 0 means done.
- A Stop hook MUST run it in Claude Code and Codex. After three failed
  attempts the agent stops and reports `NOT VERIFIED`.
- Agents MUST NOT weaken, skip or delete a check to make it pass.
- A task SHOULD state outcome, limits and proof rather than steps. The
  agent asks what would change the design before it plans.
- The final report MUST say what was run, what was not checked, which
  decisions the agent made alone, and which change is hardest to undo.
- Paths that must never change MUST be protected by a permission rule or
  a hook, not by prose.

For setup, the shared hook and its known limits, see
[`docs/delegation.md`](./docs/delegation.md).
