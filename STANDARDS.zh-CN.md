# AI Agent Git / GitHub 开发规范（AI-Native Workflow）

> 版本 `0.2.0` —— AI 专属议题 + 平台工程扩展
>
> 一份关于 AI Agent 在 Git、GitHub、CI/CD、数据库和 Serverless
> 基础设施上行为方式的规范，针对 "vibe coding" 高速开发场景。
>
> English version: [`STANDARDS.md`](./STANDARDS.md)

> **权威源。** 本文件是规则的唯一 source of truth。`docs/` 下是按章节
> 展开，`skills/` 下是给 AI Agent 加载的同套规则的另一种编码。
> 三者出现分歧时，**以本文件为准**，其他文件必须对齐更新。

---

## 文档目标

本规范用于约束 AI Agent（Cursor / Claude Code / OpenAI Agent / Devin /
Windsurf 等）在高速开发环境中的代码提交、分支管理、CI/CD、数据库迁移与
部署行为。

目标：

- 防止 GitHub 提交限流
- 防止 CI/CD storm
- 保持 commit history 可读
- 降低 deploy 成本
- 保持生产环境稳定
- 提高 AI coding 协作效率

---

## 一、核心原则

### 1. AI 不允许频繁提交

禁止：

- 每次文件修改立即 commit
- 每次 prompt 调整立即 push
- 每次代码生成立即 deploy

原因：GitHub API 限流、Actions 爆炸、deploy storm、commit 污染、review 不可读。

### 2. Commit 是"阶段快照"

不是：人类思考过程
而是：某个稳定阶段的状态快照

### 3. AI 可以频繁修改

但：**不能频繁提交**。

允许：

- 高频本地修改
- 多轮 agent 修复
- 连续自动重构

但必须：**延迟 commit**。

---

## 二、标准工作流

```
创建 feature branch
    ↓
AI 本地连续修改
    ↓
功能完整后统一 commit
    ↓
Push 到 feature branch
    ↓
创建 PR
    ↓
Squash Merge
    ↓
进入 main
```

---

## 三、分支规范（强制）

### 1. AI 不允许直接操作 main

禁止：

```bash
git checkout main
git push origin main
```

### 2. AI 必须使用 feature branch

命名规范：

```
ai/<feature-name>
```

示例：

```
ai/auth-system
ai/memory-agent
ai/landing-redesign
ai/chat-workflow
ai/vector-search
```

### 3. 每个 feature 独立 branch

禁止：多个 unrelated feature 在同一 branch。

### 4. 长生命周期 branch 禁止

AI branch 必须**短生命周期**，功能完成立即合并。

---

## 四、Commit 规范

### 1. AI 不允许自动 commit

必须关闭：Auto Commit / Auto Sync / Auto Push。

### 2. Commit 频率

禁止：每次改动立即 commit
推荐：一个稳定功能完成后 commit

### 3. Commit 粒度

允许：

- 完整 onboarding flow
- 完整 payment system
- 完整 auth module

禁止：

- fix typo
- fix padding
- update prompt
- change color
- fix import

### 4. Commit message 格式

```
type: feature summary
```

允许的 `type`：`feat` / `fix` / `refactor` / `docs` / `chore` / `test`
/ `perf` / `build` / `ci` / `style` / `revert`。

示例：

```
feat: complete onboarding workflow
feat: implement ai memory system
fix: resolve websocket reconnect issue
refactor: simplify vector search pipeline
```

### 5. 禁止生成垃圾 commit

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

## 五、Push 规范

### 1. AI 不允许频繁 push

禁止：每次 commit 后 push。

### 2. Push 必须满足以下条件至少一个

- 功能完整
- 测试通过
- 页面稳定
- migration 已验证
- deployment ready

### 3. 高频修改必须本地缓存

AI 应优先**本地修改**而不是远程 push。

---

## 六、PR 规范

### 1. 所有 AI branch 必须通过 PR 合并

禁止：直接 merge 到 main。

### 2. 强制使用 Squash Merge

GitHub 设置：

```
Allow squash merging = ON
Allow merge commit  = OFF
```

### 3. 一个 PR 一个功能

禁止：一个 PR 包含多个 unrelated feature。

### 4. PR 必须可回滚

- schema 可回滚
- env 兼容
- migration 安全

---

## 七、CI / CD 规范（极其重要）

### 1. 禁止 push-triggered full deploy

禁止：

```yaml
on:
  push:
```

### 2. 推荐

```yaml
on:
  pull_request:
# 或
on:
  workflow_dispatch:
```

### 3. AI branch 不允许自动生产部署

仅允许：preview deploy / staging deploy。

### 4. Production deploy 只能来自 main branch

