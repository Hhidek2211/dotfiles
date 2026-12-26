#!/bin/bash
set -e

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  # 実体のディレクトリがあると ln はその中にリンクを作ってしまうため、上書きせずに知らせる
  if [ -d "$dst" ] && [ ! -L "$dst" ]; then
    echo "warning: $dst は実体のディレクトリなのでリンクしません。中身を移してから再実行してください" >&2
    return 0
  fi
  ln -sfn "$src" "$dst"
}

append_if_missing() {
  local file="$1" line="$2"
  [ -f "$file" ] || return 0
  grep -qF "$line" "$file" || printf '\n%s\n' "$line" >> "$file"
}

# skills/<name>/SKILL.md を各エージェントのスキルディレクトリへ symlink する。
# 他エージェントを導入したら SKILL_DESTS に行を足すだけでよい。
SKILL_DESTS=(
  "$HOME/.claude/skills"
)

link_skills() {
  local dest="$1"
  mkdir -p "$dest"

  # dotfiles から削除されたスキルの残骸リンクを掃除する（dest 配下の無関係なもの、
  # 例えば synced/ には触れない。dotfiles の skills/ を指す壊れた symlink のみ対象）
  for existing in "$dest"/*; do
    [ -L "$existing" ] || continue
    case "$(readlink "$existing")" in
      "$DOTFILES/skills/"*) [ -e "$existing" ] || rm "$existing" ;;
    esac
  done

  # skills/<name>/SKILL.md が存在するものだけをリンクする
  for skill in "$DOTFILES/skills"/*/; do
    [ -f "${skill}SKILL.md" ] || continue
    ln -sfn "${skill%/}" "$dest/$(basename "$skill")"
  done
}

for dest in "${SKILL_DESTS[@]}"; do
  link_skills "$dest"
done

# シンボリックリンク
link "$DOTFILES/.gitconfig"             "$HOME/.gitconfig"
link "$DOTFILES/.aliases"               "$HOME/.aliases"
link "$DOTFILES/.config/gh/config.yml"  "$HOME/.config/gh/config.yml"
link "$DOTFILES/.claude/CLAUDE.md"      "$HOME/.claude/CLAUDE.md"
link "$DOTFILES/.claude/settings.json"  "$HOME/.claude/settings.json"
link "$DOTFILES/.claude/statusline.sh"  "$HOME/.claude/statusline.sh"
link "$DOTFILES/.config/nvim"           "$HOME/.config/nvim"

# 各シェルの rc ファイルに .aliases の読み込みを追記
ALIASES_LINE='[ -f "$HOME/.aliases" ] && source "$HOME/.aliases"'
append_if_missing "$HOME/.zshrc"  "$ALIASES_LINE"
append_if_missing "$HOME/.bashrc" "$ALIASES_LINE"

# Starship のプロンプトを有効にする（.aliases で PATH が通った後に読み込ませる）
append_if_missing "$HOME/.zshrc"  'eval "$(starship init zsh)"'
append_if_missing "$HOME/.bashrc" 'eval "$(starship init bash)"'

# OS ごとにツールを入れる
case "$(uname -s)" in
  Darwin)
    if command -v brew >/dev/null 2>&1; then
      brew bundle --file="$DOTFILES/install/mac/Brewfile"
    else
      echo "warning: Homebrew がないため、ツールのインストールを飛ばします" >&2
    fi
    ;;
  Linux)
    for pkg in "$DOTFILES/install/linux/packages"/*.sh; do
      [ -f "$pkg" ] || continue
      bash "$pkg"
    done
    ;;
  *)
    echo "warning: 未対応の OS のため、ツールのインストールを飛ばします: $(uname -s)" >&2
    ;;
esac

echo "dotfiles installed."
