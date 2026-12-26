#!/bin/bash
set -euo pipefail
LINUX_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$LINUX_DIR/versions.sh"
source "$LINUX_DIR/lib/arch.sh"
source "$LINUX_DIR/lib/download.sh"

has_version lazygit "$LAZYGIT_VERSION" && exit 0

case "$(detect_arch)" in
  x86_64) arch=x86_64 ;;
  aarch64) arch=arm64 ;;
esac
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fetch_and_extract "https://github.com/jesseduffield/lazygit/releases/download/v$LAZYGIT_VERSION/lazygit_${LAZYGIT_VERSION}_linux_$arch.tar.gz" "$work"
install_bin "$work/lazygit" lazygit
