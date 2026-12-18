# Topic Researcher Bot - 主题资料收集整理 Bot

> 一个专门为「讲师/导师/技术分享者」生成结构化指导文件的 Orca Bot。
> 输入：一个主题 → 输出：可直接用于教学/指导/实操的 Markdown 指导文件。

---

## 目录结构

```
bot-topic-researcher/
├── README.md                    # 本文档
├── SOUL.md                      # Bot 核心人设
├── MEMORY.md                    # 长期记忆（用户偏好、常用来源、模板版本）
├── templates/
│   └── guide-template.md        # 标准输出模板
├── skills/
│   └── research-methodology/
│       └── SKILL.md             # 可复用的研究方法技能
├── automations/
│   ├── prompt-main.md           # 核心自动化 Prompt（按需触发版）
│   ├── prompt-scheduled.md      # 定时自动化 Prompt（周报版）
│   └── prompt-on-demand.md      # 手动/一次性触发 Prompt
└── scripts/
    └── setup-bot.sh             # 一键配置脚本（需在 Orca 环境运行）
```

---

## 核心能力

| 能力 | 说明 |
|------|------|
| 多源并行检索 | GitHub、网络搜索、Linear、Google Drive/Docs、Slack 历史 |
| 结构化整理 | 概念速览、知识地图、分层学习路径、实操清单、避坑指南、讲解话术 |
| 多格式交付 | Markdown 文件、Slack 频道、Linear Issue、GitHub PR 评论 |
| 可配置模板 | 支持自定义输出结构、受众分层、语言风格 |
| 版本化管理 | 每次生成带时间戳/版本号，便于迭代对比 |

---

## 快速开始

### 1. 在 Orca 中创建 Bot

1. 打开 Orca 桌面应用 → **Bots** 面板 → **New Bot**
2. 名称：`topic-researcher`
3. （可选）在 Bot 的聊天中发送系统指令，或直接通过自动化的 prompt 定义行为

### 2. 配置连接器（按需）

```bash
# 查看当前状态
orca-ide bot connectors

# GitHub（搜索 repo/issue/PR/awesome-list）
orca-ide bot connectors --offer github

# Slack（收集讨论、决策记录）
orca-ide bot connectors --offer slack

# Linear（查工单、设计文档）
orca-ide bot connectors --offer linear

# Google（Drive/Docs/Sheets/Calendar/Gmail）
orca-ide bot connectors --offer google

# 自定义 MCP 服务器（如浏览器、搜索 API）
orca-ide bot tools add <url_or_command> --name <name>
orca-ide bot tools connect <name>
```

### 3. 部署核心文件到 Bot 工作区

```bash
# 假设 Bot 的 home 目录在 ~/.orca/bots/topic-researcher/
# 将以下文件复制过去：
cp SOUL.md MEMORY.md ~/.orca/bots/topic-researcher/
cp -r templates skills ~/.orca/bots/topic-researcher/
```

### 4. 创建自动化

#### 方案 A：Slack @Bot 触发（推荐，交互式）

```bash
orca-ide automations create \
  --bot topic-researcher \
  --name "主题资料收集整理" \
  --prompt "$(cat automations/prompt-main.md)" \
  --on "slack.mentioned in=#your-channel" \
  --results-to "thread" \
  --json
```

> 将 `in=#your-channel` 替换为实际 Slack 频道名/ID（用 `orca-ide slack find "#频道名"` 获取 ref）

#### 方案 B：定时生成周报

```bash
orca-ide automations create \
  --bot topic-researcher \
  --name "每周技术主题深度报告" \
  --trigger weekly \
  --time 09:00 \
  --day 1 \
  --prompt "$(cat automations/prompt-scheduled.md)" \
  --provider codex \
  --repo id:<your-repo-id> \
  --results-to "channel:#research-output" \
  --json
```

#### 方案 C：手动/一次性触发

