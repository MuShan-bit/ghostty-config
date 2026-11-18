#!/usr/bin/env bash
# Ghostty 配置安装脚本
# 用法：
#   ./install.sh                       # 在仓库目录里执行
#   curl -fsSL <raw>/install.sh | bash # 远程一行
set -euo pipefail

REPO="MuShan-bit/ghostty-config"
BRANCH="main"
RAW="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
CONFIG_FILE="$CONFIG_DIR/config"

info() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$1"; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$1" >&2; exit 1; }

# 优先用脚本同目录的 config；通过 curl | bash 执行时没有本地文件，改为下载
src=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  [[ -f "$here/config" ]] && src="$here/config"
fi

tmp=""
if [[ -z "$src" ]]; then
  tmp="$(mktemp)"
  trap 'rm -f "$tmp"' EXIT
  if curl -fsSL "$RAW/config" -o "$tmp" 2>/dev/null; then
    :
  elif command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    # 私有仓库：raw 链接匿名访问会 404，用已登录的 gh 取内容
    gh api "repos/$REPO/contents/config?ref=$BRANCH" \
      -H "Accept: application/vnd.github.raw" > "$tmp"
  else
    die "下载配置失败：仓库是私有的，请先 gh auth login，或改用 git clone 后本地执行"
  fi
  [[ -s "$tmp" ]] || die "下载到的配置为空"
  src="$tmp"
fi

mkdir -p "$CONFIG_DIR"

if [[ -f "$CONFIG_FILE" ]] && ! cmp -s "$src" "$CONFIG_FILE"; then
  backup="$CONFIG_FILE.bak.$(date +%Y%m%d%H%M%S)"
  cp "$CONFIG_FILE" "$backup"
  info "已备份原配置：$backup"
fi

install -m 644 "$src" "$CONFIG_FILE"
info "配置已写入：$CONFIG_FILE"

# Ghostty 正在运行的话直接热重载
if [[ "$(uname -s)" == "Darwin" ]] && pgrep -f "Ghostty.app/Contents/MacOS/ghostty" >/dev/null 2>&1; then
  if osascript -e 'tell application "Ghostty" to perform action "reload_config" on terminal 1' >/dev/null 2>&1; then
    info "Ghostty 已热重载"
  else
    warn "请按 Cmd + Shift + , 重载，或新开一个窗口"
  fi
else
  warn "Ghostty 未运行，启动后配置生效"
fi

cat <<'EOF'

提示：
  - 该配置依赖字体 Maple Mono NF CN，未安装请见 README
  - 标题栏居中依赖 tabs 风格，只对新窗口生效
EOF
