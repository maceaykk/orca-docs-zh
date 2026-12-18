#!/usr/bin/env bash
# Topic Researcher Bot - 一键配置脚本
# 用法：在 Orca 环境中运行（需已安装 orca-ide CLI）
# 将本项目文件部署到 Bot 工作区并创建核心自动化

set -euo pipefail

# ===================== 配置区 =====================
BOT_NAME="topic-researcher"
# 脚本位于 bot-topic-researcher/scripts/，项目根目录是上一级
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BOT_HOME="${HOME}/.orca/bots/${BOT_NAME}"
SLACK_CHANNEL="#tech-research"  # 修改为你的实际频道
REPO_ID=""  # 如需按 repo 运行，填入 repo ID（从 `orca-ide repo list --json` 获取）
# ===================== 配置区结束 =====================

echo "🤖 Topic Researcher Bot 配置脚本"
echo "=================================="
echo "Bot 名称: ${BOT_NAME}"
echo "项目根目录: ${PROJECT_ROOT}"
echo "Bot Home: ${BOT_HOME}"
echo ""

# 检查 orca-ide 可用性
if ! command -v orca-ide &> /dev/null; then
    echo "❌ 未找到 orca-ide CLI"
    echo "请先安装 Orca 或确保 orca-ide 在 PATH 中"
    exit 1
fi

# 检查 Bot 是否存在
echo "📋 检查 Bot 状态..."
if ! orca-ide bot list --json 2>/dev/null | grep -q "\"name\":\"${BOT_NAME}\""; then
    echo "⚠️  Bot '${BOT_NAME}' 尚未创建"
    echo "请先在 Orca 桌面应用中创建：Bots 面板 → New Bot → 名称: ${BOT_NAME}"
    read -p "创建完成后按回车继续，或 Ctrl+C 退出..." -r
fi

# 1. 部署核心文件到 Bot Home
echo ""
echo "📦 部署核心文件到 Bot Home..."
mkdir -p "${BOT_HOME}/templates"
mkdir -p "${BOT_HOME}/skills/research-methodology"

cp "${PROJECT_ROOT}/SOUL.md" "${BOT_HOME}/"
cp "${PROJECT_ROOT}/MEMORY.md" "${BOT_HOME}/"
cp "${PROJECT_ROOT}/templates/guide-template.md" "${BOT_HOME}/templates/"
cp "${PROJECT_ROOT}/skills/research-methodology/SKILL.md" "${BOT_HOME}/skills/research-methodology/"

echo "✅ 核心文件部署完成"

# 2. 配置连接器
echo ""
echo "🔌 配置连接器..."

connectors=("github" "slack" "linear" "google")
for conn in "${connectors[@]}"; do
    echo "  配置 ${conn}..."
    if orca-ide bot connectors --offer "${conn}" --json 2>/dev/null | grep -q "connected"; then
        echo "  ✅ ${conn} 已连接"
    else
        echo "  ⚠️  ${conn} 未连接，请手动授权（在 Bot Chat 中会弹出 Connect 卡片）"
    fi
done

# 3. 创建核心自动化（交互式 Slack @Bot 触发）
echo ""
echo "⚙️  创建核心自动化..."

AUTOMATION_NAME="主题资料收集整理"
PROMPT_FILE="${PROJECT_ROOT}/automations/prompt-main.md"

if [[ ! -f "${PROMPT_FILE}" ]]; then
    echo "❌ 找不到 prompt 文件: ${PROMPT_FILE}"
    exit 1
fi

echo "  创建自动化: ${AUTOMATION_NAME}"
echo "  触发器: slack.mentioned in=${SLACK_CHANNEL}"
echo "  结果投递: thread"

# 创建自动化（使用 --prompt-file 避免转义问题）
orca-ide automations create \
  --bot "${BOT_NAME}" \
  --name "${AUTOMATION_NAME}" \
  --prompt-file "${PROMPT_FILE}" \
  --on "slack.mentioned in=${SLACK_CHANNEL}" \
  --results-to "thread" \
  --json 2>&1 | tee /tmp/automation-create.log

AUTO_ID=$(cat /tmp/automation-create.log | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)

if [[ -n "${AUTO_ID}" ]]; then
    echo "✅ 自动化创建成功，ID: ${AUTO_ID}"
    echo "${AUTO_ID}" > "${BOT_HOME}/.main-automation-id"
else
    echo "⚠️  自动化创建可能失败，请检查日志"
    cat /tmp/automation-create.log
fi

# 4. 可选：创建定时周报自动化
read -p "是否创建定时周报自动化？（每周一 09:00，发到 #research-output）[y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "  创建周报自动化..."
    WEEKLY_PROMPT_FILE="${PROJECT_ROOT}/automations/prompt-scheduled.md"
    
    orca-ide automations create \
      --bot "${BOT_NAME}" \
      --name "每周技术主题深度报告" \
      --prompt-file "${WEEKLY_PROMPT_FILE}" \
      --trigger weekly \
      --time 09:00 \
      --day 1 \
      --results-to "channel:#research-output" \
      ${REPO_ID:+--repo id:${REPO_ID}} \
      --json 2>&1 | tee /tmp/weekly-create.log
    
    WEEKLY_ID=$(cat /tmp/weekly-create.log | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)
    if [[ -n "${WEEKLY_ID}" ]]; then
        echo "✅ 周报自动化创建成功，ID: ${WEEKLY_ID}"
    else
        echo "⚠️  周报自动化创建可能失败"
    fi
fi

# 5. 验证部署
echo ""
echo "🔍 验证部署..."

echo "  Bot 文件检查："
for f in SOUL.md MEMORY.md templates/guide-template.md skills/research-methodology/SKILL.md; do
    if [[ -f "${BOT_HOME}/${f}" ]]; then
        echo "  ✅ ${f}"
    else
        echo "  ❌ ${f} 缺失"
    fi
done

echo ""
echo "  自动化列表："
orca-ide automations list --bot "${BOT_NAME}" --json 2>/dev/null | jq -r '.automations[] | "  - \(.name) (\(.id)) [\(.trigger // .on // "manual")]"' || echo "  (无法获取，请手动检查)"

echo ""
echo "=================================="
echo "🎉 配置完成！"
echo ""
echo "下一步："
echo "1. 在 Slack 频道 ${SLACK_CHANNEL} 测试："
echo "   @${BOT_NAME} 主题：Rust 异步编程最佳实践"
echo ""
echo "2. 或在 Bot Home Chat 直接对话："
echo "   主题：Kubernetes 控制器模式"
echo ""
echo "3. 查看自动化运行历史："
echo "   orca-ide automations runs --id ${AUTO_ID:-<automation-id>} --json"
echo ""
echo "4. 如需调整 Prompt："
echo "   编辑 ${PROJECT_ROOT}/automations/prompt-main.md"
echo "   然后：orca-ide automations edit ${AUTO_ID:-<id>} --prompt-file ${PROJECT_ROOT}/automations/prompt-main.md"
echo ""
echo "📁 所有配置文件已部署到：${BOT_HOME}"
echo "📝 项目源文件位于：${PROJECT_ROOT}"
