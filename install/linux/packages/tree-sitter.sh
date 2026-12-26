#!/bin/bash
set -euo pipefail
LINUX_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$LINUX_DIR/versions.sh"
source "$LINUX_DIR/lib/arch.sh"
source "$LINUX_DIR/lib/download.sh"

has_version tree-sitter "$TREE_SITTER_VERSION" && exit 0

case "$(detect_arch)" in
  x86_64) arch=x64 ;;
  aarch64) arch=arm64 ;;
esac
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fetch_and_extract "https://github.com/tree-sitter/tree-sitter/releases/download/v$TREE_SITTER_VERSION/tree-sitter-linux-$arch.gz" "$work"
install_bin "$work/tree-sitter-linux-$arch" tree-sitter