```bash
# 手动运行现有自动化
orca-ide automations run <automation-id> --json

# 或创建一次性
orca-ide automations create \
  --bot topic-researcher \
  --name "单次主题调研" \
  --once \
  --by "2026-12-20T10:00:00+08:00" \
  --prompt "$(cat automations/prompt-on-demand.md)" \
  --json
```

### 5. 测试验证

```bash
# 在 Slack @topic-researcher 主题：Rust 异步编程最佳实践
# 或手动运行
orca-ide automations run <automation-id> --json

# 查看运行历史
orca-ide automations runs --id <automation-id> --json
```

---

## 使用示例

### 触发方式 1：Slack 提及
```
@topic-researcher 主题：Kubernetes 控制器模式深度解析
```

### 触发方式 2：Bot Home Chat 直接对话
```
主题：GraphQL 联邦架构最佳实践
```

### 输出示例
生成文件：`GUIDE_Kubernetes控制器模式深度解析_2026-12-18_v1.md`

包含章节：
1. 核心概念速览（5 分钟读懂）
2. 知识地图
3. 分层学习路径（入门→进阶→实战→专家）
4. 实操清单
5. 常见误区与 FAQ
6. 延伸资源库
7. 讲解话术建议

---

## 自定义与扩展

### 修改输出模板
编辑 `templates/guide-template.md`，支持：
- 增加/删除章节
- 调整受众分层（初级/中级/高级/非技术）
- 修改语言风格（中英混合/纯中文/纯英文）
- 添加组织特有的检查项

### 调整研究策略
编辑 `skills/research-methodology/SKILL.md`：
- 资料来源优先级权重
- 去重验证阈值
- 时效性要求

### 扩展自动化 Prompt
编辑 `automations/prompt-*.md`：
- 增加预处理步骤（如：先判断主题类型再选策略）
- 加入人工审核门控（生成草稿→等待确认→定稿）
- 集成外部 API（如：自动查找相关会议视频、论文）

---

## 进阶架构：多 Bot 协作

如需处理超大主题，可拆分为专用 Bot 协作：

```
topic-researcher (协调者)
├── searcher (专职检索：GitHub/网络/内部)
├── synthesizer (专职综合：去重/结构化/验证)
├── formatter (专职排版：模板渲染/图表生成)
└── reviewer (专职审核：事实核查/完整性检查)
```

协作方式：
```bash
# 协调者分发任务
orca-ide orchestration send --to bot:searcher --type handoff --subject "搜集: Rust async" --body "..."

# 收集结果后合成
orca-ide orchestration send --to bot:synthesizer --type handoff --subject "综合: Rust async" --body-file search-results.json
```

---

## 故障排查

| 问题 | 排查步骤 |
|------|----------|
| 自动化不触发 | 1. `orca-ide automations trigger-options --bot topic-researcher` 确认触发器支持<br>2. 检查连接器状态 `orca-ide bot connectors`<br>3. 查看自动化是否 `--disabled` |
| 输出质量不佳 | 1. 检查 `SOUL.md` `MEMORY.md` 是否在 Bot home 目录<br>2. 调整 `prompt-main.md` 中的约束条件<br>3. 增加 few-shot 示例到 prompt |
| 结果未送达 | 1. 确认 `--results-to` 参数正确<br>2. Slack: 检查 Bot 是否在目标频道 `orca-ide slack check #channel --join`<br>3. Linear: 确认 Issue key 正确 |
| 连接器失效 | 1. `orca-ide bot connectors` 看是否显示报错<br>2. 重新授权：`orca-ide bot connectors --offer github` |

---

## 维护清单

- [ ] 定期更新 `MEMORY.md` 中的常用来源优先级
- [ ] 根据用户反馈迭代 `templates/guide-template.md`
- [ ] 监控自动化运行成功率：`orca-ide automations runs --id <id> --json`
- [ ] 清理过期的一次性自动化
- [ ] 备份 Bot home 目录（含 SOUL/MEMORY/skills）

---

## 相关文档

- [Orca CLI Bot 参考](https://orca.dev/docs/bots)
- [Automations 参考](https://orca.dev/docs/automations)
- [Orchestration 技能](https://orca.dev/docs/orchestration)
