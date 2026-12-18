# Orca CLI 核心参考手册

> 纯命令行操作全覆盖 — 适用于脚本、CI/CD、远程服务器、Agent 编排
> 版本：v1.0 | 基于 `orca skills get orca-cli` 官方指南整合 | 更新：2026-12-18

---

## 目录

1. [环境准备与 CLI 选择](#11-环境准备与-cli-选择)
2. [Worktree 全生命周期管理](#12-worktree-全生命周期管理)
3. [Agent 启动、管理、通信](#13-agent-启动管理通信)
4. [终端操作与分屏布局](#14-终端操作与分屏布局)
5. [Agent 间消息传递 (邮件系统)](#15-agent-间消息传递-邮件系统)
6. [子话题与工作树评论](#16-子话题与工作树评论)
7. [自动化与定时任务](#17-自动化与定时任务)
8. [Bots 常驻与操作](#18-bots-常驻与操作)
9. [原生文件夹/远程访问支持](#19-原生文件夹远程访问支持)
10. [Skill 系统](#110-skill-系统)
11. [内置浏览器控制 (CLI模式)](#111-内置浏览器控制-cli模式)
12. [搜索与会话历史](#112-搜索与会话历史)
13. [插件系统 (CLI视角)](#113-插件系统-cli视角)
14. [常用命令速查表](#114-常用命令速查表)
15. [最佳实践与避坑指南](#115-最佳实践与避坑指南)

---

## 1.1 环境准备与 CLI 选择

### 可执行文件选择优先级

| 优先级 | 环境 | 命令 | 说明 |
|--------|------|------|------|
| 1 | 设置了 `ORCA_CLI_COMMAND` | 该变量值 | Orca 启动的会话自动导出 |
| 2 | 开发环境 (`ORCA_DEV_REPO_ROOT`) | `orca-dev` | `pnpm build:cli` 后可用 |
| 3 | Linux 非 Orca 托管终端 | `orca-ide` | **避免裸 `orca`** (启动 GNOME 屏幕阅读器) |
| 4 | 其他情况 | `orca` | 生产环境标准命令 |

> **最佳实践**：脚本中始终使用完整路径或别名，避免歧义。

### 获取版本匹配指南

```bash
# 完整指南 (Markdown，推荐阅读)
orca skills get orca-cli

# 特定参考文档 (按需加载)
orca skills get orca-cli --reference references/browser.md
orca skills get orca-cli --reference references/automations.md
orca skills get orca-cli --reference references/bots.md
orca skills get orca-cli --reference references/plugins.md
orca skills get orca-cli --reference references/artifacts.md
orca skills get orca-cli --reference references/slack-cards.md
orca skills get orca-cli --reference references/composio.md
orca skills get orca-cli --reference references/google-setup.md
orca skills get orca-cli --reference references/bot-import.md

# 列出所有可用参考文档
orca skills get orca-cli --references
```

### 查看已安装 Agent

```bash
orca agent installed --json
```

输出示例：
```json
{
  "agents": [
    {"id": "codex", "default": true},
    {"id": "claude", "default": false},
    {"id": "gemini", "default": false}
  ]
}
```
- `agents[].id`：有效的 `--agent` 值
- `default: true`：用户的默认 Agent

---

## 1.2 Worktree 全生命周期管理

### 核心概念

**Worktree ID 格式**：`<repoId>::<worktreePath>`，如 `repo-123::/Users/me/orca/fix-login`

### 仓库管理

```bash
# 列出所有仓库
orca repo list --json

# 查看仓库详情
orca repo show --repo id:<repoId> --json

# 添加 Git 仓库
orca repo add --path /abs/repo --json

# 添加原生文件夹 (非 Git 目录，或多仓库父目录)
orca repo add --path /abs/folder --kind folder --json

# 设置外部工作树可见性
orca repo set --repo id:<repoId> --external-worktree-visibility show --json

# 隐藏/显示仓库
orca repo hide --repo id:<repoId> --json
orca repo unhide --repo id:<repoId> --json

# 设置基准引用
orca repo set-base-ref --repo id:<repoId> --ref origin/main --json

# 搜索引用
orca repo search-refs --repo id:<repoId> --query main --limit 10 --json
```

### 创建 Worktree

#### 同项目创建 (最常用)

```bash
# 创建子工作树 (基于当前工作树)
orca worktree create --name related-task --parent-worktree active --json

# 创建子工作树并启动 Agent
orca worktree create --name child-task --parent-worktree active --agent codex --prompt "修复登录 bug" --json

# 创建独立顶层工作树 (无父级)
orca worktree create --name independent-task --no-parent --json

# 基于 PR 创建审查工作树
orca worktree create --name review-task --parent-worktree active --pr 123 --json
```

#### 跨项目/原生文件夹创建

```bash
# 指定仓库
orca worktree create --repo id:<repoId> --name folder-child --parent-worktree folder:<folderId> --json

# 将现有工作树附加到原生文件夹
orca worktree set --worktree id:<repoId>::<worktreePath> --parent-worktree folder:<folderId> --json
```

### Worktree 常用操作

```bash
# 列出仓库的所有工作树
orca worktree list --repo id:<repoId> --json

# 查看当前活跃工作树
orca worktree current --json

# 查看工作树详情
orca worktree show --worktree <selector> --json

# 查看工作树树状结构 (含 Agent 状态)
orca worktree ps --json
orca worktree ps --agent-wait --json

# 设置显示名称
orca worktree set --worktree id:<repoId>::<worktreePath> --display-name "My Task" --json

# 设置工作树评论 (状态行)
orca worktree set --worktree active --comment "fix implemented; running integration tests" --json

# 设置卡片状态: todo, in-progress, in-review, completed
orca worktree set --worktree active --workspace-status in-review --json

# 标记未读/已读 (侧边栏红点)
orca worktree set --worktree active --unread --json
orca worktree set --worktree active --read --json

# 设置父工作树 / 取消父子关系
orca worktree set --worktree id:<repoId>::<worktreePath> --parent-worktree id:<parentRepoId>::<parentPath> --json
orca worktree set --worktree id:<repoId>::<worktreePath> --no-parent --json

# 关联 PR / GitLab Issue / MR
orca worktree set --worktree active --pr 123 --json
orca worktree set --worktree active --gitlab-issue '#42' --gitlab-mr '!77' --json

# 删除工作树
orca worktree rm --worktree id:<repoId>::<worktreePath> --force --json
```

### 审查与 Issue 关联

```bash
# 列出工作树的关联引用
orca reference list --worktree name:api --json

# 添加引用 (支持完整 URL 或 Jira 键)
orca reference add https://github.com/acme/api/pull/5123 https://linear.app/acme/issue/STA-1234 --worktree name:api --json
orca reference add ENG-123 --reference-site <jira-site-id> --worktree name:api --json

# 移除引用
orca reference remove https://github.com/acme/api/pull/5123 --worktree name:api --json
orca reference remove --key <key-from-list> --worktree name:api --json

# 创建工作树时预置引用
orca worktree create --name fix --parent-worktree active --reference https://github.com/acme/api/pull/5123 --reference https://linear.app/acme/issue/STA-1234 --json

# 搜索引用关联的工作树
orca reference find STA-1234 --json
```

### 关键参数对照表

| 参数 | 说明 | 适用场景 |
|------|------|----------|
| `--parent-worktree active` | 当前工作区的子 worktree | 功能开发、Bug 修复、Code Review |
| `--no-parent` | 独立顶层 worktree | 独立实验、Bug 复现、重构 |
| `--pr <number>` | 从 PR 创建 | Code Review |
| `--agent <id>` | 同时启动 Agent | 需要立即开始工作 |
| `--prompt <text>` | 发送初始提示词 | 配合 `--agent` 使用 |
| `--model <id>` / `--effort <level>` | 指定模型和推理强度 | 复杂任务需更强模型 |
| `--surface chat\|terminal` | 指定界面类型 | 用户明确要求 chat/terminal |
| `--setup run\|skip\|inherit` | 控制 repo setup hooks | 默认 inherit 跟随仓库策略 |

> **血统 ≠ Git 基准**：`--parent-worktree` 只建立 Orca 血统(上下文)，分支基准由 `--base-branch` 单独指定。独立顶层工作树用 `--no-parent` + 省略 `--base-branch`，让 Orca 用仓库默认基准。

---

## 1.3 Agent 启动、管理、通信

### 两种启动方式

| 场景 | 命令 | 说明 |
|------|------|------|
| 新检出 + 新 Agent | `worktree create --agent` | 创建新工作树并启动 Agent |
| 现有工作树 + 新 Agent | `agent launch` | 在现有工作树中启动 Agent |

### 创建工作树时启动 Agent

```bash
# 基础启动
orca worktree create --name task --parent-worktree active --agent codex --prompt "hi" --json

# 指定模型和推理强度
orca worktree create --name task --parent-worktree active --agent codex --model gpt-6-astra --effort high --prompt "复杂任务" --json

# 指定界面类型 (chat/terminal)
orca worktree create --name task --parent-worktree active --agent codex --surface chat --prompt "hi" --json

# 配置 repo setup
orca worktree create --name task --parent-worktree active --agent claude --setup run --json
orca worktree create --name task --parent-worktree active --setup skip --json
```

### 在现有工作树中启动 Agent

```bash
# 基础启动
orca agent launch --agent codex --worktree id:<repoId>::<worktreePath> --prompt "任务简述" --json

# 指定模型和界面
orca agent launch --agent claude --worktree active --model opus --effort high --surface terminal --prompt "任务" --json
```

### Agent 列表与状态

```bash
# 列出当前宿主机的所有 Agent
orca agent list --json

# 查看单个 Agent 位置
orca agent show <orca_session_id> --json

# 读取 Agent 对话历史/终端记录
orca agent read <orca_session_id> --json
```

**关键字段说明**：
- `orcaSessionId`：格式 `orca_session_id:<id>`，聊天保持不变，终端 Agent `/clear` 后会变
- `kind`：`chat` 或 `terminal`
- `state`：`working`（进行中）、`done`（完成）、缺失（未知）

### 向聊天 Agent 发送消息

```bash
# 发送消息 (排队)
orca agent send <orca_session_id> "消息内容" --json

# 立即插入当前轮次 (而非排队)
orca agent send <orca_session_id> "消息内容" --now --json

# 等待回复
orca agent wait <requestId> --timeout 60 --json
```

> **注意**：终端 Agent 不支持 `agent send`，需使用 `orchestration send`。

---

## 1.4 终端操作与分屏布局

### 终端基础命令

```bash
# 列出工作树的终端
orca terminal list --worktree id:<repoId>::<worktreePath> --json

# 包含视觉布局 (标签页/面板拓扑)
orca terminal list --worktree active --include-visual-layouts --json

# 查看终端详情
orca terminal show --terminal <handle> --json

# 读取终端输出 (去除转义序列)
orca terminal read --terminal <handle> --json

# 读取最后 N 行 (游标分页)
orca terminal read --terminal <handle> --cursor <cursor> --limit 1000 --json

# 读取当前屏幕 (渲染后的画面，适合 TUI/进度条)
orca terminal read --terminal <handle> --screen --json

# 发送文本 + 回车
orca terminal send --terminal <handle> --text "npm test" --enter --json

# 等待终端退出
orca terminal wait --terminal <handle> --for exit --timeout-ms 5000 --json

# 等待 TUI 空闲 (适合 Claude Code、Codex 等 Agent CLI)
orca terminal wait --terminal <handle> --for tui-idle --timeout-ms 300000 --json
```

### 终端创建与布局

```bash
# 创建新终端
orca terminal create --json
orca terminal create --title "Worker" --json
orca terminal create --worktree active --command "pnpm dev" --json

# 分割面板
orca terminal split --terminal <handle> --direction vertical --json      # 左右分割
orca terminal split --terminal <handle> --direction horizontal --command "npm test" --json  # 上下分割

# 重命名标签页
orca terminal rename --terminal <handle> --title "New Name" --json

# 设置面板标题
orca terminal set-pane-title --terminal <handle> --title "REVIEWER" --json

# 切换到指定终端 (仅用户请求时使用)
orca terminal switch --terminal <handle> --json

# 关闭单个终端
orca terminal close --terminal <handle> --json

# 关闭工作树所有终端
orca terminal close --worktree id:<repoId>::<worktreePath> --all --json
```

### 终端使用规范

| 规则 | 说明 |
|------|------|
| `--terminal` 可选 | 省略表示当前工作树的活跃终端 |
| 读后写 | `terminal send` 前先 `terminal read`，除非输入显而易见 |
| 不要用于 Agent 通信 | 给其他 Agent 发消息用 `orchestration send` |
| `--screen` vs `--cursor` | 互斥；需要看渲染画面用 `--screen` |
| 批量关闭 | 失败视为 `unverifiable`，不要重试 |
| 休眠而非关闭 | 需恢复时用工作树 Sleep，不是 `terminal close` |

### 终端标题体系

| 标题类型 | 位置 | 设置方式 | 稳定性 |
|----------|------|----------|--------|
| 标签页标题 | 标签栏 | `terminal rename` | 稳定 |
| 面板标题 | 面板左上角 | `terminal set-pane-title` | 稳定，推荐用于查找 |
| 运行程序标题 | 标签页(自动) | 由程序自动更新 | **不稳定**，Agent 不断重绘 |

> **重要**：运行程序标题会被 Agent 不断重绘，**不要**用它来查找终端。请用面板标题或 `worktree ps` 的 `paneKey`。

---

## 1.5 Agent 间消息传递 (邮件系统)

### 核心原则

> **永远使用 Orca 邮件系统 (`orchestration send`) 进行 Agent 间通信，绝不要向终端输入模拟按键。**

### 发送邮件

```bash
# 基础发送
orca orchestration send --to <terminal_handle_or_orca_session_id> --subject "主题" --body "正文" --json

# 指定类型
orca orchestration send --to <target> --type question|dispatch|merge_ready|handoff --subject "主题" --body "正文" --json

# 从文件读取正文 (多行文本)
orca orchestration send --to <target> --subject "主题" --body-file <path> --json
```

**邮件类型**：
- `question`：需要回答，接收方获得回复提示
- `dispatch`：分配任务
- `merge_ready`：分支准备合并
- `handoff`：移交工作
- 无类型：`status`，单纯更新，无需回复

### 寻址目标

| 目标类型 | 标识符 | 来源 |
|----------|--------|------|
| 终端 Agent | `term_...` handle | `worktree create` 返回的 `launch.outcome.handle` 或 `terminal list` |
| 聊天 Agent | `orca_session_id:<id>` | `agent list` 或 `agent launch` 返回 |
| 监督式 Worker | `dispatch:<id>` | `orchestration worker-start` 返回 |
| 协调器 | `run:<id>` | `orchestration run-create` 返回 |

### 回复邮件

```bash
# 回复
orca orchestration reply --id <message_id> --body "回答内容" --json
orca orchestration reply --id <message_id> --body-file <path> --json
```

### 检查邮箱

```bash
# 查看未读邮件 (渲染为 Agent 可读格式)
orca orchestration check --peek --format --json

# 等待特定类型邮件
orca orchestration check --wait --types question,dispatch --json
```

### 跨服务器通信

```bash
# 发送到配对服务器的 Agent
orca orchestration send --on <server> --to <term_...|orca_session_id:...> --subject "主题" --body "正文" --json

# 发送到配对服务器的 Bot
orca orchestration send --on <server> --to bot:<name> --subject "主题" --body "正文" --json

# 回复跨服务器邮件 (始终用本地命令)
orca orchestration reply --id <msg_id> --body "回答" --json
```

---

## 1.6 子话题与工作树评论

### 工作树评论

工作树评论是工作区卡片上的**简短状态行**，在关键节点更新：

```bash
orca worktree set --worktree active --comment "fix implemented; running integration tests" --json
```

**更新时机**：
- 复现 bug 后
- 实现修复后
- 验证通过后
- 移交工作前
- 遇到阻塞时

**原则**：保持简短、当前、可执行。

### 卡片状态

```bash
# 状态值：todo, in-progress, in-review, completed
orca worktree set --worktree active --workspace-status in-review --json

# 标记未读/已读 (侧边栏红点)
orca worktree set --worktree active --unread --json
orca worktree set --worktree active --read --json
```

### 子话题模式 (通过工作树层级实现)

Orca 通过**工作树父子关系**实现子话题：

```bash
# 创建子任务工作树
orca worktree create --name subtask-1 --parent-worktree active --agent codex --prompt "子任务描述" --json

# 查看工作树层级
orca worktree ps --json
orca worktree ps --agent-wait --json
```

**父子关系语义**：
- 父工作树提供**血统/上下文**，非 Git 基准分支
- 独立顶层工作树用 `--no-parent` + 省略 `--base-branch`
- 只有用户明确要求"堆叠工作"或"基于当前分支"时才用当前特性分支为基准

---

## 1.7 自动化与定时任务

### 项目自动化 (定时任务)

```bash
# 列出自动化
orca automations list --json

# 查看详情
orca automations show <automationId> --json

# 创建定时自动化 (每天 9 点)
orca automations create --name "Daily review" --trigger daily --time 09:00 --prompt "Review open changes" --provider codex --repo id:<repoId> --json

# Cron 表达式 (仅工作日 9:30)
orca automations create --name "Weekday triage" --trigger "0 9 * * 1-5" --prompt "Triage issues" --provider claude --repo path:/abs/repo --disabled --json

# 每小时，复用现有工作树会话
orca automations create --name "Inbox digest" --trigger hourly --prompt "Summarize unread mail" --provider codex --workspace active --reuse-session --json

# 编辑自动化
orca automations edit <automationId> --trigger weekdays --time 09:30 --fresh-session --json

# 立即运行 (跳过预检查)
orca automations run <automationId> --json

# 查看运行历史
orca automations runs --id <automationId> --json

# 取消运行中任务
orca automations cancel-run <automationId> --run <runId> --json

# 删除自动化
orca automations remove <automationId> --json
```

### 调度语法

| 类型 | 语法 | 示例 |
|------|------|------|
| 每小时 | `hourly` | `--trigger hourly` |
| 每天 | `daily` + `--time HH:MM` | `--trigger daily --time 09:00` |
| 工作日 | `weekdays` + `--time HH:MM` | `--trigger weekdays --time 09:30` |
| 每周 | `weekly` + `--time HH:MM` + `--day 0-6` | `--trigger weekly --time 10:00 --day 1` |
| Cron | 5 字段 | `--trigger "0 9 * * 1-5"` |
| RRULE | `FREQ=...` | `--trigger "FREQ=WEEKLY;BYDAY=MO,WE,FR;BYHOUR=9;BYMINUTE=30"` |

### 预检查

```bash
# 创建时指定预检查命令
orca automations create --name "Deploy" --trigger daily --time 02:00 --prompt "Deploy" --provider codex --repo id:<repoId> --precheck "npm test" --precheck-timeout 120 --json
```

- 退出码 `0`：继续执行
- 非 `0`/报错/超时：跳过本次运行 (状态 `skipped_precheck`)
- `automations run` 手动触发**跳过**预检查

### Bot 自动化 (事件驱动)

```bash
# 查看 Bot 支持的触发器 (每次创建/编辑前必跑！)
orca automations trigger-options --bot <name> --json

# Slack 提及触发
orca automations create --bot <name> --name "Deploy pings" --prompt "Answer it" --on "slack.mentioned in=C0123ABCD" --json

# GitHub CI 失败触发
orca automations create --bot <name> --name "CI failed" --prompt "Fix what fails" --on "github.ci_failed in=owner/repo" --json

# 单次提醒
orca automations create --bot <name> --name "Stretch break" --once --by "2026-12-16T15:00:00+08:00" --prompt "Remind me to stretch" --json

# 监听 PR (自动创建等待 CI、审查、评论等事件)
orca automations watch-pr owner/repo#123 --bot <name> --prompt "Fix what fails, then say when ready to merge" --json
```

### 主要事件触发器

| 事件 | 说明 | 常用过滤器 |
|------|------|------------|
| `slack.mentioned` | 被提及 | `in=#channel`, `from=@user` |
| `slack.reaction` | 表情反应 | `in=#channel`, `on=mine` |
| `github.ci_failed` | CI 首次失败 | `in=owner/repo`, `subject=owner/repo#n` |
| `github.ci_passed` | CI 全部通过 | `subject=owner/repo#n` |
| `github.ci_finished` | CI 结束(任何结果) | `subject=owner/repo#n` |
| `github.pr_conflicted` | PR 冲突 | `subject=owner/repo#n` |
| `github.pr_merged` | PR 已合并 | `subject=owner/repo#n` |
| `github.workflow_finished` | Actions 运行结束 | `run=<link>`, `contains=[conclusion=failure]` |
| `linear.issue_created` | Linear 创建 Issue | `in=TEAM`, `project="Project Name"` |

---

## 1.8 Bots 常驻与操作

### Bot 基础概念

Bot 是**常驻的自动化 Agent**，运行在 Orca 宿主机上，拥有：
- 独立的文件夹、记忆、连接器
- 能响应 Slack、Linear、GitHub、Webhook 事件
- 可创建自动化、管理 Webhook
- 可相互通信 (`orchestration send --to bot:<name>`)

### Bot 连接器

```bash
# 查看连接器状态
orca bot connectors --json

# 邀请主人连接服务
orca bot connectors --offer slack --json
orca bot connectors --offer linear --json
orca bot connectors --offer github --json
orca bot connectors --offer google --json
```

### Bot 常用操作

```bash
# 列出所有 Bot
orca bot list --json

# 向 Bot 发送任务/问题
orca orchestration send --to bot:<name> --type handoff|question --subject "主题" --body "正文" --json

# 向 Bot 发送条目相关消息
orca orchestration send --to bot:<name> --item <n> --type handoff|question --subject "主题" --body "正文" --json

# 创建 Bot 自动化
orca automations create --bot <name> --name "Auto reply" --prompt "Reply to mentions" --on "slack.mentioned in=#general" --json

# 管理 Webhook
orca webhooks list --bot <name> --json
orca webhooks calls --hook <id> --json
orca webhooks check --hook <id> --json

# 添加/管理专属 MCP 服务器
orca bot tools add <url_or_command> --name <name> --json
orca bot tools --json
orca bot tools rm <name> --json
orca bot tools connect <name> --json  # 浏览器登录
```

### Bot 代码工作移交

```bash
# 新建子工作树 (全新无关工作)
# --worktree new-child --repo <project> (--on <server> + 其项目如果配对)

# 接管现有工作树 (主人指定，或 SOUL.md 继续进行中的工作)
# --worktree <selector> --agent <agent> --spec '...' (无 --repo; --on <server> 如果配对)
```

### 接管工作树流程

```bash
# 1. 将工作树移至 Bot 家目录
# 本机
orca worktree set --worktree <address.worktree> --parent-worktree current --json

# 配对服务器
orca worktree set --environment <address.environment> --worktree <address.worktree> --parent-environment local --parent-worktree current --json

# 2. 询问原 Agent 状态
orca orchestration send --to <handle> --type question --subject "Taking over" --body-file <file> --json

# 配对服务器
orca orchestration send --on <address.environment> --to <handle> --type question --subject "Taking over" --body-file <file> --json

# 3. 无 Agent 时启动 Worker
orca orchestration worker-start --worktree <address.worktree> --agent <agent> --spec '...' --json
```

---

## 1.9 原生文件夹/远程访问支持

### 原生文件夹

原生文件夹是**非 Git 仓库的普通目录**，或**多 Git 仓库的父目录**：

```bash
# 添加原生文件夹
orca repo add --path /abs/folder --kind folder --json

# 工作树附加到原生文件夹 (显示在 Source Control 面板)
orca worktree create --repo id:<repoId> --name folder-child --parent-worktree folder:<folderId> --json
orca worktree set --worktree id:<repoId>::<worktreePath> --parent-worktree folder:<folderId> --json
```

**特点**：
- 一个原生文件夹可挂载多个工作树 (每仓库一节)
- 删除自动化创建的文件夹工作树：用实例 ID `orca worktree rm --worktree "id:<full-instance-id>"`
- 不删除实际文件夹或 Git 仓库

### 远程/配对服务器访问

```bash
# 查看配对服务器
orca bot connectors --json  # 包含 paired servers

# 在配对服务器上操作 (需显式指定 --environment 或 --on)
orca worktree list --environment <server> --json
orca agent list --environment <server> --json
```

**注意**：
- 远程选择器必须显式指定服务器，不能用本地 `current`
- `orca skills get orca-cli --reference references/bot-import.md` 了解 Bot 迁移

---

## 1.10 Skill 系统

### 什么是 Skill

Skill 是**可复用的指令集**，存储为 `SKILL.md` 文件，告诉 Agent 如何完成特定任务。

### 获取与使用 Skill

```bash
# 列出可用 Skill
orca skills list --json

# 获取 Skill 内容
orca skills get <skill-name> --json

# 获取核心 Skill (如 orca-cli)
orca skills get orca-cli

# 获取带参考文档的 Skill
orca skills get orca-cli --reference references/bots.md
```

### 创建自定义 Skill

```bash
# 使用 skill-creator skill
orca skills get skill-creator
```

**Skill 结构**：
```markdown
---
name: my-skill
description: 技能描述，用于自动发现
---

# 技能名称

## 使用场景
何时使用此技能

## 步骤
1. 步骤一
2. 步骤二

## 命令参考
相关命令示例
```

### 常用内置 Skill

| Skill | 用途 |
|-------|------|
| `orca-cli` | 核心 CLI 操作指南 |
| `orchestration` | Agent 编排、任务 DAG、Worker 管理 |
| `orca-emulator` | 移动端模拟器操作 |
| `orca-plugin-authoring` | 插件开发全流程 |
| `skill-creator` | 创建新 Skill |
| `skill-installer` | 安装第三方 Skill |

---

## 1.11 内置浏览器控制 (CLI模式)

> 详细参考：`orca skills get orca-cli --reference references/browser.md`

### 核心交互流程

```
导航 → 快照 → 交互 → 等待 → 增量快照 → 交互 → ...
```

| 步骤 | 命令 | 说明 |
|------|------|------|
| 1. 导航 | `goto` | 打开页面 |
| 2. 快照 | `snapshot --interactive` | 获取可交互元素列表 (@e1, @e2...) |
| 3. 点击/输入 | `click @e3` / `fill @e4 "text"` | 使用元素引用 |
| 4. 等待 | `wait --text "Loaded"` / `wait --load load` | 等待页面稳定 |
| 5. 增量快照 | `snapshot --interactive --delta` | 仅获取变化部分 |
| 6. 截图 | `screenshot --annotate` | 带标注截图用于调试 |

### 常用命令

```bash
# 导航
orca goto --page <browserPageId> --url https://example.com --json
orca back --page <browserPageId> --json
orca reload --page <browserPageId> --json

# 快照
orca snapshot --page <browserPageId> --interactive --json
orca snapshot --page <browserPageId> --interactive --delta --json
orca snapshot --page <browserPageId> --selector main --depth 4 --json

# 交互
orca click --page <browserPageId> --element @e3 --json
orca fill --page <browserPageId> --element @e4 --value "text" --json
orca type --page <browserPageId> --input "text" --json
orca scroll --page <browserPageId> --direction down --amount 1000 --json
orca wait --page <browserPageId> --text "Success" --json
orca wait --page <browserPageId> --url "/dashboard" --json
orca wait --page <browserPageId> --load load --json

# 截图/PDF
orca screenshot --page <browserPageId> --annotate --json
orca full-screenshot --page <browserPageId> --json
orca pdf --page <browserPageId> --json

# 标签页管理
orca tab list --json
orca tab create --url <url> --json
orca tab create --url <url> --split right --json
orca tab switch --index <n> --json
orca tab close --index <n> --json

# 设备模拟
orca set device --page <browserPageId> --name "iPhone 15" --json
orca viewport --page <browserPageId> --width 390 --height 844 --scale 3 --mobile --json
orca viewport --page <browserPageId> --reset --json
```

---

## 1.12 搜索与会话历史

```bash
# 全文搜索
orca search "exact sentence an agent said" --json
orca search "resolveTerminalPath" --scope conversation --json
orca search "blank restore" --agent codex --since 2026-09-01T00:00:00Z --json
orca search "blank restore" --path /abs/worktree --sort newest --limit 50 --json
orca search "blank restore" --cursor <cursor> --json
orca search "blank restore" --environment <environmentId> --json
orca search --index-status --json  # 检查索引状态
```

**搜索规则**：
- 多词查询需加引号
- 搜索确切短语或标识符，而非主题描述
- `--scope conversation` 搜索用户和助手轮次，排除工具输出
- 仅在用户开启 Settings → Agent Session History 时可用

---

## 1.13 插件系统 (CLI视角)

> 详细参考：`orca skills get orca-cli --reference references/plugins.md`

### 开发模式加载插件 (最常用)

```bash
# 1. 创建插件骨架
orca plugin create my-panel --template panel --json

# 2. 验证 (离线，不运行代码)
orca plugin validate my-panel --json

# 3. 检查 (渲染一次，报运行时错误)
orca plugin check my-panel --json

# 4. 开发加载 (热重载，监听文件变化)
orca plugin dev load my-panel --json
# 或后台运行：
orca plugin dev watch my-panel --json

# 5. 完成后卸载
orca plugin dev unload my-panel --json
```

### 安装已发布插件

```bash
# 官方/社区目录
orca plugin install acme.dusk-theme --json              # 仅内容，自动启用
orca plugin install acme/notes-panel@v1.4.0 --json      # 含代码，需审批
orca plugin install acme/notes-panel@v1.4.0 --approve ap1-xxx --json

# Git 仓库
orca plugin install git@github.com:acme/private-panel.git --json
orca plugin install https://github.com/acme/panel --json

# 本地文件夹
orca plugin install ./my-panel --json
```

### 插件管理

```bash
orca plugin list --json
orca plugin enable <plugin-key> --json
orca plugin disable <plugin-key> --json
orca plugin update --all --json
orca plugin uninstall <plugin-key> --json
orca plugin logs <plugin-key> --json
orca plugin restart <plugin-key> --json
orca plugin open <plugin-key> --json
orca plugin shot <plugin-key> --width 1200 --theme dark --out shot.png --json
```

---

## 1.14 常用命令速查表

### Worktree 与仓库
```bash
orca worktree create --name <name> --parent-worktree active --agent codex --prompt "..." --json
orca worktree create --name <name> --no-parent --json
orca worktree list --repo id:<repoId> --json
orca worktree current --json
orca worktree show --worktree <selector> --json
orca worktree set --worktree active --comment "..." --json
orca worktree set --worktree active --workspace-status in-review --json
orca worktree set --worktree active --unread --json
orca worktree rm --worktree id:<repoId>::<path> --force --json
orca worktree ps --json
orca worktree ps --agent-wait --json

orca repo list --json
orca repo show --repo id:<repoId> --json
orca repo add --path /abs/repo --json
orca repo add --path /abs/folder --kind folder --json
orca repo hide --repo id:<repoId> --json
orca repo set-base-ref --repo id:<repoId> --ref origin/main --json
```

### 引用
```bash
orca reference list --worktree <selector> --json
orca reference add <url1> <url2> --worktree <selector> --json
orca reference remove <url> --worktree <selector> --json
orca reference find <key> --json
```

### Agent
```bash
orca agent installed --json
orca agent launch --agent codex --worktree active --prompt "..." --json
orca agent list --json
orca agent show <orca_session_id> --json
orca agent read <orca_session_id> --json
orca agent send <orca_session_id> "msg" --json
orca agent wait <requestId> --timeout 60 --json
```

### 终端
```bash
orca terminal list --worktree active --json
orca terminal list --worktree active --include-visual-layouts --json
orca terminal show --terminal <handle> --json
orca terminal read --terminal <handle> --json
orca terminal read --terminal <handle> --screen --json
orca terminal send --terminal <handle> --text "cmd" --enter --json
orca terminal wait --terminal <handle> --for tui-idle --timeout-ms 300000 --json
orca terminal create --title "Name" --json
orca terminal split --terminal <handle> --direction vertical --json
orca terminal close --terminal <handle> --json
```

### 编排/邮件
```bash
orca orchestration send --to <target> --subject "..." --body "..." --type question --json
orca orchestration send --to <target> --subject "..." --body-file <path> --json
orca orchestration send --on <server> --to bot:<name> --subject "..." --body "..." --json
orca orchestration reply --id <msg_id> --body "..." --json
orca orchestration check --peek --format --json
orca orchestration check --wait --types question,dispatch --json
orca orchestration worker-start --worktree <selector> --agent codex --spec "..." --json
```

### 自动化
```bash
orca automations list --json
orca automations show <id> --json
orca automations create --name "..." --trigger daily --time 09:00 --prompt "..." --provider codex --repo id:<repoId> --json
orca automations create --bot <name> --name "..." --prompt "..." --on "slack.mentioned in=#ch" --json
orca automations trigger-options --bot <name> --json
orca automations watch-pr owner/repo#123 --bot <name> --prompt "..." --json
orca automations run <id> --json
orca automations runs --id <id> --json
orca automations edit <id> --trigger weekdays --time 09:30 --json
orca automations remove <id> --json
```

### Bot
```bash
orca bot list --json
orca bot connectors --json
orca bot connectors --offer slack --json
orca webhooks list --bot <name> --json
orca webhooks calls --hook <id> --json
orca bot tools add <url> --name <name> --json
orca bot tools connect <name> --json
```

### Skill
```bash
orca skills list --json
orca skills get <skill-name> --json
orca skills get orca-cli --reference references/bots.md
```

### 其他
```bash
orca ports --json
orca search "query" --json
orca search --index-status --json
```

---

## 1.15 最佳实践与避坑指南

### 常见陷阱避免

| 陷阱 | 正确做法 |
|------|----------|
| 用 `terminal send` 给 Agent 发消息 | 用 `orchestration send` |
| 创建独立工作树时用当前分支为基准 | 用 `--no-parent` 且省略 `--base-branch` |
| 重试失败的 launch 当作新 launch | 用 `--retry-launch <operationId>` |
| 向睡眠的终端 Agent 发邮件 | 先重打开工作树，或用 `worker-start` |
| 跨服务器用 `--environment` 发邮件 | 用 `--on <server>` |
| 手动拼接 Webhook URL | 让主人在 Orca UI 复制 URL |
| 忽略 `skills get` 直接猜命令 | 始终先 `skills get orca-cli` |

### 核心心法

1. **工作树是第一公民** — 所有状态(终端、浏览器、UI、元数据)归属工作树
2. **邮件是通信基础设施** — Agent 间只靠邮件，不靠终端模拟
3. **血统 ≠ Git 基准** — 父子关系只提供上下文，分支基准单独决定
4. **Bot 是常驻自动化** — 7×24 响应事件，拥有独立资源
5. **原生文件夹统一管理** — 非 Git 目录、多仓库父目录同等对待
6. **版本匹配指南** — 永远 `skills get` 当前运行版本的文档

### 实用工作流模式

#### 模式 1：功能开发 (子工作树 + Agent)
```bash
orca worktree create --name feat-auth --parent-worktree active --agent codex --prompt "实现 JWT 认证" --json
orca worktree set --worktree active --comment "implementing token refresh" --json
orca worktree set --worktree active --workspace-status in-progress --json
orca worktree set --worktree active --workspace-status in-review --json
orca worktree set --worktree active --pr 456 --json
```

#### 模式 2：Code Review (基于 PR 创建)
```bash
orca worktree create --name review-456 --parent-worktree active --pr 456 --agent claude --prompt "Review PR #456" --json
```

#### 模式 3：Bug 复现 (独立工作树)
```bash
orca worktree create --name bug-repro-123 --no-parent --agent codex --prompt "Reproduce issue #123" --json
```

#### 模式 4：长期运行的 Bot
```bash
orca automations create --bot my-bot --name "Slack responder" --prompt "Answer questions in #dev" --on "slack.mentioned in=#dev" --json
orca automations create --bot my-bot --name "Daily summary" --trigger daily --time 09:00 --prompt "Summarize yesterday's commits" --provider codex --repo id:<repoId> --json
```

---

## 附录：参考文档加载指南

```bash
# CLI 核心参考文档
orca skills get orca-cli --reference references/browser.md
orca skills get orca-cli --reference references/automations.md
orca skills get orca-cli --reference references/bots.md
orca skills get orca-cli --reference references/plugins.md
orca skills get orca-cli --reference references/artifacts.md
orca skills get orca-cli --reference references/slack-cards.md
orca skills get orca-cli --reference references/composio.md
orca skills get orca-cli --reference references/google-setup.md
orca skills get orca-cli --reference references/bot-import.md

# Orchestration 参考文档
orca skills get orchestration --reference references/coordinator-loop.md
orca skills get orchestration --reference references/placement-and-remote.md
orca skills get orchestration --reference references/messaging-and-gates.md
orca skills get orchestration --reference references/recovery-and-cleanup.md
orca skills get orchestration --reference references/worker-teardown.md
orca skills get orchestration --reference references/parallel-start.md
orca skills get orchestration --reference references/low-level-topology.md

# 列出所有可用参考文档
orca skills get orca-cli --references
orca skills get orchestration --references
```

---

*本手册基于 `orca skills get orca-cli` 及其参考文档生成。如发现命令与实际不符，请以 `orca <command> --help` 和最新 `skills get` 输出为准。*
