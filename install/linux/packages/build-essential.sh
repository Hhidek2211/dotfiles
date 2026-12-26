#!/bin/bash
# nvim-treesitter がパーサーをビルドするための C コンパイラを入れる。
# root 権限が要るため、使えない環境では警告だけ出して正常終了する
set -euo pipefail

command -v cc >/dev/null 2>&1 && exit 0

if ! command -v apt-get >/dev/null 2>&1; then
  echo "warning: apt-get がないため、C コンパイラを入れられません" >&2
  exit 0
fi

if [ "$(id -u)" -eq 0 ]; then
  sudo=()
elif sudo -n true 2>/dev/null; then
  sudo=(sudo)
else
  echo "warning: sudo が使えないため、C コンパイラを入れられません（Treesitter のパーサーはビルドできません）" >&2
  exit 0
fi

"${sudo[@]}" apt-get update
"${sudo[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends build-essential
