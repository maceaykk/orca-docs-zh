# Orchestration 编排系统指南

> 多 Agent 任务编排、Worker 管理、任务 DAG、决策闸 — 适用于复杂自动化流水线
> 版本：v1.0 | 基于 `orca skills get orchestration` 官方指南整合 | 更新：2026-12-18

---

## 目录

1. [核心概念：Worker/Task/Run/DAG](#31-核心概念workertaskrundag)
2. [Worker 启动、通信、生命周期](#32-worker-启动通信生命周期)
3. [任务规格编写规范](#33-任务规格编写规范)
4. [协调者循环与决策闸](#34-协调者循环与决策闸)
5. [并行启动与远程放置](#35-并行启动与远程放置)
6. [恢复与清理策略](#36-恢复与清理策略)
7. [实战案例](#37-实战案例)
8. [参考文档索引](#38-参考文档索引)

---

## 3.1 核心概念：Worker/Task/Run/DAG

### 基本单元

| 概念 | 说明 | 关键标识 |
|------|------|----------|
| **Run** | 编排的一次完整执行 | `run_<id>` |
| **Task** | Run 中的一个工作单元 | `task_<id>`，有依赖关系形成 DAG |
| **Worker** | 执行 Task 的 Agent 实例 | `dispatch_<id>`，有终端或聊天界面 |
| **Dispatch** | Worker 的邮箱地址 | `dispatch:<id>` |

### 状态流转

```
Run:     created -> running -> (all tasks settled) -> completed
Task:    pending -> assigned -> working -> (worker_done) -> settled
Worker:  starting -> ready -> working -> (done/escalation) -> closed/kept-open
```

### 适用场景

- 需要 Orca Workers 或监督 (监控、任务 DAG、问答、决策闸)
- 需要跨 Agent、worktree、分支拆分、并行化、扇出代码变更
- 需要不同 Agent (如从 Claude 用 Codex) 或独立 Orca 工作区
- "Have Codex review this and report back" = 启动该 Agent 的 Orca Worker

---

## 3.2 Worker 启动、通信、生命周期

### 单个 Worker 启动

```bash
ORCA orchestration worker-start \
  --environment local \
  --spec "<任务描述>" \
  --worktree current \
  --agent <agent-id>
```

**关键参数**：
- `--environment local`：保持在当前机器的 Orca 上运行
- `--spec`：任务规格 (自包含：目标、变更、约束、可编辑范围、完成证据)
- `--worktree`：`current` / `new-child` / `new-top-level` / 现有工作区选择器
- `--agent`：用户指定的 Agent，或当前 Agent

### 并行启动多个 Worker

```bash
# 同时启动最多约 4 个独立 Worker
# 使用单个 shell 命令启动每组
orca orchestration worker-start --environment local --spec "Task 1" --worktree new-child --name task1 --agent codex --json &
orca orchestration worker-start --environment local --spec "Task 2" --worktree new-child --name task2 --agent claude --json &
orca orchestration worker-start --environment local --spec "Task 3" --worktree new-child --name task3 --agent gemini --json &
wait
```

> 详细并行启动语法：`orca skills get orchestration --reference references/parallel-start.md`

### 与 Worker 通信

```bash
# 发送消息给 Worker
orca orchestration send --to dispatch:<dispatch_id> \
  --subject '<主题>' --body '<消息>' [--interrupt] --json

# 读取 Worker 最近输出
orca orchestration worker-read --dispatch <dispatch_id> --json

# 回复问题
orca orchestration reply --id <message_id> --body '<回答>' --json
```

**消息类型**：
- `question`：需要回答
- `dispatch`：分配任务
- `merge_ready`：准备合并
- `handoff`：移交工作
- `status`：状态更新 (默认，无需回答)

### Worker 生命周期

1. **启动** -> `worker-start` 创建工作区和 Agent
2. **工作** -> Agent 执行任务，协调者可通过 `send` 指导
3. **完成** -> Worker 运行 `worker_done` 上报结果
4. **清理** -> Worker 自动关闭 (除非有 `next` 或 `--keep-open`)

### 协调者被唤醒时的处理

| 唤醒类型 | 处理方式 |
|----------|----------|
| 聊天消息 | 直接处理 |
| Wake 命名 `check` 命令 | 运行该命令 (终端或消息过大) |
| `question` 类型 | 用 `reply` 回答，或先问用户 |
| `escalation` | Worker 未正常结束，需检查 `worker-show` 后决定重试/停止/告知用户 |
| `worker_done` | 任务结算，报告给用户 |

---

## 3.3 任务规格编写规范

### 任务规格必须自包含

```
--spec "<任务目标>
<具体变更>
<约束条件>
<Worker 可编辑的范围>
<证明完成的证据>
<交付物说明>

Placement: <机器名> (<类型> <id>), <原因>."
```

### 示例

```bash
orca orchestration worker-start --environment local \
  --spec "重构用户认证模块
- 将 auth.ts 拆分为 auth-core.ts, auth-tokens.ts, auth-middleware.ts
- 保持现有 API 不变
- 所有测试必须通过
- 可编辑：src/auth/**/*
- 证据：npm test 全绿 + 手动验证登录流程
- 交付：重构后的代码 + 更新的测试

Placement: this machine (local), the user named it." \
  --worktree new-child --name refactor-auth --agent codex --json
```

### 关键原则

- **自包含**：Worker 无需额外上下文即可理解任务
- **可验证**：明确给出"完成证据"，避免主观判断
- **范围清晰**：指定可编辑文件范围，防止越界修改
- **交付明确**：说明期望产出物 (代码、报告、文档等)

---

## 3.4 协调者循环与决策闸

### 标准协调循环

```
1. 创建 Run (run-create)
2. 创建 Task DAG (task-create，指定 dependsOn)
3. 为每个 Task 启动 Worker (worker-start)
4. 监控 Worker 状态 (worker-list, worker-read)
5. 根据需要发送指导消息 (send --to dispatch:<id>)
6. 收集 worker_done 结果
7. 所有 Task settled -> Run 完成
8. 汇报给用户
```

### 决策闸模式

```bash
# Task A 完成后，协调者评估结果，决定是否启动 Task B
orca orchestration send --to dispatch:<A_id> --subject "Evaluation" --body "Task A done. Results: ... Should we proceed to Task B?" --type question --json

# 等待回复
orca orchestration wait <requestId> --timeout 60 --json

# 基于回答决定后续
```

### Task 依赖示例

```bash
# 创建 Run
orca orchestration run-create --name "Feature Pipeline" --json

# Task 1: 编码 (无依赖)
orca orchestration task-create --run <run_id> --name "Coding" --spec "..." --json

# Task 2: 测试 (依赖 Task 1)
orca orchestration task-create --run <run_id> --name "Testing" --dependsOn <task1_id> --spec "..." --json

# Task 3: 部署 (依赖 Task 2)
orca orchestration task-create --run <run_id> --name "Deploy" --dependsOn <task2_id> --spec "..." --json
```

---

## 3.5 并行启动与远程放置

### 并行启动最佳实践

```bash
# 1. 准备所有 spec 文件
cat > spec1.txt << 'EOF'
Task 1: ...
EOF

cat > spec2.txt << 'EOF'
Task 2: ...
EOF

# 2. 单命令并行启动 (POSIX)
for spec in spec1.txt spec2.txt spec3.txt spec4.txt; do
  orca orchestration worker-start --environment local --spec-file "$spec" --worktree new-child --agent codex --json &
done
wait
```

> 详见：`orca skills get orchestration --reference references/parallel-start.md`

### 远程放置决策

**何时需要显式指定机器**：
- 用户指定了另一台机器
- 工作是为另一个项目
- 当前工作区没有项目

**放置引用格式**：
```bash
--spec "<任务>
Placement: <机器名> (<类型> <id>), <原因>."
```

**机器类型**：
- `this machine (local)`：本机
- `paired server <server-id>`：配对服务器
- `SSH host <host>`：SSH 主机
- `WSL distro <distro>`：WSL 发行版

---

## 3.6 恢复与清理策略

### 安全原则

> **沉默、超时、`unverifiable` 存活状态永不证明退出或授权自动恢复。**

### 常见恢复场景

| 场景 | 处理方式 |
|------|----------|
| Worker 丢失联系 | `worker-show` 检查原 Agent 是否仍在运行 |
| Worker 进程退出 | 确认退出 -> 重试或告知用户 |
| Worker 被中断 | 用 `send --interrupt` 恢复，或停止重试 |
| 任务结果有问题 | 发送修复指令给 Worker，而非重新创建 |

### 关键恢复命令

```bash
# 查看 Worker 详细状态
orca orchestration worker-show --dispatch <dispatch_id> --json

# 重启 Worker (保留工作区)
orca orchestration worker-start --worktree <existing> --agent <agent> --spec "Continue from previous..." --json

# 保持 Worker 开放 (用户想继续用)
orca orchestration worker-keep-open --dispatch <dispatch_id> --json

# 查看收件箱 (已处理的邮件)
orca orchestration inbox --terminal run:<run_id> --limit 50 --json
```

> 详细恢复指南：`orca skills get orchestration --reference references/recovery-and-cleanup.md`

---

## 3.7 实战案例

### 案例 1：代码审查流水线

```bash
# 1. 创建 Run
orca orchestration run-create --name "PR Review Pipeline" --json

# 2. Task 1: 静态分析
orca orchestration task-create --run <run_id> --name "Static Analysis" \
  --spec "运行 ESLint/TypeCheck，报告所有错误" \
  --worktree new-child --agent codex --json

# 3. Task 2: 单元测试 (依赖 Task 1)
orca orchestration task-create --run <run_id> --name "Unit Tests" \
  --dependsOn <task1_id> \
  --spec "运行 npm test，确保覆盖率 > 80%" \
  --worktree new-child --agent codex --json

# 4. Task 3: 安全审查 (依赖 Task 1)
orca orchestration task-create --run <run_id> --name "Security Review" \
  --dependsOn <task1_id> \
  --spec "检查依赖漏洞、硬编码密钥、权限问题" \
  --worktree new-child --agent claude --json

# 5. Task 4: 综合报告 (依赖 Task 2, 3)
orca orchestration task-create --run <run_id> --name "Summary Report" \
  --dependsOn <task2_id>,<task3_id> \
  --spec "汇总所有结果，给出通过/拒绝建议" \
  --worktree current --agent codex --json
```

### 案例 2：重构 + 验证

```bash
# 并行启动多个重构 Worker
orca orchestration worker-start --environment local \
  --spec "重构模块 A: 拆分大文件，保持接口不变
Placement: this machine (local), the user named it." \
  --worktree new-child --name refactor-a --agent codex --json &

orca orchestration worker-start --environment local \
  --spec "重构模块 B: 统一错误处理模式
Placement: this machine (local), the user named it." \
  --worktree new-child --name refactor-b --agent claude --json &

# 等待完成后统一验证
wait
orca orchestration worker-start --environment local \
  --spec "运行全量测试验证重构结果
Placement: this machine (local), the user named it." \
  --worktree new-child --name verify --agent codex --json
```

### 案例 3：跨仓库协调

```bash
# 在配对服务器上启动 Worker
orca orchestration worker-start --on server-prod \
  --spec "部署到生产环境
Placement: paired server (server-prod), the user named it." \
  --worktree new-top-level --repo id:prod-repo --name deploy --agent codex --json
```

---

## 3.8 参考文档索引

| 场景 | 参考文档 | 加载命令 |
|------|----------|----------|
| 任务 DAG、多 Run | `references/coordinator-loop.md` | `orca skills get orchestration --reference references/coordinator-loop.md` |
| 另一项目/机器、子 worktree、SSH、WSL、配对服务器 | `references/placement-and-remote.md` | `orca skills get orchestration --reference references/placement-and-remote.md` |
| 群组消息 | `references/messaging-and-gates.md` | `orca skills get orchestration --reference references/messaging-and-gates.md` |
| 失败/未知 Worker、重试、停止、重置 | `references/recovery-and-cleanup.md` | `orca skills get orchestration --reference references/recovery-and-cleanup.md` |
| Worker 结束方式 | `references/worker-teardown.md` | `orca skills get orchestration --reference references/worker-teardown.md` |
| 多个独立 Worker 并行启动 | `references/parallel-start.md` | `orca skills get orchestration --reference references/parallel-start.md` |
| 自定义 argv 或终端布局 | `references/low-level-topology.md` | `orca skills get orchestration --reference references/low-level-topology.md` |

---

## 快速命令速查

```bash
# Run 管理
orca orchestration run-create --name "..." --json
orca orchestration run-list --json
orca orchestration run-show <run_id> --json

# Task 管理
orca orchestration task-create --run <run_id> --name "..." --spec "..." [--dependsOn <id>] --json
orca orchestration task-list --run <run_id> --json
orca orchestration task-show <task_id> --json

# Worker 管理
orca orchestration worker-start --environment local --spec "..." --worktree current --agent codex --json
orca orchestration worker-list --run <run_id> --json
orca orchestration worker-read --dispatch <dispatch_id> --json
orca orchestration worker-show --dispatch <dispatch_id> --json
orca orchestration worker-keep-open --dispatch <dispatch_id> --json

# 通信
orca orchestration send --to dispatch:<id> --subject "..." --body "..." --type question --json
orca orchestration reply --id <msg_id> --body "..." --json
orca orchestration check --peek --format --json
orca orchestration check --wait --types question,dispatch --json
orca orchestration inbox --terminal run:<run_id> --limit 50 --json
```

---

*本指南基于 `orca skills get orchestration` 及其参考文档生成。详细参数请以 `orca orchestration <command> --help` 和最新 skills get 输出为准。*
