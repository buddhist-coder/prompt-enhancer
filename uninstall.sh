#!/usr/bin/env bash
#
# prompt-enhancer 卸载脚本
# 从 Claude Code 和 Codex CLI 各自的 skills 目录中删除本 skill。
# 如果存在 personal-overrides.md，默认会询问是否一起删；
# 用 `./uninstall.sh --force` 跳过询问，全部删除。
#
set -euo pipefail

NAME="prompt-enhancer"
FORCE=0
if [ "${1:-}" = "--force" ]; then
    FORCE=1
fi

uninstall_one() {
    local parent="$1"
    local label="$2"
    local target="$parent/$NAME"

    if [ ! -d "$target" ]; then
        echo "[skip] $label  $target 不存在"
        return 0
    fi

    # 检查是否有 personal-overrides.md
    if [ -f "$target/personal-overrides.md" ] && [ $FORCE -eq 0 ]; then
        echo
        echo "[警告] $label  发现 personal-overrides.md：$target/personal-overrides.md"
        printf "       是否一并删除？[y/N] "
        read -r answer
        if [ "$answer" != "y" ] && [ "$answer" != "Y" ]; then
            # 保留 personal-overrides，备份后再删
            local backup
            backup="$HOME/$NAME-personal-overrides.backup.$(date +%Y%m%d-%H%M%S).md"
            cp "$target/personal-overrides.md" "$backup"
            rm -rf "$target"
            echo "[OK ] $label  已删除 $target；个人覆盖已备份到 $backup"
            return 0
        fi
    fi

    rm -rf "$target"
    echo "[OK ] $label  已删除 $target"
}

echo "Uninstalling $NAME ..."
echo
uninstall_one "$HOME/.claude/skills" "Claude Code"
uninstall_one "$HOME/.codex/skills"  "Codex CLI  "
echo
echo "完成。"
