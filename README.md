# Orca 中文文档体系 (orca-docs-zh)

> 统一的 Orca 中文文档体系，融合原 `learn-orca` 与 `learning-orca` 两个项目
> 版本：v1.0 | 基于 Orca CLI 官方指南整合 | 更新：2026-12-18

---

## 📚 文档体系概览

```
orca-docs-zh/
├── 00-快速入门指南.md              # 统一入口，5分钟上手
├── 01-CLI核心参考手册.md           # 纯命令行操作全覆盖 (36KB, 1102行)
├── 02-桌面版GUI操作手册.md         # 可视化界面深度指南 (31KB, 873行)
├── 03-Orchestration编排系统指南.md  # 多Agent任务编排 (13KB, 394行)
├── 04-Computer Use 计算机控制指南.md # GUI自动化控制 (18KB, 509行)
├── 05-Bots自动化与集成指南.md       # 团队Bot+服务集成 (24KB, 754行)
├── 06-核心原理与架构深度解析.md     # 架构设计与原理 (11KB, 288行)
└── 07-附录与参考/                   # 参考资料库
    ├── 07-01命令大全索引.md        # 按字母序命令索引
    ├── 07-02参考文档加载指南.md     # skills get 用法
    ├── 07-03术语表_中英对照.md      # 核心术语对照
    └── 07-04模板库/                # 实战模板
        ├── 任务规格模板.md
        ├── 工作移交模板.md
        └── 自动化模板.md
```

**总计**：7 大核心文档 + 4 个附录 + 3 个实战模板 ≈ **4895 行** 高质量中文文档

---

## 🎯 按角色的学习路径

| 角色 | 推荐阅读顺序 | 核心文档 |
|------|--------------|----------|
| **应用开发者** | 00 → 02 → 01(速查) → 05(按需) | 桌面版 GUI、CLI 速查表 |
| **DevOps / 自动化工程师** | 00 → 01 → 03 → 04(按需) | CLI 核心、编排系统、Computer Use |
| **团队 Bot 维护者** | 00 → 05 → 03(进阶) | Bots 自动化、编排进阶 |
| **插件/扩展开发者** | 00 → 02(§6) → 06 | 桌面版插件开发、架构原理 |
| **架构师 / 深度用户** | 00 → 06 → 03 → 04 | 核心原理、编排、Computer Use |

---

## ⚡ 快速开始

### 环境准备

```bash
# 开发环境
orca-dev

# 生产环境
orca-ide

# 获取版本匹配指南 (必做！)
orca skills get orca-cli
orca skills get orchestration
```

### 第一个 Worktree

```bash
# 创建独立工作树并启动 Codex
orca worktree create --name my-first-task --no-parent --agent codex --prompt "探索代码库结构" --json

# 查看当前工作树
orca worktree current --json
```

---

## 🔗 核心能力矩阵

| 能力领域 | 核心文档 | 关键命令 | 适用场景 |
|----------|----------|----------|----------|
| **工作树管理** | 01 §1.2 | `worktree create/list/set/rm` | 并行开发、Code Review、Bug 复现 |
| **Agent 启动/通信** | 01 §1.3, 1.5 | `agent launch/send`, `orchestration send` | 编码、审查、多 Agent 协作 |
| **终端操作** | 01 §1.4, 02 §2.4 | `terminal list/read/send/split/wait` | 开发服务器、测试、调试 |
| **内置浏览器** | 01 §1.11, 02 §2.3 | `goto/snapshot/click/fill/wait/screenshot` | Web 测试、手动验证、截图 |
| **编排系统** | 03 | `worker-start/send/reply/task-create` | 复杂流水线、多 Agent 协作、决策闸 |
| **Computer Use** | 04 | `computer click/set-value/type-text/wait` | 无 API 应用自动化、跨应用工作流 |
| **Bot 自动化** | 05 | `automations create`, `bot connectors` | 团队协作、服务集成、事件驱动 |
| **插件开发** | 02 §2.6 | `plugin create/validate/dev watch/shot` | 自定义面板、语法高亮、主题 |

---

## 📖 参考文档加载

```bash
# CLI 核心参考文档
orca skills get orca-cli --reference references/browser.md
orca skills get orca-cli --reference references/automations.md
orca skills get orca-cli --reference references/bots.md
orca skills get orca-cli --reference references/plugins.md

# Orchestration 参考文档
orca skills get orchestration --reference references/coordinator-loop.md
orca skills get orchestration --reference references/placement-and-remote.md
orca skills get orchestration --reference references/recovery-and-cleanup.md

# 列出所有可用参考文档
orca skills get orca-cli --references
orca skills get orchestration --references
```

---

## 🛠️ 实战模板

| 模板 | 用途 | 位置 |
|------|------|------|
| 任务规格模板 | Worker 任务标准化描述 | `07-附录与参考/07-04模板库/任务规格模板.md` |
| 工作移交模板 | Bot/人工接管工作区上下文传递 | `07-附录与参考/07-04模板库/工作移交模板.md` |
| 自动化模板 | 常用 Automation 创建命令 | `07-附录与参考/07-04模板库/自动化模板.md` |

---

## 🔄 版本同步机制

```bash
# 建议在 CI 中自动化检查：
# 1. 运行 `orca skills get orca-cli --full` 获取最新指南
# 2. 对比文档中的命令参数、标志是否过期
# 3. 自动生成 "命令变更检测报告"
```

### 内容归属标记

每章节顶部建议标记：
```markdown
> **来源**：learn-orca CLI手册 §2.2 + learning-orca §1.2
> **最后同步**：Orca CLI v0.47.0 (2026-12-15)
> **维护者**：@your-team
```

---

## 📝 合并历史

本文档体系由以下两个项目合并而来：

| 原项目 | 文档 | 特色 |
|--------|------|------|
| `learn-orca` | `orca-cli-manual-zh.md` (1014行) | CLI 完整手册 |
| | `orca-desktop-manual-zh.md` (887行) | 桌面版 GUI 深度指南 |
| `learning-orca` | `ORCA_CN_DOCS.md` (约900行) | 核心功能+编排+Computer Use |
| | `ORCA_BOTS_CN_GUIDE.md` (约650行) | Bots 专题深度指南 |

**合并分析报告**：`../learn-orca/合并分析报告.md`

---

## 🤝 贡献指南

1. **命令验证**：所有命令示例需可执行，CI 中做语法检查
2. **版本匹配**：更新前先 `skills get` 确认当前版本参数
3. **交叉引用**：章节间使用相对链接，避免绝对路径
4. **术语统一**：新增核心概念同步更新 `07-03术语表_中英对照.md`

---

*基于 Orca CLI 官方指南 (`orca skills get orca-cli` 及 `orca skills get orchestration`) 整合生成。如发现命令与实际不符，请以 `orca <command> --help` 和最新 `skills get` 输出为准。*
