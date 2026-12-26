BIN_DIR="$HOME/.local/bin"

# url を取得して dest_dir に展開する（.tar.gz と単体の .gz に対応）
fetch_and_extract() {
  local url="$1" dest_dir="$2"
  local file="$dest_dir/$(basename "$url")"
  mkdir -p "$dest_dir"
  echo "download: $url"
  curl -fsSL "$url" -o "$file"
  case "$file" in
    *.tar.gz) tar -xzf "$file" -C "$dest_dir" ;;
    *.gz) gunzip -f "$file" ;;
  esac
}

# 実行ファイルを ~/.local/bin/<name> に置く
install_bin() {
  local src="$1" name="$2"
  mkdir -p "$BIN_DIR"
  cp "$src" "$BIN_DIR/$name"
  chmod 755 "$BIN_DIR/$name"
}

# ~/.local/bin/<cmd> が指定のバージョンなら 0 を返す
has_version() {
  local cmd="$1" version="$2" out
  # パイプで grep -q に渡すと、pipefail の下で書き手が SIGPIPE になり誤判定するため、一度受けてから比べる
  out="$("$BIN_DIR/$cmd" --version 2>/dev/null)" || return 1
  grep -qF "$version" <<<"$out"
}
