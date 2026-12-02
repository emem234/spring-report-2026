#!/usr/bin/env bash
# 一键发布报告到 GitHub Pages（需先安装 gh CLI 并登录）
# 用法：bash deploy_github_pages.sh <你的GitHub用户名> [仓库名]
# 例：  bash deploy_github_pages.sh zhangsan spring-report-2026
set -euo pipefail

USER_NAME="${1:-}"
REPO="${2:-spring-report-2026}"

if [ -z "$USER_NAME" ]; then
  echo "用法: bash deploy_github_pages.sh <GitHub用户名> [仓库名]"; exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "[错误] 未安装 GitHub CLI。请先安装："
  echo "  Windows: winget install --id GitHub.cli"
  echo "  macOS:   brew install gh"
  echo "  然后运行 gh auth login 登录。"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "[错误] GitHub CLI 未登录。请先运行: gh auth login"; exit 1
fi

cd "$(dirname "$0")"

echo "[1/4] 创建仓库 $USER_NAME/$REPO ..."
gh repo create "$USER_NAME/$REPO" --public --confirm 2>/dev/null || echo "  仓库已存在，继续使用"

echo "[2/4] 初始化并推送文件 ..."
git init -q
git config user.name  "report-bot"
git config user.email "report-bot@users.noreply.github.com"
git add -A
git commit -q -m "Publish 2026 spring festival analysis report" || echo "  无新变更"
git branch -M main
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$USER_NAME/$REPO.git"
git push -q -f -u origin main

echo "[3/4] 开启 GitHub Pages ..."
gh api -X POST "repos/$USER_NAME/$REPO/pages" \
  -f 'source[branch]=main' -f 'source[path]=/' 2>/dev/null || echo "  Pages 可能已开启"

echo "[4/4] 等待部署完成 ..."
for i in $(seq 1 20); do
  STATUS=$(gh api "repos/$USER_NAME/$REPO/pages" --jq '.status' 2>/dev/null || echo "")
  if [ "$STATUS" = "built" ]; then break; fi
  sleep 3
done

echo ""
echo "============================================"
echo "分享链接（发给任何人即可在线访问）："
echo "https://$USER_NAME.github.io/$REPO/"
echo "============================================"
