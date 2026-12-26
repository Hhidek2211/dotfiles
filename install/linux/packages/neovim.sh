#!/bin/bash
set -euo pipefail
LINUX_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$LINUX_DIR/versions.sh"
source "$LINUX_DIR/lib/arch.sh"
source "$LINUX_DIR/lib/download.sh"

has_version nvim "v$NEOVIM_VERSION" && exit 0

# 配布物は bin/ と lib/ を含むディレクトリなので、~/.local/opt に置いて nvim だけをリンクする
case "$(detect_arch)" in
  x86_64) arch=x86_64 ;;
  aarch64) arch=arm64 ;;
esac
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fetch_and_extract "https://github.com/neovim/neovim/releases/download/v$NEOVIM_VERSION/nvim-linux-$arch.tar.gz" "$work"

opt_dir="$HOME/.local/opt/nvim-$NEOVIM_VERSION"
rm -rf "$opt_dir"
mkdir -p "$HOME/.local/opt" "$BIN_DIR"
mv "$work/nvim-linux-$arch" "$opt_dir"
ln -sfn "$opt_dir/bin/nvim" "$BIN_DIR/nvim"
