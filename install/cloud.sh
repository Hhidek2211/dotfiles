#!/bin/bash
# クラウドの Claude 環境のセットアップスクリプトから呼び、CLAUDE.md とスキルだけを symlink する。
# settings.json やツール類も含めて入れる場合は install.sh を使う。
set -e

DOTFILES="$(cd "$(dirname "$0")/.." && pwd)"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  # 実体のディレクトリがあると ln はその中にリンクを作ってしまうため、上書きせずに知らせる
  if [ -d "$dst" ] && [ ! -L "$dst" ]; then
    echo "warning: $dst は実体のディレクトリなのでリンクしません" >&2
    return 0
  fi
  ln -sfn "$src" "$dst"
}

link "$DOTFILES/.claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"

# ~/.claude/skills には環境側のスキルが入っているため、スキルごとにリンクする
for skill in "$DOTFILES/skills"/*/; do
  [ -f "${skill}SKILL.md" ] || continue
  link "${skill%/}" "$HOME/.claude/skills/$(basename "$skill")"
done

echo "dotfiles installed for cloud."
