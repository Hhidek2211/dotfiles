#!/bin/bash
# Claude Code status line
# 1行目: モデル名+effort / リポジトリ名(なければホーム相対パス) / コンテキスト残り% / セッション名
# 2行目: レート制限(5時間・7日)の使用率とリセット時刻
input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name // "?"')
REPO=$(echo "$input" | jq -r '.workspace.repo.name // empty')
CWD=$(echo "$input" | jq -r '.workspace.current_dir // empty')
EFFORT=$(echo "$input" | jq -r '.effort.level // empty')
REMAIN=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')
RL5_PCT=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
RL5_RESET=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
RL7_PCT=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
RL7_RESET=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
SESSION=$(echo "$input" | jq -r '.session_name // empty')

# リポジトリ名が取れない場合はホームディレクトリからの相対パスにする
if [ -z "$REPO" ] && [ -n "$CWD" ]; then
  case "$CWD" in
    "$HOME"/*) REPO="~/${CWD#$HOME/}" ;;
    "$HOME") REPO="~" ;;
    *) REPO="$CWD" ;;
  esac
fi

CYAN='\033[36m'
MAGENTA='\033[35m'
GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
RESET='\033[0m'

# --- 1行目 ---
if [ -n "$EFFORT" ]; then
  MODEL_PART="[$MODEL - $EFFORT]"
else
  MODEL_PART="[$MODEL]"
fi
line1=("${CYAN}${MODEL_PART}${RESET}")
[ -n "$REPO" ] && line1+=("$REPO")

if [ -n "$REMAIN" ]; then
  R=${REMAIN%.*}
  if [ "$R" -ge 30 ]; then COLOR=$GREEN
  elif [ "$R" -ge 10 ]; then COLOR=$YELLOW
  else COLOR=$RED
  fi
  line1+=("${COLOR}${R}% left${RESET}")
fi

[ -n "$SESSION" ] && line1+=("${MAGENTA}${SESSION}${RESET}")

# --- 2行目: レート制限 ---
line2=()

if [ -n "$RL5_PCT" ] && [ -n "$RL5_RESET" ]; then
  P=${RL5_PCT%.*}
  if [ "$P" -lt 50 ]; then COLOR=$GREEN
  elif [ "$P" -lt 80 ]; then COLOR=$YELLOW
  else COLOR=$RED
  fi
  RESET_TIME=$(date -r "${RL5_RESET%.*}" +%H:%M 2>/dev/null)
  line2+=("${COLOR}5h:${P}%(→${RESET_TIME})${RESET}")
fi

if [ -n "$RL7_PCT" ] && [ -n "$RL7_RESET" ]; then
  P=${RL7_PCT%.*}
  if [ "$P" -lt 50 ]; then COLOR=$GREEN
  elif [ "$P" -lt 80 ]; then COLOR=$YELLOW
  else COLOR=$RED
  fi
  RESET_DATE=$(date -r "${RL7_RESET%.*}" +%m/%d 2>/dev/null)
  line2+=("${COLOR}7d:${P}%(→${RESET_DATE})${RESET}")
fi

join() {
  local out=""
  for p in "$@"; do
    if [ -z "$out" ]; then out="$p"; else out="$out | $p"; fi
  done
  echo -e "$out"
}

join "${line1[@]}"
[ "${#line2[@]}" -gt 0 ] && join "${line2[@]}"
exit 0
