#!/usr/bin/env bash
#
# prompt-enhancer 安装脚本
# 同时安装到 Claude Code（~/.claude/skills/）和 Codex CLI（~/.codex/skills/）。
# 哪个 CLI 的目录不存在就跳过哪个。
# 自动保护 personal-overrides.md，不会被覆盖。
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/skill"
NAME="prompt-enhancer"

# 安全检查
if [ ! -d "$SRC" ]; then
    echo "[ERROR] 找不到源目录：$SRC" >&2
    echo "        请在 prompt-enhancer 仓库根目录下运行本脚本。" >&2
    exit 1
fi

if [ ! -f "$SRC/SKILL.md" ]; then
    echo "[ERROR] $SRC/SKILL.md 不存在，仓库可能不完整。" >&2
    exit 1
fi

install_one() {
    local parent="$1"
    local label="$2"

    if [ ! -d "$parent" ]; then
        echo "[skip] $label  父目录 $parent 不存在（未安装该 CLI？）"
        return 0
    fi

    local target="$parent/$NAME"
    local backup=""

    # 保护既存的 personal-overrides.md
    if [ -f "$target/personal-overrides.md" ]; then
        backup="$(mktemp)"
        cp "$target/personal-overrides.md" "$backup"
    fi

    # 干净安装
    rm -rf "$target"
    cp -R "$SRC" "$target"

    # 还原 personal-overrides.md
    if [ -n "$backup" ]; then
        cp "$backup" "$target/personal-overrides.md"
        rm "$backup"
        echo "[OK ] $label  已安装到 $target（保留了 personal-overrides.md）"
    else
        echo "[OK ] $label  已安装到 $target"
    fi
}

echo "Installing $NAME ..."
echo
install_one "$HOME/.claude/skills" "Claude Code"
install_one "$HOME/.codex/skills"  "Codex CLI  "
echo
echo "完成。用法："
echo "  Codex CLI    \$prompt-enhancer <你的原始需求>"
echo "  Claude Code  让助手使用 prompt-enhancer skill 处理 <你的原始需求>"
echo
echo "启用个人化覆盖（可选）："
echo "  cp ~/.claude/skills/$NAME/personal-overrides.md.example \\"
echo "     ~/.claude/skills/$NAME/personal-overrides.md"
echo "  cp ~/.codex/skills/$NAME/personal-overrides.md.example \\"
echo "     ~/.codex/skills/$NAME/personal-overrides.md"
echo "  然后编辑这两份 personal-overrides.md 加你的偏好。"
