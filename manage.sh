#!/usr/bin/env bash
set -e

# ── PATH setup ──────────────────────────────────────────────
export PATH="$HOME/.local/go/bin:$HOME/.local/bin:$HOME/tmp/node_js/node-v22.22.1-linux-x64/bin:$PATH"
PROJECT="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT"

# ── helpers ─────────────────────────────────────────────────
die()   { echo "❌ $*" >&2; exit 1; }
ok()    { echo "✅ $*"; }

usage() {
  cat <<'EOF'
╔══════════════════════════════════════════╗
║  杨淏翔 YANG Haoxiang  ·  网站管理工具   ║
╠══════════════════════════════════════════╣
║                                          ║
║  ./manage.sh serve      本地预览         ║
║  ./manage.sh build      生产构建         ║
║  ./manage.sh deploy     推上 GitHub      ║
║  ./manage.sh post       新建博客         ║
║  ./manage.sh resume     编辑简历数据     ║
║                                          ║
╚══════════════════════════════════════════╝
EOF
  exit 0
}

check_deps() {
  command -v hugo  >/dev/null 2>&1 || die "hugo 未安装，请先安装 Hugo extended"
  command -v node  >/dev/null 2>&1 || die "node 未安装"
  command -v npm   >/dev/null 2>&1 || die "npm 未安装"
  [ -d node_modules ] || { echo "⏳ 安装前端依赖..." && npm install --silent; }
}

# ── commands ────────────────────────────────────────────────

cmd_serve() {
  check_deps
  echo "🔥 启动开发服务器 → http://localhost:1313"
  echo "   按 Ctrl+C 停止"
  hugo server --bind 0.0.0.0 --port 1313 --baseURL http://localhost:1313
}

cmd_build() {
  check_deps
  echo "🔨 构建生产版本..."
  hugo --minify
  ok "构建完成 → public/"
}

cmd_deploy() {
  check_deps

  # Build first
  echo "🔨 构建..."
  hugo --minify

  # Git
  if [ -z "$(git status --porcelain)" ]; then
    echo "📭 没有变更，跳过提交"
  else
    git add -A
    msg="${1:-更新网站内容}"
    git commit -m "$msg" || true
  fi

  # Push
  if git remote | grep -q origin; then
    echo "🚀 推送到 GitHub..."
    git push origin main
    ok "推送完成！GitHub Actions 将自动部署到 cr4c1an.github.io"
  else
    die "未配置 Git remote。请先：git remote add origin git@github.com:cr4c1an/cr4c1an.github.io.git"
  fi
}

cmd_post() {
  check_deps
  title="${1:-}"
  if [ -z "$title" ]; then
    read -rp "📝 文章标题: " title
  fi
  [ -z "$title" ] && die "标题不能为空"

  slug=$(echo "$title" | tr '[:upper:]' '[:lower:]' | sed 's/ /-/g')
  date=$(date +%Y-%m-%d)

  # Generate both language versions
  cat > "content/posts/${slug}.zh-cn.md" <<EOF
---
title: "${title}"
date: ${date}
draft: false
tags: []
categories: []
---

<!-- 在这里写中文内容 -->
EOF

  cat > "content/posts/${slug}.en.md" <<EOF
---
title: "${title}"
date: ${date}
draft: false
tags: []
categories: []
---

<!-- Write English content here -->
EOF

  ok "已创建：content/posts/${slug}.zh-cn.md"
  ok "已创建：content/posts/${slug}.en.md"
  echo ""
  echo "用你喜欢的编辑器打开编辑即可。"
  echo "本地预览: ./manage.sh serve"
}

cmd_resume() {
  echo "简历数据文件："
  echo ""
  echo "  中文 ←→ 英文"
  echo "  ─────────────"
  for section in about skills experiences education projects; do
    zh="data/zh-cn/sections/${section}.yaml"
    en="data/en/sections/${section}.yaml"
    if [ -f "$zh" ] && [ -f "$en" ]; then
      # Check if enabled
      if grep -q 'enable: true' "$zh" 2>/dev/null; then
        echo "  🟢 ${section}  → ${zh}"
        echo "                ${en}"
      else
        echo "  ⚪ ${section}  → ${zh}  (已禁用)"
        echo "                ${en}"
      fi
    fi
  done
  echo ""
  echo "  编辑命令："
  echo "  \$EDITOR data/zh-cn/sections/experiences.yaml"
  echo "  \$EDITOR data/en/sections/experiences.yaml"
  echo ""
  read -rp "输入要编辑的 section 名称 (回车跳过): " sec
  [ -n "$sec" ] && ${EDITOR:-vim} "data/zh-cn/sections/${sec}.yaml" "data/en/sections/${sec}.yaml"
}

# ── main ────────────────────────────────────────────────────
case "${1:-}" in
  serve)   cmd_serve ;;
  build)   cmd_build ;;
  deploy)  shift; cmd_deploy "$*" ;;
  post)    shift; cmd_post "$*" ;;
  resume)  cmd_resume ;;
  *)       usage ;;
esac
