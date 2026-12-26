# 把大任务交给 Agent

> 怎么把一个完整的结果交给 Agent，并且知道它到底做到了没有。
> Claude Code 和 Codex 用同一套配置。
> English: [`delegation.md`](./delegation.md)

其他章节规定 Agent 不能做什么，这一章讲怎么多交一点给它。任务能交多大，
通常不取决于模型，取决于没有你在场时，Agent 能不能检查自己的结果。

## 硬性规则

1. **"做完"由一条命令判定。** 每个仓库都有 `.agents/verify.sh`，
   退出码 0 才算做完，别的都不算。
2. **由 hook 来跑，不靠 Agent 记得。** 命令不通过，Agent 就不能结束这一轮。
3. **最多试三次，然后停下并写明 `NOT VERIFIED`。** 和
   [`agent-behavior.zh-CN.md`](./agent-behavior.zh-CN.md) §3 的上限一致。
4. **禁止为了通过而放松检查。**
5. **任务写清结果、边界、证明。** 只有步骤本身重要时（例如发版）才写步骤。
6. **文字不是保护。** 绝对不能改的路径要用权限规则或 hook，
   不能只在 `AGENTS.md` 里写一句话。

## 任务怎么写

```text
结果：导出 20,000 行用时低于 100 毫秒。
边界：输出和现在完全一致；不要动 src/billing/。
证明：.agents/verify.sh 通过；给我看前后用时。
先读代码，再问我那些会改变设计的问题，然后才做计划。
```

比平时的要求提高一级：不说"修这个测试"，说"找出测试不稳定的原因并修掉"。
先仔细看前几个结果，再扩大范围。

## 安装

```bash
git clone --depth 1 https://github.com/maweis1981/agents-md /tmp/agents-md
/tmp/agents-md/scripts/install-harness.sh .
# 然后把真正的检查写进 .agents/verify.sh
```

| 部件 | Claude Code | Codex |
| --- | --- | --- |
| 项目规则 | `CLAUDE.md`；没有时读 `AGENTS.md` | `AGENTS.md` |
| Stop hook | `.claude/settings.json` | `.codex/hooks.json` |
| Skill | `.claude/skills/`（链接） | `.agents/skills/` |
| 脚本和检查 | `.agents/hooks/verify-on-stop.sh`、`.agents/verify.sh` | 同样的文件 |
| 一次性目标 | `/goal <条件>` | `/goal <条件>` |
| 生效前提 | 信任这个文件夹 | 信任文件夹，再到 `/hooks` 里信任 hook |

只有 `CLAUDE.md` 的仓库，Codex 读不到任何规则。正文只留一份：在 `CLAUDE.md`
里用 `@AGENTS.md` 引入，或者把一个文件名链接到另一个。

## hook 做什么

- 拿工作区的内容和上次通过的版本比较。代码没变就不重跑；提交了也藏不住失败。
- 失败时，把最后 30 行输出和这是第几次交给 Agent。
- 三次之后放行，并告诉用户这份工作没有通过验证。

它用 stdout 上的 JSON 回答，不用退出码 2。当 stdout 为空、stderr 里有
`No such file` 或 `can't open` 时，Claude Code 会把退出码 2 当成无害的错误，
而测试失败时经常打印这类文字。我们在 Claude Code 2.1.358 上复现了：
测试没通过，这一轮照样结束。

## 已知限制

- 检查只覆盖你写进去的内容。通过不等于正确。
- 如果开工前检查就不通过，Agent 会去修你没让它修的问题。先保证起点是通过的。
- Codex 会跳过没有信任过、或改动过的 hook，在 `codex exec` 里跳过时没有任何
  提示（0.180.0）。每次更新后到 `/hooks` 里重新信任。
- `codex exec` 不显示 hook 自己发的 `NOT VERIFIED` 提示，所以脚本会要求 Agent
  把它写在最后一条消息里。自动化流程不要只靠这一点，自己或在 CI 里再跑一次
  `.agents/verify.sh`。
- hook 需要 `bash` 和 `git`。Windows 上用 Git Bash 或 WSL。

## 审查

让 Agent 按 [skill](../skills/ai-native-big-tasks/SKILL.md) 里的格式汇报，
然后先看最难撤回的改动：登录、支付、删除、数据库迁移。这几类改动，先让一个
全新的 Agent 试着推翻结论。在 Agent 团队里，适用更严格的
[跨模型 Judge](./agent-teams.zh-CN.md)。

## 重复的工作

同一件杂活交代过两次，就改成自动任务：一件事、一个仓库、只开草稿 PR，
并且允许"这次什么都不做"。盯住合并率，如果大部分 PR 都被拒，就改指令或停掉。

## 来源

- Addy Osmani，[How to hand Claude Code bigger work](https://x.com/addyosmani/status/2136723307953262903)
- Claude Code 文档：[hooks](https://code.claude.com/docs/en/hooks)、[memory](https://code.claude.com/docs/en/memory)
- Codex 文档：[hooks](https://learn.chatgpt.com/docs/hooks)、[skills](https://learn.chatgpt.com/docs/build-skills)、[long-running work](https://learn.chatgpt.com/docs/long-running-work)
