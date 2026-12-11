#!/bin/bash
# Vercel の「Ignored Build Step」。exit 0 = 本番・見本を作らない／exit 1 = 作る。
# Vercel の無料版は1日100回までしか更新できない（2026-12-09 上限に達した）。
# 中身の変わらない自動コミットでは作らない：
#   - コミットの説明に [skip deploy] がある（描きかけの絵の途中保存など）
#   - 変わったのが「ビルドのたびに作り直す一覧」や記録ファイルだけ
#     （blog-posts-data.json・job-posts-data.json は npm run build の prebuild で毎回作り直される）
set -u
msg="${VERCEL_GIT_COMMIT_MESSAGE:-$(git log -1 --pretty=%B 2>/dev/null)}"
case "$msg" in
  *"[skip deploy]"*) echo "skip: [skip deploy]"; exit 0 ;;
esac
if ! git rev-parse -q --verify HEAD^ >/dev/null 2>&1; then
  echo "build: 前のコミットが見えない"; exit 1
fi
changed=$(git diff --name-only HEAD^ HEAD)
[ -z "$changed" ] && { echo "build: 差分なし（念のため作る）"; exit 1; }
other=$(printf '%s\n' "$changed" | grep -vE '^(src/lib/blog-posts-data\.json|src/lib/job-posts-data\.json|state/|docs/|\.github/|README\.md$)' || true)
if [ -z "$other" ]; then
  echo "skip: 一覧・記録ファイルだけの変更"; printf '%s\n' "$changed"; exit 0
fi
echo "build: サイトの中身が変わった"; exit 1
