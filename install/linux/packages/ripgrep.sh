#!/bin/bash
set -euo pipefail
LINUX_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$LINUX_DIR/versions.sh"
source "$LINUX_DIR/lib/arch.sh"
source "$LINUX_DIR/lib/download.sh"

has_version rg "$RIPGREP_VERSION" && exit 0

name="ripgrep-$RIPGREP_VERSION-$(detect_arch)-unknown-linux-gnu"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fetch_and_extract "https://github.com/BurntSushi/ripgrep/releases/download/$RIPGREP_VERSION/$name.tar.gz" "$work"
install_bin "$work/$name/rg" rg
