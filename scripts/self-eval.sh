#!/bin/bash
# 零成本自评脚本 - 基于 Git Diff 生成变化摘要
# 用法：在 heartbeat 或 cron 中调用

set -e
cd "$(dirname "$0")/.."

DATE=$(date +%Y-%m-%d)
REVIEW_DIR="agents/agent-personal-assistant/self-reviews"
SUMMARY_FILE="daily-changes-summary.txt"

# 1. 检查是否有变更
if [ -z "$(git status --porcelain)" ]; then
  echo "[$DATE] 无变更，跳过自评"
  exit 0
fi

# 2. 生成变化摘要
echo "=== Git Status ===" > "$SUMMARY_FILE"
git status --short >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
echo "=== Diff Stat ===" >> "$SUMMARY_FILE"
git diff --stat >> "$SUMMARY_FILE" 2>/dev/null || true
git diff --cached --stat >> "$SUMMARY_FILE" 2>/dev/null || true

# 3. 统计
ADDED=$(git diff --stat 2>/dev/null | tail -1 | grep -oP '\d+(?= insertion)' || echo "0")
DELETED=$(git diff --stat 2>/dev/null | tail -1 | grep -oP '\d+(?= deletion)' || echo "0")
FILES_CHANGED=$(git diff --stat 2>/dev/null | tail -1 | grep -oP '^\d+' || echo "0")

# 4. 生成自评报告
mkdir -p "$REVIEW_DIR"
cat > "$REVIEW_DIR/$DATE.md" << EOF
# $DATE 自评

## 变化摘要
- 变更文件: $FILES_CHANGED 个
- 新增行数: $ADDED
- 删除行数: $DELETED

## 变更内容
$(cat "$SUMMARY_FILE")

## 自评（待 Agent 填写）
- 主要行动：_
- 异常标记：_
- 明日关注：_
EOF

echo "[$DATE] 自评报告已生成: $REVIEW_DIR/$DATE.md"
rm -f "$SUMMARY_FILE"
