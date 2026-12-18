# Orca 桌面版 GUI 操作手册

> 面向 Orca 桌面应用(Electron)用户，侧重 GUI 交互、内置浏览器、插件系统、工作区管理、可视化操作
> 版本：v1.0 | 基于 learn-orca 桌面版手册整合 | 更新：2026-12-18

---

## 目录

1. [快速上手桌面版](#21-快速上手桌面版)
2. [工作区与工作树可视化管理](#22-工作区与工作树可视化管理)
3. [内置浏览器深度使用](#23-内置浏览器深度使用)
4. [终端面板与分屏布局](#24-终端面板与分屏布局)
5. [Agent 聊天界面](#25-agent-聊天界面)
6. [插件系统与扩展](#26-插件系统与扩展)
7. [Source Control 面板](#27-source-control-面板)
8. [设置与配置](#28-设置与配置)
9. [键盘快捷键](#29-键盘快捷键)
10. [常见工作流](#210-常见工作流)
11. [故障排查](#211-故障排查)
12. [桌面版 vs CLI 差异对照](#212-桌面版-vs-cli-差异对照)

---

## 2.1 快速上手桌面版

### 启动方式

```bash
# 生产版 (已安装)
orca-ide

# 开发版 (源码构建后)
orca-dev

# 或从应用菜单/启动器点击 "Orca" 图标
```

### 首次打开向导

1. **选择工作目录** → Orca 会自动检测 Git 仓库
2. **配置 Agent** (Codex/Claude/Gemini 等) → Settings → Agents
3. **启用插件系统** → Settings → Plugins → "Turn on plugins"
4. **连接服务** (GitHub/Linear/Slack/Google) → Settings → Bots → Connectors

### 界面布局总览

```
┌─────────────────────────────────────────────────────────────────┐
│  标题栏 (应用菜单、窗口控制)                                      │
├──────────────┬────────────────────────────┬────────────────────┤
│  侧边栏      │  主工作区                   │  右侧面板           │
│  ┌────────┐  │  ┌────────────────────┐   │  ┌──────────────┐  │
│  │ 工作树  │  │  │ 标签页栏            │   │  │ Source       │  │
│  │ 列表   │  │  │ ┌────┬────┬────┐    │   │  │ Control      │  │
│  ├────────┤  │  │ │终端│浏览│聊天│    │   │  │              │  │
│  │ 终端   │  │  │ └────┴────┴────┘    │   │  └──────────────┘  │
│  ├────────┤  │  │  内容区域            │   │  ┌──────────────┐  │
│  │ 浏览器 │  │  │  (终端/浏览器/聊天)  │   │  │ 终端输出/    │  │
│  ├────────┤  │  │                      │   │  │ 浏览器预览   │  │
│  │ 插件   │  │  │                      │   │  └──────────────┘  │
│  └────────┘  │  └────────────────────┘   │  ┌──────────────┐  │
│              │                            │  │ Agent 状态   │  │
└──────────────┴────────────────────────────┴────────────────────┘
```

---

## 2.2 工作区与工作树可视化管理

### 侧边栏：工作树列表

**视觉元素**：
- **显示名称**：自定义的任务名 (如 "feat-auth"、"bugfix-123")
- **状态徽章**：`todo` / `in-progress` / `in-review` / `completed`
- **未读红点**：`--unread` 标记，需人工关注
- **评论行**：`worktree set --comment` 设置的简短状态
- **关联图标**：🔗 PR、📋 Issue、🐛 Bug、✅ Review

**交互操作**：

| 动作 | 操作 |
|------|------|
| 切换工作树 | 单击工作树名称 |
| 重命名 | 右键 → "Rename" / 双击名称 |
| 设置状态 | 右键 → "Set Status" |
| 添加评论 | 右键 → "Add Comment" |
| 标记未读/已读 | 右键 → "Mark Unread/Read" |
| 关联 PR/Issue | 右键 → "Link PR/Issue" |
| 删除工作树 | 右键 → "Delete" (需确认) |
| 新建子工作树 | 右键 → "New Child Worktree" |

### 创建工作树 (GUI 方式)

**途径 1：侧边栏右键菜单**
```
右键空白处 → "New Worktree" → 填写表单
```

**途径 2：命令面板**
```
Cmd/Ctrl + Shift + P → "Worktree: Create" → 填写表单
```

**表单字段**：

| 字段 | 说明 | 对应 CLI |
|------|------|----------|
| Name | 任务名称 | `--name` |
| Parent | 父工作树 (Active/None/Folder) | `--parent-worktree` / `--no-parent` |
| Base Branch | Git 基准分支 (可选) | `--base-branch` |
| Agent | 启动的 Agent | `--agent` |
| Prompt | 初始任务描述 | `--prompt` |
| Model/Effort | 模型与推理强度 | `--model` / `--effort` |
| Surface | Chat 或 Terminal | `--surface` |
| PR/Issue | 关联的 PR 或 Issue 编号 | `--pr` / `--gitlab-issue` |

### 工作树详情面板

点击工作树名称后，右侧面板显示：
- **概览**：路径、分支、提交、远程
- **终端列表**：该工作树的所有终端标签页
- **浏览器标签页**：该工作树的浏览器标签页
- **Agent 会话**：运行中的聊天/终端 Agent
- **关联引用**：PR、Issue、Linear、Jira 链接
- **评论历史**：所有 `--comment` 更新记录

---

## 2.3 内置浏览器深度使用

Orca 内置浏览器是**嵌入在工作树中的标签页**，非 Chrome/Edge/Safari，也非 Orca 应用自身的 UI。

### 打开网页

**方式 1：地址栏**
```
标签页栏 → "+" 新建标签 → 输入 URL → 回车
```

**方式 2：命令面板**
```
Cmd/Ctrl + Shift + P → "Browser: Go to URL"
```

**方式 3：从终端/Agent 启动 (CLI)**
```bash
orca tab create --url https://github.com --json
orca goto --page <browserPageId> --url https://example.com --json
```

### 核心交互流程

```
快照 → 交互 → 等待 → 快照 → 交互 → ...
```

| 步骤 | 命令/操作 | 说明 |
|------|-----------|------|
| 1. 导航 | `goto` / 地址栏 | 打开页面 |
| 2. 快照 | `snapshot --interactive` | 获取可交互元素列表 (@e1, @e2...) |
| 3. 点击/输入 | `click @e3` / `fill @e4 "text"` | 使用元素引用 |
| 4. 等待 | `wait --text "Loaded"` / `wait --load load` | 等待页面稳定 |
| 5. 增量快照 | `snapshot --interactive --delta` | 仅获取变化部分 |
| 6. 截图 | `screenshot --annotate` | 带标注截图用于调试 |

### 交互命令对照表 (GUI ↔ CLI)

| 操作 | GUI 操作 | CLI 命令 |
|------|----------|----------|
| 点击元素 | 右键元素 → "Click" / 录制模式 | `click --page <id> --element @e3` |
| 填写表单 | 右键输入框 → "Fill" | `fill --page <id> --element @e4 --value "text"` |
| 选择下拉 | 右键 select → "Select Option" | `select --page <id> --element @e5 --value "opt"` |
| 勾选复选框 | 点击复选框 | `check --page <id> --element @e6` |
| 滚动 | 鼠标滚轮 / 空格键 | `scroll --page <id> --direction down --amount 1000` |
| 悬停 | 鼠标悬停 | `hover --page <id> --element @e7` |
| 键盘输入 | 聚焦后直接输入 | `type --page <id> --input "text"` |
| 按键 | Enter/Tab/Escape | `keypress --page <id> --key Enter` |
| 上传文件 | 拖拽文件到输入框 | `upload --page <id> --element @e8 --files /path` |
| 等待文本 | - | `wait --page <id> --text "Success"` |
| 等待 URL 变化 | - | `wait --page <id> --url "/dashboard"` |
| 执行 JS | DevTools Console | `eval --page <id> --expression "js代码"` |
| 处理对话框 | 点击确认/取消 | `dialog accept/dismiss --page <id>` |

### 设备模拟与视口

```bash
# 设置设备 (User Agent + 触摸 + 视口)
orca set device --page <id> --name "iPhone 15" --json

# 或手动设置视口
orca viewport --page <id> --width 390 --height 844 --scale 3 --mobile --json

# 重置为桌面端
orca viewport --page <id> --reset --json
```

**GUI 操作**：浏览器工具栏 → 设备图标 → 选择预设 / 自定义尺寸

### 标签页管理

| 操作 | GUI | CLI |
|------|-----|-----|
| 新建标签 | 标签栏 "+" | `tab create --url <url>` |
| 分屏打开 | 右键标签 → "Split Right/Down" | `tab create --url <url> --split right` |
| 切换标签 | 点击标签 / Cmd+数字 | `tab switch --index <n>` |
| 关闭标签 | 标签右键 → "Close" | `tab close --index <n>` |
| 固定标签 | 标签右键 → "Pin" | - |
| 复制 URL | 标签右键 → "Copy URL" | `tab current --json` 取 url |

### 开发者工具

| 功能 | 入口 |
|------|------|
| 元素检查器 | 右键页面 → "Inspect Element" |
| Console | 标签页右键 → "Developer Tools" → Console |
| Network 面板 | DevTools → Network |
| 性能分析 | DevTools → Performance |
| 应用存储 | DevTools → Application (LocalStorage, Cookies, IndexedDB) |

**CLI 对应**：
```bash
orca console --page <id> --limit 50 --json      # Console 日志
orca network --page <id> --limit 50 --json      # 网络请求
orca cookie get --page <id> --json              # Cookie
orca exec --page <id> --command "read" --json   # 页面为 Markdown
```

### 页面注释与标注

- **用户注释**：浏览器工具栏 → 笔图标 → 在页面绘制/添加文本
- **读取注释**：`orca tab annotations --page <id> --json`
- **发送注释**：用户点击 "Send" 后，注释以消息形式发送到 Agent 聊天

### 常见恢复场景

| 错误 | 含义 | 恢复操作 |
|------|------|----------|
| `browser_no_tab` | 无可用标签页 | 新建标签页 `tab create --url <url>` |
| `browser_stale_ref` | 元素引用失效 (导航/切换后) | 重新 `snapshot` 获取新引用 |
| `browser_element_not_interactable` | 元素不可交互 | 重新快照，确认元素类型，尝试点击父元素 |
| `browser_dialog_open` | JS 弹窗阻塞 | `dialog accept/dismiss` 处理后重试 |
| `browser_host_unavailable` | 桌面宿主离线 (远程页面) | 重启桌面应用，或用 `--headless` 创建 |

---

## 2.4 终端面板与分屏布局

### 终端标签页类型

| 类型 | 图标 | 说明 |
|------|------|------|
| Shell 终端 | 🐚 | 普通 Bash/Zsh/Fish |
| Agent 终端 | 🤖 | Codex/Claude/Gemini 等 Agent CLI |
| 任务终端 | ⚙️ | 运行构建/测试/开发服务器 |
| 浏览器标签 | 🌐 | 内置浏览器页面 |

### 创建终端

**GUI**：
- 标签栏 "+" → "New Terminal"
- 右键现有终端 → "Split Right/Down" → 选择命令
- 命令面板 → "Terminal: Create"

**预设命令**：
- `pnpm dev` / `npm run dev` - 开发服务器
- `npm test` / `pytest` - 测试
- `git status` - Git 状态
- 自定义命令...

### 分屏布局管理

```
┌─────────────┬─────────────┐
│  Terminal 1 │  Terminal 2 │  ← 垂直分割 (vertical)
│  (Codex)    │  (npm test) │
├─────────────┼─────────────┤
│  Browser    │  Terminal 3 │  ← 水平分割 (horizontal)
│  (localhost)│  (shell)    │
└─────────────┴─────────────┘
```

**操作**：
- 拖拽标签页到边缘 → 自动分屏
- 右键标签页 → "Move to New Split"
- 双击分割线 → 最大化/还原面板
- 拖拽分割线 → 调整比例

**CLI 对应**：
```bash
orca terminal split --terminal <handle> --direction vertical --json
orca terminal split --terminal <handle> --direction horizontal --command "npm test" --json
orca terminal set-pane-title --terminal <handle> --title "TEST" --json
```

### 终端标题与面板标题

| 标题类型 | 位置 | 设置方式 |
|----------|------|----------|
| 标签页标题 | 标签栏 | `terminal rename` / 右键标签 → "Rename" |
| 面板标题 | 面板左上角 | `terminal set-pane-title` / 右键面板 → "Set Title" |
| 运行程序标题 | 标签页 (自动) | 由程序自动更新 (如 `npm`, `codex`) |

> **注意**：运行程序标题会被 Agent 不断重绘，**不要**用它来查找终端。请用面板标题或 `worktree ps` 的 `paneKey`。

### 终端输出查看

- **实时流**：默认跟随输出
- **滚动历史**：鼠标滚轮 / Shift+PageUp
- **搜索**：Cmd/Ctrl+F → 输入关键词高亮
- **清屏**：右键 → "Clear" / `clear` 命令
- **复制**：选中 → 右键 "Copy" / Cmd/Ctrl+C

**CLI 读取**：
```bash
orca terminal read --terminal <handle> --json           # 完整历史 (去转义)
orca terminal read --terminal <handle> --screen --json  # 当前渲染画面
orca terminal read --terminal <handle> --cursor <c> --limit 1000 --json  # 分页
```

### 向终端发送输入

**GUI**：直接在终端面板输入，回车执行

**CLI**：
```bash
orca terminal send --terminal <handle> --text "npm test" --enter --json
orca terminal wait --terminal <handle> --for tui-idle --timeout-ms 300000 --json  # 等待 Agent 空闲
```

> **关键规则**：给**其他 Agent** 发消息，用 `orchestration send`，**绝不**用 `terminal send` 模拟按键。

---

## 2.5 Agent 聊天界面

### 聊天 vs 终端模式

| 维度 | Chat 模式 | Terminal 模式 |
|------|-----------|---------------|
| 界面 | 气泡对话、Markdown 渲染 | 原始终端流、ANSI 转义 |
| 交互 | 点击按钮、选择工具调用 | 键盘输入、TUI 交互 |
| 历史 | 永久保存、可搜索 | 会话级、`/clear` 后重置 |
| 适合 | 问答、代码审查、规划 | 编码、调试、长任务 |

**选择方式**：Settings → Agents → "Default Surface"，或创建时 `--surface chat|terminal`

### 创建 Agent 聊天

**GUI**：
1. 侧边栏工作树右键 → "New Agent Chat"
2. 标签栏 "+" → "New Agent Chat"
3. 命令面板 → "Agent: New Chat"

**配置**：
- Agent: Codex / Claude / Gemini / 自定义
- Model: gpt-4o / opus / 等
- Effort: low / medium / high
- Prompt: 初始任务描述

### 聊天界面操作

| 操作 | 方式 |
|------|------|
| 发送消息 | 底部输入框 → Enter (Shift+Enter 换行) |
| 中断生成 | 点击 "Stop" 按钮 / Escape |
| 重新生成 | 消息右键 → "Regenerate" |
| 编辑用户消息 | 消息右键 → "Edit" → 修改后重新生成 |
| 复制代码块 | 代码块右上角 "Copy" 图标 |
| 打开文件 | 点击文件路径链接 → 在编辑器打开 |
| 导出对话 | 右键标签 → "Export Conversation" |

### 工具调用可视化

Agent 调用工具时，聊天中显示：
```
┌─ Tool Call: terminal.send ──────────────────┐
│ Command: npm test                            │
│ Status: ████████░░ running...               │
└──────────────────────────────────────────────┘
```

展开可看到：
- 参数 JSON
- 实时输出流
- 返回结果
- 耗时

### 会话管理

| 操作 | 说明 |
|------|------|
| `/clear` | 清空当前会话上下文，**保留 Orca Session ID** (聊天模式) |
| 重命名会话 | 标签右键 → "Rename Chat" |
| 固定会话 | 标签右键 → "Pin" |
| 关闭会话 | 标签右键 → "Close" (可在侧边栏 "Recent" 找回) |
| 恢复会话 | 侧边栏 → "Recent Chats" → 点击恢复 |

### 向聊天 Agent 发送消息 (CLI/自动化)

```bash
# 发送消息 (排队)
orca agent send <orca_session_id> "继续之前的任务" --json

# 立即插入当前轮次
orca agent send <orca_session_id> "紧急修改" --now --json

# 等待回复
orca agent wait <requestId> --timeout 60 --json
```

---

## 2.6 插件系统与扩展

### 插件类型

| 类型 | 说明 | 需审批 |
|------|------|--------|
| Theme (主题) | 颜色主题 | 否 |
| Terminal Theme | 终端配色 | 否 |
| Icon Theme | 图标主题 | 否 |
| Syntax | 语法高亮 | 否 |
| Language Pack | 语言包 | 否 |
| Editor | 自定义编辑器 | **是** |
| Panel | 侧边栏面板 | **是** |
| Components (TSX) | React 组件面板 | **是** |
| Worker Panel | 后台 Worker 面板 | **是** |

### 开发模式加载插件 (最常用)

```bash
# 1. 创建插件骨架
orca plugin create my-panel --template panel --json

# 2. 编辑代码 (TypeScript/TSX)
#    编辑 my-panel/src/panel.tsx 等

# 3. 验证 (离线，不运行代码)
orca plugin validate my-panel --json

# 4. 检查 (渲染一次，报运行时错误)
orca plugin check my-panel --json

# 5. 开发加载 (热重载，监听文件变化)
orca plugin dev load my-panel --json
# 或后台运行：
orca plugin dev watch my-panel --json

# 6. 完成后卸载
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
# 列出已安装
orca plugin list --json

# 启用/禁用
orca plugin enable acme.notes-panel --json
orca plugin disable acme.notes-panel --json

# 更新
orca plugin update --all --json
orca plugin update acme.notes-panel --json

# 卸载
orca plugin uninstall acme.notes-panel --json

# 查看日志
orca plugin logs acme.notes-panel --json

# 重启 Worker
orca plugin restart acme.notes-panel --json

# 打开面板给用户看
orca plugin open acme.notes-panel --json

# 截图 (用于文档/测试)
orca plugin shot acme.notes-panel --width 1200 --theme dark --out shot.png --json
```

### 插件目录管理

```bash
# 列出目录
orca plugin catalog list --json

# 添加第三方目录 (需审批)
orca plugin catalog add owner/repo --json
orca plugin catalog add https://github.com/owner/catalog --ref main --json

# 移除目录
orca plugin catalog rm <id> --json
```

### 发布插件

```bash
# 1. 验证通过
orca plugin validate . --json

# 2. 设置版本、提交、打标签
# orca-plugin.json 中设置 "version": "1.0.0"
git add . && git commit -m "Release v1.0.0"
git tag -a v1.0.0 -m "v1.0.0" && git push origin v1.0.0

# 3. 添加 orca-plugin topic
gh repo edit owner/repo --add-topic orca-plugin

# 4. 检查列表状态
# https://www.onorca.dev/plugins/owner/repo
```

---

## 2.7 Source Control 面板

### 面板结构

```
Source Control
├── Repositories
│   ├── repo-123 (Git)
│   │   ├── Worktrees
│   │   │   ├── main (active) ████
│   │   │   ├── feat-auth ████
│   │   │   └── bugfix-123 ████
│   │   ├── Changes (当前工作树的修改)
│   │   │   ├── Staged (3)
│   │   │   └── Unstaged (5)
│   │   ├── Branches
│   │   └── Remotes
│   └── folder-456 (Folder)
│       ├── Attached Worktrees
│       │   ├── repo-a ████
│       │   └── repo-b ████
│       └── (无 Git 状态)
```

### Git 仓库操作

| 操作 | GUI | CLI 对应 |
|------|-----|----------|
| 暂存/取消暂存 | 文件右键 / 拖拽 | `git add/reset` |
| 查看差异 | 点击文件 → Diff 视图 | `git diff` |
| 提交 | 输入 Message → Commit | `git commit` |
| 推送/拉取 | 同步按钮 / 右键分支 | `git push/pull` |
| 创建分支 | Branches 右键 → New Branch | `git checkout -b` |
| 合并/变基 | 分支右键 → Merge/Rebase | `git merge/rebase` |
| 解决冲突 | 冲突文件 → "Resolve in Editor" | 手动编辑 |

### 文件夹工作区 (Folder Kind)

- **非 Git 目录**：显示文件树，无 Git 状态
- **多仓库父目录**：每个子仓库显示为 "Attached Worktree"
- **操作**：右键文件夹 → "Open in Terminal" / "Reveal in Explorer"

### 外部工作树可见性

```bash
# 显示非 Orca 管理的 Git worktree
orca repo set --repo id:<repoId> --external-worktree-visibility show --json
```

GUI：Settings → Repositories → "Show external worktrees"

---

## 2.8 设置与配置

### 关键设置位置

| 类别 | 路径 | 关键项 |
|------|------|--------|
| **Agents** | Settings → Agents | 默认 Agent、Chat/Terminal 偏好、Model/Effort 默认值 |
| **Plugins** | Settings → Plugins | 插件系统开关、开发文件夹、自动更新 |
| **Bots** | Settings → Bots | Connectors (GitHub/Linear/Slack/Google)、Who can ask、Always allow |
| **Repositories** | Settings → Repositories | 基准引用、外部 worktree 可见性、Setup 脚本策略 |
| **Appearance** | Settings → Appearance | 主题、字体、缩放、紧凑模式 |
| **Terminal** | Settings → Terminal | Shell、字体、光标、滚动缓冲、Bell |
| **Browser** | Settings → Browser | 默认视口、User Agent、下载目录 |
| **Advanced** | Settings → Advanced | 日志级别、实验性功能、遥测 |

### Agent 配置详解

**每个 Agent 可配置**：
- **Default Surface**: `Chat` 或 `Terminal`
- **Default Model**: 模型 ID
- **Default Effort**: `low` / `medium` / `high`
- **Arguments**: 额外 CLI 参数 (如 `--add-dir docs`)
- **Setup Command**: 工作树创建时运行的命令

### Repo Setup 策略

| 策略 | 行为 |
|------|------|
| `inherit` (默认) | 跟随仓库设置 |
| `run` | 每次新建工作树运行 setup 脚本 |
| `skip` | 从不运行 setup |

**GUI**：Settings → Repositories → 选择仓库 → "Setup Policy"

### 键盘快捷键自定义

Settings → Keyboard Shortcuts → 搜索命令 → 绑定按键

---

## 2.9 键盘快捷键

### 全局导航

| 快捷键 | 功能 |
|--------|------|
| `Cmd/Ctrl + Shift + P` | 命令面板 |
| `Cmd/Ctrl + \` | 切换终端面板显示/隐藏 |
| `Cmd/Ctrl + B` | 切换侧边栏显示/隐藏 |
| `Cmd/Ctrl + 1/2/3...` | 切换第 N 个标签页 |
| `Cmd/Ctrl + Shift + [` / `]` | 向左/右切换标签页 |
| `Cmd/Ctrl + W` | 关闭当前标签页 |
| `Cmd/Ctrl + Shift + T` | 重新打开关闭的标签页 |

### 工作树操作

| 快捷键 | 功能 |
|--------|------|
| `Cmd/Ctrl + Shift + N` | 新建工作树 |
| `Cmd/Ctrl + Shift + W` | 切换工作树 (快速选择器) |
| `Cmd/Ctrl + K, Cmd/Ctrl + W` | 关闭当前工作树所有标签页 |

### 终端操作

| 快捷键 | 功能 |
|--------|------|
| `Cmd/Ctrl + Shift + \` | 新建终端 |
| `Cmd/Ctrl + Shift + Right/Down` | 垂直/水平分屏 |
| `Cmd/Ctrl + Shift + Left/Up` | 移动到左/上面板 |
| `Cmd/Ctrl + PageUp/PageDown` | 切换终端标签页 |
| `Cmd/Ctrl + K` | 清屏 |
| `Cmd/Ctrl + F` | 搜索终端输出 |
| `Cmd/Ctrl + Shift + C/V` | 复制/粘贴 (终端模式) |

### 浏览器操作

| 快捷键 | 功能 |
|--------|------|
| `Cmd/Ctrl + T` | 新建浏览器标签页 |
| `Cmd/Ctrl + L` | 聚焦地址栏 |
| `Cmd/Ctrl + R` | 刷新页面 |
| `Cmd/Ctrl + Shift + R` | 强制刷新 (清缓存) |
| `F12` / `Cmd/Ctrl + Shift + I` | 打开 DevTools |
| `Cmd/Ctrl + +/-/0` | 缩放/重置缩放 |

### Agent 聊天

| 快捷键 | 功能 |
|--------|------|
| `Enter` | 发送消息 |
| `Shift + Enter` | 换行 |
| `Escape` | 中断生成 |
| `Cmd/Ctrl + Enter` | 发送 (可配置) |
| `Cmd/Ctrl + Shift + C` | 复制最后一条助手消息 |
| `Cmd/Ctrl + Up/Down` | 浏览历史消息 (输入框聚焦时) |

### 面板焦点切换

| 快捷键 | 功能 |
|--------|------|
| `Cmd/Ctrl + Shift + E` | 聚焦 Explorer/Source Control |
| `Cmd/Ctrl + Shift + G` | 聚焦 Git/Source Control |
| `Cmd/Ctrl + Shift + D` | 聚焦 Debug/运行 |
| `Cmd/Ctrl + Shift + X` | 聚焦 Extensions/Plugins |
| `Cmd/Ctrl + J` | 切换底部面板 (终端/输出/问题) |

---

## 2.10 常见工作流

### 工作流 1：功能开发流

```
1. 主工作树 → 右键 "New Child Worktree"
   Name: feat-user-profile
   Agent: Codex
   Prompt: "实现用户资料页：GET/PUT /api/profile，包含头像上传"

2. 开发中：
   - 终端运行 `pnpm dev` (分屏右侧)
   - 浏览器打开 localhost:3000/profile (分屏下方)
   - Codex 在左侧终端/聊天编写代码

3. 阶段性提交：
   - Source Control 暂存 → Commit "feat: add profile API"
   - 更新工作树评论："API done; building UI"
   - 设置状态：in-progress

4. 完成：
   - 推送分支
   - 创建 PR (右键分支 → "Create PR")
   - 关联 PR 到工作树：右键工作树 → "Link PR #456"
   - 状态改为 in-review
```

### 工作流 2：Code Review 流

```
1. 收到 PR 通知/邮件
2. 工作树列表 → 右键 "New Worktree from PR"
   PR: #456
   Agent: Claude
   Prompt: "Review PR #456: check security, performance, test coverage"

3. Review 过程：
   - 浏览器打开 PR 页面 (Files changed 标签)
   - 终端运行测试 `npm test`
   - Claude 在聊天中给出审查意见

4. 完成：
   - 在 GitHub UI 批准/请求修改
   - 工作树状态 → completed
   - 可选：删除工作树
```

### 工作流 3：Bug 复现与修复

```
1. 独立工作树 (无父级，基于 main)：
   Name: bug-repro-login-safari
   --no-parent
   Agent: Codex
   Prompt: "Reproduce: Safari 登录失败，疑似 Cookie SameSite 问题"

2. 复现：
   - 浏览器设备模拟 → iPhone 15 / Safari
   - 打开登录页，操作复现
   - 截图保存：screenshot --annotate

3. 修复：
   - 终端调试、查看网络请求
   - 修改代码验证
   - 关联 Issue：工作树右键 → "Link Issue #789"

4. 验证通过 → 创建 PR → 关联 PR
```

### 工作流 4：插件开发调试

```
1. 创建插件骨架：
   orca plugin create my-panel --template panel

2. 开发模式加载：
   orca plugin dev watch my-panel --shot screenshots/ --shot-panel main

3. 编辑代码，热重载自动捕获截图

4. 完成功能后：
   orca plugin shot my-panel --width 1200 --theme dark --out release-shot.png

5. 验证并发布
```

---

## 2.11 故障排查

### 常见问题速查

| 现象 | 可能原因 | 解决方案 |
|------|----------|----------|
| 启动即闪退 | 配置损坏/插件冲突 | 删除 `~/.config/orca` 重新配置，或禁用插件 `plugin system off` |
| 终端无输出/卡死 | PTY 进程僵死 | `terminal close --all` 重建，或重启 Orca |
| 浏览器页面空白 | 宿主桌面离线/无头模式失败 | 检查桌面应用运行，尝试 `tab create --headless` |
| Agent 无法启动 | Agent CLI 未安装/路径错误 | Settings → Agents 检查路径，运行 `agent installed` 验证 |
| 邮件发送失败 | 跨服务器用错参数 | 用 `--on <server>` 而非 `--environment` |
| 插件加载失败 | 审批过期/权限变更 | 重新 `plugin enable --approve <new-fingerprint>` |
| 搜索无结果 | 索引未启用/未完成 | Settings → Agent Session History 开启，等待索引 |
| Git 操作无反应 | 非 Git 仓库/权限问题 | 确认仓库路径，检查 Git 凭据 |

### 日志查看

**GUI**：Help → "Toggle Developer Tools" → Console 标签

**文件位置**：
- Linux: `~/.config/orca/logs/`
- macOS: `~/Library/Logs/Orca/`
- Windows: `%APPDATA%\Orca\logs\`

**CLI**：
```bash
orca plugin logs <plugin-key> --json        # 插件日志
orca automations runs --id <id> --json      # 自动化运行日志
```

### 重置/修复命令

```bash
# 重启 Orca 运行时 (不关闭窗口)
# 命令面板 → "Developer: Restart Runtime"

# 重置插件系统
orca plugin system off --json
orca plugin system on --json

# 清理工作树终端
orca terminal close --worktree active --all --json

# 强制重新索引搜索
# Settings → Agent Session History → "Rebuild Index"
```

---

## 2.12 桌面版 vs CLI 差异对照

| 维度 | 桌面版 (GUI) | CLI (`orca` 命令) |
|------|--------------|-------------------|
| **主要交互** | 点击、拖拽、菜单、快捷键 | 命令行、脚本、JSON 输出 |
| **工作树创建** | 表单向导、右键菜单 | `worktree create --json` |
| **浏览器操作** | 可视化点击、DevTools、录制 | `goto`/`click`/`snapshot` 命令链 |
| **终端管理** | 标签页拖拽分屏、标题重命名 | `terminal split`/`rename`/等 |
| **Agent 聊天** | 气泡界面、Markdown、工具可视化 | `agent send`/`read`/`wait` |
| **插件开发** | `plugin dev watch` 热重载、截图 | 同 CLI，但需桌面宿主在线 |
| **自动化创建** | 表单向导、触发器选择器 | `automations create --json` |
| **Bot 配置** | Settings → Bots 图形化连接 | `bot connectors --offer` |
| **搜索历史** | UI 列表、片段高亮 | `search --json` |
| **适用场景** | 日常开发、可视化调试、人工介入 | CI/CD、脚本自动化、远程服务器、Agent 编排 |
| **状态持久化** | 自动 (窗口布局、标签页、会话) | 需显式管理工作树/终端 |

### 互补使用模式

```
┌────────────────────────────────────────────────────────────┐
│                    开发者工作流                                │
├────────────────────────────────────────────────────────────┤
│  桌面版                                                    │
│  ├── 编写代码、调试、可视化 Review                          │
│  ├── 浏览器手动测试、DevTools                               │
│  ├── 插件开发、UI 调试                                      │
│  └── 配置 Bots、Connectors、自动化                          │
├────────────────────────────────────────────────────────────┤
│  CLI (终端/脚本/Agent)                                       │
│  ├── 创建工作树、启动 Agent (后台)                          │
│  ├── Agent 间编排、消息传递                                  │
│  ├── 定时自动化、事件触发                                    │
│  ├── 远程服务器/CI 中操作                                    │
│  └── 批量操作、脚本化工作流                                  │
└────────────────────────────────────────────────────────────┘
```

**最佳实践**：桌面版做"人工决策+可视化调试"，CLI 做"自动化编排+后台执行"。

---

*本手册侧重 Orca 桌面应用(Electron)的 GUI 交互与可视化操作。CLI 命令详情请参考《01-CLI 核心参考手册.md》。如发现功能与实际不符，请以桌面版应用菜单 Help → "Check for Updates" 及 `orca <command> --help` 为准。*
