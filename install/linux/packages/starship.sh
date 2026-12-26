#!/bin/bash
set -euo pipefail
LINUX_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$LINUX_DIR/versions.sh"
source "$LINUX_DIR/lib/arch.sh"
source "$LINUX_DIR/lib/download.sh"

has_version starship "$STARSHIP_VERSION" && exit 0

# arm64 向けは musl 版しか配布されていないため、両アーキテクチャとも静的リンクの musl 版を使う
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fetch_and_extract "https://github.com/starship/starship/releases/download/v$STARSHIP_VERSION/starship-$(detect_arch)-unknown-linux-musl.tar.gz" "$work"
install_bin "$work/starship" starship