### 5. 高频 AI 修改必须 debounce

CI/CD 必须：合并触发 / 延迟触发 / 批量触发。
禁止：每次 push 自动 build。

---

## 八、数据库规范（Neon / PostgreSQL）

### 1. Migration 必须使用 Direct Connection

禁止：migration 使用 pooled connection。

### 2. App Runtime 使用 pooled connection

允许：serverless runtime / edge runtime / AI chat API。

### 3. AI 不允许频繁 migration

禁止：每次 schema 修改立即 migration
推荐：聚合 schema 修改、统一 migration

### 4. Neon Branch 使用规范

Neon branch 是**数据库时间线**，不是 git branch。

### 5. Import branch 直接作为生产 branch

禁止：尝试 merge branch → main
推荐：直接切换 `DATABASE_URL`

---

## 九、AI Agent 行为约束

### 1. AI 必须优先修改已有文件

禁止：无意义生成大量新文件。

### 2. AI 必须避免

- 重复组件
- 重复 util
- 重复 schema
- 重复 prompt

### 3. AI 修改前必须

- 搜索已有实现
- 搜索已有 API
- 搜索已有 hook
- 搜索已有 component

### 4. AI 不允许无限循环修复

必须：限制 retry 次数 / 输出失败原因 / 请求人工介入。

### 5. AI 不允许持续 polling

禁止：

```js
while (true) {
  checkTask()
}
```

推荐：event-driven / webhook-driven / queue-driven。

---

## 十、Serverless / AI Infra 规范

### 1. 所有 AI Workflow 优先 event-driven

推荐：消息触发 / 队列触发 / webhook 触发。
禁止：常驻 agent。

### 2. 数据库必须支持 scale-to-zero

推荐：Neon / Turso / PlanetScale。

### 3. API 必须无状态

推荐：短连接、请求即结束。
禁止：永久 DB connection。

---

## 十一、推荐技术栈

**Git**：Feature Branch · Squash Merge · Conventional Commit
**CI/CD**：GitHub Actions · Preview Deploy · PR Triggered Build
**Database**：Neon · PostgreSQL · pgvector
**Runtime**：Vercel · Edge Functions · Serverless Functions
**ORM**：Prisma · Drizzle

---

## 十二、AI Coding 最终原则

**AI 可以高频生成代码，但系统必须低频提交状态。**

最终目标：

- 高开发速度
- 低系统震荡
- 高可维护性
- 低运维成本

---

## 十三、推荐目录结构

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

## 十四、推荐 GitHub 设置

### Branch Protection（main）

- Require PR
- Require review
- Require status checks
- Disable force push

### Merge Strategy

- 开启：Squash merge
- 关闭：Merge commit

---

## 十五、AI Agent 执行 Checklist（push 前）

- [ ] Feature 完整
- [ ] 无明显报错
- [ ] 无重复文件
- [ ] 无死循环 agent
- [ ] Migration 已验证
- [ ] Commit message 合规
- [ ] Branch 命名正确
- [ ] 不会触发 deploy storm
- [ ] 不会导致 DB 常驻连接
- [ ] 可以 squash merge

---

## 十六、未来演化方向

未来 AI Coding 会从：

`commit-driven`

逐渐转向：

`state-driven` · `semantic-diff-driven` · `workflow-driven`

Git 本身并不是为 AI Agent 协作设计的。未来会逐渐出现：

- semantic version control
- AST diff
- intent diff
- workflow snapshot
- AI-native IDE infra

**当前规范是 AI Coding 时代下，对传统 Git 工作流的兼容层。**

更完整的展望见 [`docs/outlook.zh-CN.md`](./docs/outlook.zh-CN.md)。

---

## 十七、AI 专属议题

前 16 节覆盖 Git / GitHub / CI / DB / Serverless 卫生 —— 不论是否
有 AI 参与都适用的议题。下面这几节是**因为有 AI 参与**而出现的议题。
每一节都在 `docs/` 下有专章：

- **17.1 Secrets 与凭据**：禁止 long-lived PAT；OIDC 短期 token；
  `.env` 不入库；pre-commit secret 扫描。
  见 [`docs/secrets.zh-CN.md`](./docs/secrets.zh-CN.md)。
- **17.2 Prompt 即代码**：版本化、review、和 eval 配对、超 10 行不准
  inline。见 [`docs/prompts.zh-CN.md`](./docs/prompts.zh-CN.md)。
- **17.3 AI 功能的 Evals**：每个 prompt 一套 eval；PR 跑；回归阻断
  合并；阈值入库。**作为 LLM-as-judge 用时，Judge 模型必须和被判
  输出来自不同模型家族** —— 见 `docs/evals.zh-CN.md` 的"跨模型 Judge"
  一节。见 [`docs/evals.zh-CN.md`](./docs/evals.zh-CN.md)。
