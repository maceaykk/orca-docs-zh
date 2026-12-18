# Orca Computer Use 计算机控制指南

> 通过 `orca computer` 在后台驱动本地应用窗口 GUI，不抢占用户键盘和鼠标（平台允许时）
> 版本：v1.0 | 基于 `orca skills get orca-cli` 官方指南整合 | 更新：2026-12-18

---

## 目录

1. [核心原则与适用边界](#41-核心原则与适用边界)
2. [核心循环：列出→状态→操作](#42-核心循环列出状态操作)
3. [状态读取与过滤技巧](#43-状态读取与过滤技巧)
4. [交互操作全集](#44-交互操作全集)
5. [验证机制与未验证状态处理](#45-验证机制与未验证状态处理)
6. [后台 vs 前台输入策略](#46-后台-vs-前台输入策略)
7. [平台差异](#47-平台差异)
8. [典型应用实战](#48-典型应用实战)
9. [常见错误处理速查表](#49-常见错误处理速查表)
10. [最佳实践与反模式](#410-最佳实践与反模式)

---

## 4.1 核心原则与适用边界

### 三大核心原则

| 原则 | 说明 |
|------|------|
| **优先程序化路径** | Shell、文件系统、Git、HTTP、现有 CLI 能做的事，绝不使用 Computer Use |
| **仅在必要时使用** | 应用窗口需要 GUI 控制且上述途径无法到达时 |
| **不适用于 Orca 内置浏览器** | 用 `orca-cli` 内置浏览器控制 |

### 适用场景 ✅

- 无 API 的桌面应用（Spotify、Slack 桌面版、Notion 桌面版等）
- 系统级对话框（文件选择器、权限弹窗、钥匙串访问）
- 跨应用工作流（从浏览器复制到邮件客户端）
- 遗留应用、Java Swing、Electron 无隐藏 API 的应用

### 不适用场景 ❌

| 场景 | 推荐替代方案 |
|------|--------------|
| Web 页面操作 | `orca-cli` 内置浏览器 (`goto`/`click`/`snapshot`) |
| Orca 自身 UI | Computer Use 无法控制宿主应用 |
| Git/文件/Shell 操作 | 标准 CLI (`git`、`bash`、`npm` 等) |
| 有 CLI/API 的应用 | 直接用 CLI/API（更稳定、可验证） |

---

## 4.2 核心循环：列出→状态→操作

### 标准三步流程

```bash
# 1. 列出应用
orca computer list-apps --json

# 2. 获取应用状态（无障碍树）
orca computer get-app-state --app <bundle-id> --json

# 3. 根据 element-index 执行操作
orca computer click --app <bundle-id> --element-index 42 --json
```

### 关键规则

- **每次操作后必须用返回的最新状态选择下一个 element-index**
- **Element 索引是树中显示的数字标签，可能稀疏，绝不从 `elementCount` 推断**
- **索引短暂有效**：延迟、导航、焦点变化、滚动、窗口变化、重渲染后失效

### 完整操作示例

```bash
# 1. 找到目标应用
orca computer list-apps --json
# → 找到 "com.spotify.client" (Spotify)

# 2. 获取状态，找播放按钮
orca computer get-app-state --app com.spotify.client --json
# → 在 treeText 中找到 "Play" 对应的索引，如 127

# 3. 点击播放
orca computer click --app com.spotify.client --element-index 127 --json

# 4. 等待 UI 变化确认
orca computer wait --app com.spotify.client --text "Pause" --json
```

---

## 4.3 状态读取与过滤技巧

### 基础状态读取

```bash
# 获取完整状态
orca computer get-app-state --app <app> --json

# 按文本过滤（只输出包含文本的元素及其祖先）
orca computer get-app-state --app <app> --query "Downloads" --json

# 限制输出元素数量（加快响应）
orca computer get-app-state --app <app> --max-elements 50 --json

# 读取特定元素及其子树（用于读取被截断的部分）
orca computer get-app-state --app <app> --element-index 312 --json

# 获取完整树（不截断，慎用，输出极大）
orca computer get-app-state --app <app> --full-tree --json
```

### 等待 UI 变化

```bash
# 等待文本出现
orca computer wait --app <app> --text "Saved" --json

# 等待元素启用
orca computer wait --app <app> --enabled "Continue" --json

# 等待窗口标题变化
orca computer wait --app <app> --window-title "Save As" --json
```

### 状态输出字段说明

| 字段 | 说明 |
|------|------|
| `result.snapshot.treeText` | 无障碍树文本（含 element 索引） |
| `result.snapshot.treeDiff` | 变化标记（`~` 变更、`-` 删除、新增返回完整树） |
| `result.screenshot.path` | 截图保存路径 |
| `result.screenshot.scale` | 截图缩放比（坐标换算用） |
| `truncation.truncated: true` | 树被截断，用 `--element-index` 读取隐藏部分 |

---

## 4.4 交互操作全集

### 基础查询

```bash
# 权限检查
orca computer permissions --json

# 能力检查
orca computer capabilities --json

# 列出应用
orca computer list-apps --json

# 启动应用
orca computer launch-app <app> --json

# 列出窗口（多窗口应用）
orca computer list-windows --app <app> --json
```

### 点击操作

```bash
# 元素点击（推荐）
orca computer click --app <app> --element-index <index> --json

# 坐标点击（备选）
orca computer click --app <app> --x 100 --y 100 --json

# 右键点击
orca computer click --app <app> --element-index <index> --mouse-button right --json
```

### 文本输入

```bash
# 设置字段值（语义操作，推荐用于可编辑字段）
orca computer set-value --app <app> --element-index <index> --value "text" --json

# 在指定元素光标处输入（不聚焦窗口）
orca computer type-text --app <app> --element-index <index> --text "text" --json

# 全局输入（需确认应用有聚焦文本接收器）
orca computer type-text --app <app> --text "text" --json

# 粘贴文本
orca computer paste-text --app <app> --text "text" --json
```

### 按键操作

```bash
# 单键/导航键
orca computer press-key --app <app> --key Return --json
orca computer press-key --app <app> --key Escape --json
orca computer press-key --app <app> --key Tab --json
orca computer press-key --app <app> --key ArrowUp --json

# 修饰键组合（仅一个修饰键+一个键）
orca computer hotkey --app <app> --key CmdOrCtrl+A --json
orca computer hotkey --app <app> --key CmdOrCtrl+C --json
orca computer hotkey --app <app> --key CmdOrCtrl+V --json
orca computer hotkey --app <app> --key Shift+Tab --json
```

### 滚动与拖拽

```bash
# 滚动
orca computer scroll --app <app> --element-index <index> --direction down --json
orca computer scroll --app <app> --x 100 --y 100 --direction up --json

# 拖拽
orca computer drag --app <app> --from-element-index <index> --to-element-index <index> --json
```

### 次级操作

```bash
# 右键菜单项、弹出菜单等
orca computer perform-secondary-action --app <app> --element-index <index> --action <name> --json
```

---

## 4.5 验证机制与未验证状态处理

### 验证状态对照表

| 状态 | 含义 | 处理建议 |
|------|------|----------|
| `verified` | 读回值确认变更成功 | 可报告成功 |
| `unverified (accessibility action unasserted)` | 无障碍调用成功但无后置断言 | 必须说明未验证 |
| `unverified (suspected noop)` | 调用成功但 1 秒后窗口树和窗口无变化 | 检查是否真执行，可能需重试 |
| `unverified (synthetic input)` | 合成输入无法验证 | 说明无法验证，必要时用 `--restore-window` |
| `unverified (text mismatch)` | 读回文本与预期不符 | 重新聚焦、全选、再输入 |
| `unverified (focus not text field)` | 非文本字段获焦，输入可能被其处理 | 确认目标是文本字段 |
| `unverified (scroll direction mismatch)` | 滚动方向与预期相反 | 反向滚动重试 |

### 核心原则

> **绝不将未验证操作报告为成功；涉及发送/提交/购买/删除的操作效果未证实时必须说明。**

### 语义操作优先级

1. **可编辑字段** → `set-value`（最高优先级，可验证）
2. **控件（按钮、复选框、下拉框）** → `click`
3. **仅在元素列出的操作名中** → `perform-secondary-action`

### 文本输入规则

- `type-text --element-index` 在指定文本字段光标处插入，替换选区，**不**聚焦窗口
- 仅在确认应用有聚焦文本接收器后使用无 `--element-index` 的 `type-text`
- 结果若非 `verified focusedText`，需检查返回状态确认文本落位

### 按键规则

- 单键/导航键 → `press-key` (Return, Escape, Tab, 方向键等)
- 修饰键组合 → `hotkey` (仅一个修饰键+一个键，如 `CmdOrCtrl+A`)
- 跨平台首选 `CmdOrCtrl+...`
- 退出/关闭应用的快捷键被拒绝（`system_shortcut_blocked`），改用语义操作

---

## 4.6 后台 vs 前台输入策略

### Delivery 字段含义

| 值 | 含义 |
|----|------|
| `background` | 用户前台窗口保持不动，操作在后台完成 |
| `foreground` | 目标应用被带到前台 |

### 绝不自行添加 `--restore-window`

它会带目标应用到前台并接管用户屏幕/键盘/鼠标。

### 必须询问用户后才能用 `--restore-window` 的情况

1. 操作失败返回 `background_unavailable` 且无语义替代方案
2. 后台操作报成功但 UI 未变且无语义替代方案
3. **macOS**: Chromium/Electron 拖拽、读取硬件指针的应用（游戏、OpenGL/Metal、Java/Tk）
4. **Windows**: 键盘输入需要目标窗口在前
5. **Linux/Windows**: 需要真实指针的操作

### 平台后台能力对比

| 操作 | macOS | Linux | Windows |
|------|-------|-------|---------|
| 元素点击 | ✅ 后台 | ✅ 后台 | ✅ UIA 后台 |
| set-value | ✅ 后台 | ✅ 后台 | ✅ UIA 后台 |
| type-text --element-index | ✅ 后台 | ✅ 后台 | ✅ UIA 后台 |
| 次级操作 | ✅ 后台 | ✅ 后台 | ✅ UIA 后台 |
| 坐标点击 | ❌ 拒绝 | ❌ 拒绝 | ❌ 需真实鼠标 |
| 滚动 | ❌ 拒绝 | ✅ 后台 | ❌ 需真实鼠标 |
| 拖拽 | ❌ 拒绝 | ❌ 拒绝 | ❌ 需真实鼠标 |
| 按键/热键 | ❌ 拒绝 | ❌ 拒绝 | ❌ 需窗口在前 |
| 粘贴 | ❌ 拒绝 | ❌ 拒绝 | ❌ 需窗口在前 |

---

## 4.7 平台差异

### macOS

- `list-windows`/`get-app-state` 可读取最小化、隐藏、其他 Space、其他 Stage Manager 阶段的窗口
- 元素操作（点击、set-value、type-text --element-index、次级操作）在后台工作
- 坐标点击、滚动、拖拽、按键、粘贴在后台被拒绝
- 会在用户上方打开菜单/对话框的操作预拒绝（右键、Control-点击、弹出菜单、以 `…` 结尾的按钮）
- 无 Dock 图标的应用（`accessory: true`，如菜单栏应用）仅在显示窗口时列出

### Linux

- 元素点击、set-value、type-text --element-index、次级操作、GTK 文本框 Return 在后台工作
- 滚动移动最近滚动条
- 真实指针/聚焦窗口操作被拒绝
- **Wayland**: 合成指针/键盘输入永远无法到达原生窗口，即使加 `--restore-window`
- 多窗口应用先用 `list-windows` 选择窗口

### Windows

- UI Automation 支持的控件：元素点击、set-value、type-text --element-index、滚动、次级操作
- WinForms/user32 原生控件通过窗口消息驱动
- 坐标点击、右键/中键/修饰键点击、无 Invoke/Select/Toggle 的元素点击、拖拽需要真实鼠标
- **键盘输入需要窗口在前**
- 文件选择器等对话框算作窗口一部分
- 多窗口应用优先 `--window-id`，次选 `--window-index`

---

## 4.8 典型应用实战

### 浏览器 (Chrome/Edge/Safari/Firefox)

```bash
# 1. 找到浏览器应用
orca computer list-apps --json
# → 找到 "com.google.Chrome" 或 "com.microsoft.Edgemac"

# 2. 直接设置地址栏值（推荐）
orca computer get-app-state --app com.google.Chrome --query "address" --json
# → 找到地址栏 element-index，如 45

orca computer set-value --app com.google.Chrome --element-index 45 --value "https://github.com" --json
orca computer press-key --app com.google.Chrome --key Return --json

# 3. 等待页面加载
orca computer wait --app com.google.Chrome --text "GitHub" --json

# 注意：
# - 不要假设原始输入去了地址栏
# - Linux/Windows 按 Return 需要浏览器窗口聚焦（需 --restore-window 询问用户）
# - 大标签栏可能只显示活动标签 + "inactive browser tabs omitted"
```

### 表单页面

```bash
# 每个字段操作后验证聚焦的 UI 元素
orca computer set-value --app <app> --element-index <idx> --value "text" --json
# → 检查返回 verification 字段

# 页面文本字段可能暴露无障碍操作但不移动 DOM 焦点
# 从已知聚焦字段用 Tab/Shift+Tab 或新截图坐标定位

# 草稿正文优先用 paste-text 到验证过的聚焦字段
orca computer paste-text --app <app> --text "长文本内容" --json
```

### Spotify

```bash
# 播放点击后 UI 常异步变化
orca computer click --app com.spotify.client --element-index <play-btn> --json

# 用 wait --text 等待变化确认
orca computer wait --app com.spotify.client --text "Pause" --json
```

### Slack 等虚拟化列表应用

```bash
# 无障碍树可能浅或包含滞后于屏幕的陈旧/缓存行
# 截图与树不一致时以截图为准

# 发送消息/触发工作流仍需显式权限
# 先检查 capabilities，确认有权限
```

---

## 4.9 启动应用

```bash
# 启动应用
orca computer launch-app <app> --json
```

- macOS/Windows 尝试后台启动，已运行则保持不动
- Electron 应用常自行带窗口到前台，读 `delivery` 字段
- `--activate` 仅在用户要求应用前台时使用
- **Linux 不支持**（新应用通常会抢前台），需用户手动启动

---

## 4.10 截图

- `get-app-state` 和操作默认请求截图，`--no-screenshot` 禁用
- 成功时保存路径在 `result.screenshot.path`，缺失时用内联 base64 `result.screenshot.data`
- 坐标为窗口局部坐标，需按截图缩放比换算：
  ```
  action_x = screenshot_pixel_x / screenshot.scale
  action_y = screenshot_pixel_y / screenshot.scale
  ```
- **优先用元素索引**，仅在检查最新截图缩放和窗口大小后用原始坐标

---

## 4.11 常见错误处理速查表

| 错误 | 处理 |
|------|------|
| `app_not_found` | 运行 `list-apps` 重试；Web 应用选包含它的桌面浏览器 |
| `app_blocked` | 停止，目标被刻意屏蔽 |
| `system_shortcut_blocked` | 用语义操作替代或询问用户 |
| `window_not_found/stale` | 运行 `list-windows` 选择当前选择器重试 |
| `background_unavailable` | 用语义操作；只能前台时询问用户后加 `--restore-window` |
| `window_not_focused` | 用 set-value/type-text --element-index；否则询问用户 |
| `element_not_found` | 索引过期，重新 `get-app-state` |
| `unsupported_capability` | 用语义替代或安装缺失依赖 |
| `action_not_supported` | 查看元素列出的操作重试 |
| `value_not_settable` | 聚焦字段用键盘输入 |
| `element_not_clickable` | 处理遮挡元素（对话框/弹出层），重新获取状态点击 |
| `element_not_enabled` | 先启用元素，重新获取状态操作 |
| `invalid_argument` | 修正命令参数 |
| `action_timeout` | 检查当前状态，用更简单语义操作或 `--no-screenshot` |
| `wait_timeout` | 运行 `get-app-state` 看实际状态，条件仍在满足中才加长超时 |
| `verification_failed` | 读回值不匹配，检查哪字段变了，重新聚焦全选再输入 |
| `screenshot_failed` | 用 `--no-screenshot` 或检查屏幕录制/截图权限 |
| `accessibility_error` | 运行 `capabilities`，检查无障碍权限，动作可能已执行需复查 |

---

## 4.12 最佳实践与反模式

### ✅ 最佳实践

1. **先尝试程序化路径** - 有 CLI/API 绝不上 Computer Use
2. **每步都用最新状态** - 操作后立即 `get-app-state` 取新索引
3. **优先语义操作** - `set-value` > `click` > `type-text` > `press-key`
4. **验证关键操作** - 发送/提交/删除类必须确认 `verified`
5. **后台优先** - 除非用户同意，不加 `--restore-window`
6. **用 `--query` 过滤** - 大幅减少输出、加快定位
7. **截图坐标换算** - 必须除以 `screenshot.scale`

### ❌ 反模式

| 反模式 | 后果 | 正确做法 |
|--------|------|----------|
| 从 `elementCount` 推断索引 | 索引稀疏，必定出错 | 用 `treeText` 里显示的实际索引 |
| 操作后不刷新状态 | 索引失效，点击错位 | 每步后 `get-app-state` |
| 用坐标点击代替元素点击 | 分辨率/缩放变化即失效 | 优先 `--element-index` |
| 自行加 `--restore-window` | 抢占用户输入焦点 | 必须询问用户 |
| 忽略 `unverified` 状态 | 误报成功，数据损坏风险 | 必须说明未验证 |
| Web 页面用 Computer Use | 脆慢、不可验证 | 用内置浏览器 `orca-cli` |
| 猜命令参数不看 help | 参数错误、浪费时间 | `orca computer <cmd> --help` |

---

## 快速命令速查

```bash
# 查询
orca computer permissions --json
orca computer capabilities --json
orca computer list-apps --json
orca computer list-windows --app <app> --json

# 状态
orca computer get-app-state --app <app> [--query <text>] [--max-elements <n>] [--element-index <n>] --json
orca computer wait --app <app> (--text <text> | --enabled <text> | --window-title <text>) --json

# 操作
orca computer click --app <app> --element-index <n> --json
orca computer set-value --app <app> --element-index <n> --value "text" --json
orca computer type-text --app <app> [--element-index <n>] --text "text" --json
orca computer press-key --app <app> --key Return --json
orca computer hotkey --app <app> --key CmdOrCtrl+A --json
orca computer scroll --app <app> --element-index <n> --direction down --json
orca computer drag --app <app> --from-element-index <n> --to-element-index <m> --json
orca computer perform-secondary-action --app <app> --element-index <n> --action <name> --json

# 应用
orca computer launch-app <app> --json
```

---

## 参考文档加载

```bash
# Computer Use 详细参考
orca skills get orca-cli --reference references/computer-use.md

# 列出所有 CLI 参考文档
orca skills get orca-cli --references
```

---

*本指南基于 `orca skills get orca-cli` 及其 `references/computer-use.md` 生成。详细参数请以 `orca computer <command> --help` 和最新 skills get 输出为准。*
