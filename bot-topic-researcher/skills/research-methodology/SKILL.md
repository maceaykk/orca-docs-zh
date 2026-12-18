---
name: research-methodology
description: 标准化的多源资料收集与整理方法论，供 Topic Researcher Bot 复用
---

# Research Methodology Skill

## 标准检索策略

### 1. 来源分级与权重
```
优先级 1 (权重 1.0)：官方文档、RFC、标准规范、语言参考
优先级 2 (权重 0.95)：官方博客、发布说明、官方教程
优先级 3 (权重 0.85)：高星 GitHub 项目、官方示例、Awesome List
优先级 4 (权重 0.75)：知名技术博客、顶级会议演讲、深度长文
优先级 5 (权重 0.7)：内部 Wiki、Drive、Linear 设计文档、ADR
优先级 6 (权重 0.6)：Slack 历史决策、讨论串、事后复盘
优先级 7 (权重 0.4)：社区问答、论坛、StackOverflow 高分答案
优先级 8 (权重 0.2)：个人博客、小众文章、过时教程
```

### 2. 检索关键词构建策略
- **核心词**：主题标准名称 + 别名 + 缩写
- **扩展词**："best practices"、"patterns"、"anti-patterns"、"architecture"、"internals"、"deep dive"
- **限定词**：年份、版本号、语言、框架、云厂商
- **否定词**："deprecated"、"legacy"、"v1"、"old" (除非主题是迁移)

### 3. 并行检索源矩阵
| 源类型 | 搜索接口 | 典型查询 | 结果处理 |
|--------|----------|----------|----------|
| GitHub | `gh api /search/repositories` | topic:rust async awesome | 按 star 排序，取前 20 |
| GitHub | `gh api /search/code` | "control plane" language:go | 精确匹配代码片段 |
| 网络搜索 | MCP Browser / 搜索 API | "Kubernetes controller pattern deep dive" | 取前 10，去重域名 |
| Linear | `orca linear search` | "controller pattern" | 团队内部设计文档 |
| Google Drive | `orca drive search` | "architecture decision controller" | 内部 ADR、设计稿 |
| Slack | `orca slack find --search` | "controller pattern decision" | 历史讨论、决策记录 |

## 去重与验证规则

### 1. 内容去重（基于语义哈希）
- 同一核心观点/代码片段出现 ≥2 独立高权重源 → 采信
- 单一来源独有观点 → 标注「单一来源」，降低置信度
- 完全相同文本（复制粘贴）→ 保留权重最高的来源

### 2. 时效性验证
```
核心技术栈（语言/框架/基础设施）：
  - 近 1 年文档：权重 × 1.0
  - 1-3 年：权重 × 0.7，标注版本
  - 3 年+：权重 × 0.3，仅作历史参考

前沿领域（AI/Wasm/eBPF/量子等）：
  - 近 6 个月：权重 × 1.0
  - 6-12 个月：权重 × 0.6
  - 1 年+：权重 × 0.2

稳定标准（HTTP/SQL/POSIX/TCP 等）：
  - 权威规范长期有效，不衰减
```

### 3. 可执行性验证（代码/配置示例）
- 必须标注验证版本/环境
- 优先引用官方示例/可运行仓库
- 无法验证的示例 → 标注「未验证」，不作为核心依据

### 4. 链接有效性
- 生成时实时 HEAD 检查关键链接
- 失效链接标注 `[失效]` 并在资源库标记
- 提供 Wayback Machine/归档备选链接

## 结构化输出原则

### 1. MECE 拆解（相互独立、完全穷尽）
- 知识地图：概念/原理/组件/实践/坑/工具/进阶 — 七大分支互不重叠
- 学习路径：入门/进阶/实战/专家 — 四阶段目标递进、受众分层
- 资源库：官方/深度/案例/工具/内部 — 五大类覆盖全谱系

### 2. 面向三大使用场景分版本
| 场景 | 侧重 | 产出差异 |
|------|------|----------|
| **教学/分享** | 认知建立、类比、互动、节奏 | 精简核心、重话术、多 Demo、有提问设计 |
| **指导他人学习** | 路径清晰、验收明确、资源分级 | 完整路径表、Checklist、分阶段资源、避坑指南 |
| **实操落地** | 可执行、可验证、可回滚、可监控 | 详细步骤表、代码片段、验收标准、Runbook |

### 3. 模板变量规范
所有模板变量采用 `{{UPPER_SNAKE_CASE}}` 格式，分类前缀：
- `TOPIC`、`DATE`、`VERSION`、`MODE`、`AUDIENCE`：元信息
- `ONE_LINE_DEFINITION`、`CORE_VALUE` 等：内容槽位
- `SOURCE_STATS`、`OFFICIAL_COUNT` 等：统计信息
- `ANALOGY_*_CONCEPT`、`DEMO_*_CONTENT` 等：教学专用

## 质量门控

### 自动检查项（生成前必须通过）
- [ ] 至少 3 个优先级 1-3 来源
- [ ] 核心概念有 ≥2 独立来源确认
- [ ] 所有代码示例标注版本/环境
- [ ] 关键链接 HEAD 检查通过
- [ ] 无单一来源独有的核心结论
- [ ] 模板变量填充完整率 ≥ 90%

### 人工审核建议项
- [ ] 类比是否贴切、无误导
- [ ] 学习路径时间估算是否合理
- [ ] 实操步骤是否在目标环境可跑通
- [ ] 敏感信息是否已脱敏
- [ ] 版本号与变更记录一致

## 扩展点

### 自定义检索器接口
```typescript
interface CustomSearcher {
  name: string;
  search(query: SearchQuery): Promise<SearchResult[]>;
  weight: number;  // 0-1
  maxResults: number;
}
```

### 自定义验证器
```typescript
interface Validator {
  name: string;
  validate(content: ContentBlock): ValidationResult;
}
```

### 自定义模板渲染器
```typescript
interface TemplateRenderer {
  name: string;
  render(template: string, vars: Record<string, string>): string;
}
```

---

## 版本历史

| 版本 | 日期 | 变更 |
|------|------|------|
| 1.0 | 2026-12-18 | 初版：检索策略、去重验证、输出原则、质量门控 |

---

*本 Skill 可被 Topic Researcher Bot 及其协作 Bot（searcher/synthesizer/formatter）复用*
*更新后需在各 Bot 的 skills 目录同步，或通过 Orca Plugin 机制分发*