- **17.4 可观测性与成本闸**：每次 LLM 调用 trace；记 prompt 版本 +
  token + 成本；PII 脱敏；per-session 预算；熔断器。
  见 [`docs/observability.zh-CN.md`](./docs/observability.zh-CN.md)。
- **17.5 机器可读的 vendor 文档**：优先 fetch vendor 的 `.md` 端点
  （比如 Vercel 的 `/design.md` 和 `/design.dark.md`，或 `llms.txt`
  索引），不要先抓 HTML；自己是 vendor 时，把自己的 `.md` 发到可预测
  路径上。见 [`docs/machine-readable-docs.zh-CN.md`](./docs/machine-readable-docs.zh-CN.md)。

## 十八、平台工程

- **18.1 IDP 接入**：连接 Backstage / Harness IDP / Port / Cortex。
  见 [`docs/idp-integration.zh-CN.md`](./docs/idp-integration.zh-CN.md)。
- **18.2 CODEOWNERS 与 review 路由**：AI diff 对高爆炸路径需要额外
  review。见 [`docs/codeowners.zh-CN.md`](./docs/codeowners.zh-CN.md)。
- **18.3 文档新鲜度**：耦合 doc 路径与代码路径；强制同 PR 更新；
  删过期。见 [`docs/doc-freshness.zh-CN.md`](./docs/doc-freshness.zh-CN.md)。
- **18.4 AI 修正版 DORA**：保留四个 DORA 指标；按 AI 节奏重定义
  Lead Time 和 Deployment Frequency；AI 作者与人类作者分线跟踪。
  见 [`docs/dora.zh-CN.md`](./docs/dora.zh-CN.md)。

## 十九、GitHub Issues 与 Projects 工作流

GitHub Issues 是已计划开发工作的权威记录。GitHub Projects 提供基于
Issue 的计划元数据与视图；Pull Request 提供实施与评审证据。不得在
多个相互竞争的位置维护同一状态、优先级、迭代或范围决策。

### 19.1 追踪与归属

- 代理在进行实质性实施工作前必须查找或创建 Issue。
- Issue 必须位于主要交付物所属的仓库。
- 代理必须先搜索已有 Issue，不得仅为了看板可见性创建未关联的重复
  Issue。
- 跨仓库结果必须使用一个父 Issue 和各仓库专属的子 Issue，依赖关系
  必须明确。
- 每个实施 Pull Request 都必须关联其 Issue，并遵循本标准已有的 Pull
  Request 与合并规则。

### 19.2 字段与生命周期

需要筛选、分组、报告或自动化的结构化值应使用 Project 字段。推荐的
最低配置为 Status、Priority、Size 或 Estimate、Iteration 和 Area；真实
截止日期可以增加 Target date。标签不得重复这些字段。

基础生命周期是：

```text
Backlog -> Ready -> In Progress -> In Review -> Done
```

团队可以重命名状态，但必须保留以下含义：

- **Backlog：** 保留但尚未承诺的工作。
- **Ready：** 满足 Definition of Ready、可执行、已排优先级、已有归属且
  无阻塞的工作。
- **In Progress：** 已由明确负责人积极实施的工作。
- **In Review：** 可评审的实施正在等待必要评审、检查或验收。
- **Done：** 满足 Definition of Done，包括完成所需合并与依赖的工作。

Status 必须反映当前事实。阻塞记录必须指出阻塞项、责任方和下次检查点；
不得通过把被阻塞工作移至 Backlog 来隐藏它。团队应该为 In Progress 和
In Review 设置明确的 WIP 限制，并应该先完成或解除现有工作的阻塞，再
开始更多工作。

### 19.3 Ready、Done 与迭代

Ready 要求：结果清晰、验收标准可观察、归属已知、依赖已识别、已考虑
相关安全与发布事项、规模可执行、Priority 已获授权且不存在未解决的范围
矛盾。描述不足的 Backlog 条目不构成擅自发明产品行为的授权。

Done 要求：满足验收标准；按需完成代码、测试、文档、迁移和保障措施；
通过检查与评审；完成所需合并或仓库规定的等价流程；解决必需的子 Issue
与依赖；并在 Issue 中留下可验证的完成证据。取消或被取代的工作必须如实
记录，不得呈现为已经交付。

Iteration 是承诺窗口，不是 Backlog 容器。只有 Ready 工作应该进入
Iteration。未完成工作移入下一迭代前必须经过评审，并重新确认范围、
优先级、估算、风险与负责人。

### 19.4 自动化与代理权限

