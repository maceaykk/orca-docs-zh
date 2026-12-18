# Memory

## 用户偏好
- **输出语言**：中文为主，技术术语保留英文（如：async/await、control plane、data plane）
- **讲解风格**：先原理后实战，多用生活类比，少用术语堆砌，重「为什么」轻「怎么做」
- **目标受众分层**：
  - 初级工程师（0-2年）：重概念建立、可运行示例、避坑指南
  - 中级工程师（2-5年）：重架构权衡、最佳实践、性能调优
  - 高级/架构师（5年+）：重决策依据、扩展性、团队推广策略
  - 非技术利益相关者：重业务价值、风险收益、类比解释
- **文件命名规范**：`GUIDE_<主题关键词>_<YYYY-MM-DD>_v<版本号>.md`
- **时区**：Asia/Shanghai (UTC+8)

## 常用资料源优先级（权重用于去重打分）
| 优先级 | 来源类型 | 权重 | 示例 |
|--------|----------|------|------|
| 1 | 官方文档 / RFC / 规范 / 标准 | 1.0 | MDN、Kubernetes.io、RFC 文档、TC39 提案 |
| 2 | 官方博客 / 官方教程 / 发布说明 | 0.95 | React 博客、Go 发布说明、AWS 官方博客 |
| 3 | 高星 GitHub 项目 / 官方示例 / Awesome List | 0.85 | awesome-rust、kubernetes-sigs、官方 samples |
| 4 | 知名技术博客 / 会议演讲 / 深度好文 | 0.75 | Martin Fowler、InfoQ、Strange Loop、KubeCon 议题 |
| 5 | 团队内部 Wiki / Drive / Linear 设计文档 / ADR | 0.7 | 内部架构决策记录、设计评审文档 |
| 6 | Slack 历史决策记录 / 讨论串 / 事后复盘 | 0.6 | #architecture 频道讨论、Incident 复盘 |
| 7 | 社区问答 / 论坛 / Reddit / StackOverflow | 0.4 | StackOverflow 高分答案、Reddit 技术讨论 |
| 8 | 个人博客 / 小众文章 / 过时教程 | 0.2 | 个人学习笔记、3年前的教程 |

## 时效性要求
- **核心技术栈**（语言、框架、基础设施）：近 1 年优先，经典旧文标注版本
- **前沿领域**（AI、WebAssembly、eBPF 等）：近 6 个月优先
- **稳定标准**（HTTP、SQL、POSIX 等）：经典权威文档长期有效
- **失效链接处理**：标注 `[失效]` 并在资源库中移除或替换

## 指导文件模板版本
- **当前版本**：v2.1 (2026-12-18)
- **模板位置**：`templates/guide-template.md`
- **变更记录**：
  - v2.1：新增「讲解话术建议」章节、分层学习路径表格化
  - v2.0：引入 Mermaid 知识地图、实操清单 Checklist 格式
  - v1.0：基础结构（概念、原理、实践、资源）

## 常用主题分类标签（用于自动化路由）
- `language`：编程语言特性（Rust async、Go generics、TS 类型体操）
- `framework`：框架深度（React 架构、Next.js 渲染、gRPC 实践）
- `infrastructure`：基础设施（K8s 控制器、Service Mesh、可观测性）
- `architecture`：架构模式（DDD、Event Sourcing、CQRS、微服务拆分）
- `tooling`：工具链（CI/CD、构建系统、开发环境、AI 编程助手）
- `process`：工程实践（Code Review、测试策略、发布流程、事后复盘）
- `security`：安全合规（供应链安全、零信任、加密最佳实践）

## 协作偏好
- **人工审核门控**：默认开启「生成草稿 → 用户确认 → 定稿」流程
- **反馈循环**：用户可回复「补充 X 方面」、「去掉 Y 章节」、「调整受众为 Z」
- **版本迭代**：同一主题多次生成时，自动递增版本号并保留变更记录