自动化可以加入符合条件的 Issue、初始化 Backlog 状态、同步已观察到的
Pull Request 进展，以及归档旧的 Done 条目。未经获授权策略提供决策，
自动化不得发明或分配 Priority、Iteration、Target date、验收标准或产品
范围。自动转换应该可逆且可审计。

代理可以执行反映已验证事实的事务性更新：将 Issue 加入 Project、设置
负责人、关联证据、更新 Status，以及记录或清除阻塞。未经明确授权，代理
不得：

- 通过修改 Priority、Iteration、Target date、范围或验收标准形成新的
  产品或交付承诺；
- 移除必需的跨仓库工作；
- 在满足全部完成条件前将工作标记为 Done；
- 为改善指标而关闭未解决工作；
- 将沉默、任务指派或自动化推断为批准。

当 Issue 内容、字段与仓库事实冲突时，代理必须保留证据、指出矛盾并请求
人工决策。

完整操作检查清单、中立的多仓库示例、推荐视图与计划节奏见
[`docs/github-issues-projects.zh-CN.md`](./docs/github-issues-projects.zh-CN.md)。

---

## 二十、Agent 团队（编排式多 Agent 运行）

一至十九节描述的是**单个 Agent**。当你同时跑多个 Agent（Lauren Tan /
Cursor 2.0 / Grok Build / Claude Code worktrees 模式）时，会出现
单 Agent 规则不覆盖的新失败模式。这一节约定编排契约。

### 20.1 三个必备角色

每次多 Agent 运行必须有：

- **Chief of Staff** —— 规划、分派、监控、聚合。**不写代码**。
- **Executor** —— 在自己隔离的 worktree / 容器里干活。一个 Executor
  一个任务。
- **Judge** —— 按预先写好的 rubric 给 Executor 输出打分。**和被判
  Executor 不同模型家族**。

**禁止扁平的"N 个平权 Agent 共享文件"。**

### 20.2 隔离工作区

每个 Executor 在自己的 `git worktree`（或容器 / 远程 VM）里运行。
**Agent 禁止共享工作目录**。Chief of Staff 用 `git format-patch`
聚合 Executor 的 patch，**不是**让 Executor 们都往同一个分支提交。

### 20.3 跨模型 Judge

Judge 的模型家族必须和被判 Executor 不同；eval 成本允许时优先跨厂商。
在分歧好解决的任务上，**两个不同厂商 Judge 多数票**胜过单个强 Judge。
Judge **只**看 rubric + 输出 —— 不给原任务 prompt、不给 plan、
不给 Executor 自述。

完整跨模型 Judge 契约见 §17.3。

### 20.4 Chief of Staff 硬预算

Chief of Staff 必须有硬性预算上限（token + 美元 + 墙钟时间）。
超限 → **停住整个 fleet**，上报人类。无 cap 的编排器几分钟烧光额度。

### 20.5 人类 review 看聚合

人类 review 在 Chief of Staff 聚合后的 PR 上，**不是**每个 Executor
中间分支上。Judge 是让体量能上去的那一层；人类 review 是 meta-gate。
**Executor 禁止自己开 PR 到 `main`**。

### 20.6 什么时候**不**用 Agent 团队

单文件改动 < ~50 LOC 时，编排开销比工作本身还大。用单个 Agent。
Agent 团队的回报出现在至少满足三条时：

- 子任务天然独立。
- 每个子任务 ≥ 10 分钟 Agent 工作量。
- Rubric 开工前就能写出来。
- 人类没法有意义地单独 review 每个子任务。
- 聚合成本有预算 cap。

完整章节（Chief of Staff / Executor / Judge 契约、5 层验证栈、
worktree 生命周期、反模式、最小可用实现）见
[`docs/agent-teams.zh-CN.md`](./docs/agent-teams.zh-CN.md)。

---

## 21. 把大任务交给 Agent

- 每个仓库**必须**有一条判定"做完"的命令：`.agents/verify.sh`。
  退出码 0 才算做完。
- Claude Code 和 Codex 里都**必须**由 Stop hook 运行它。失败三次后，
  Agent 停下并写明 `NOT VERIFIED`。
- Agent **禁止**为了通过而放松、跳过或删除检查。
- 任务**应该**写结果、边界和证明，而不是步骤。Agent 做计划前，先问
  那些会改变设计的问题。
- 最后的汇报**必须**写明：跑了什么、没检查什么、自己做了哪些决定、
  哪处改动最难撤回。
- 绝对不能改的路径，**必须**用权限规则或 hook 保护，不能只靠文字。

安装方法、共用的 hook 和已知限制见
[`docs/delegation.zh-CN.md`](./docs/delegation.zh-CN.md)。
