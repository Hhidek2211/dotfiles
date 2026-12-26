# CPU アーキテクチャを x86_64 か aarch64 に正規化して出力する
detect_arch() {
  case "$(uname -m)" in
    x86_64 | amd64) echo x86_64 ;;
    aarch64 | arm64) echo aarch64 ;;
    *)
      echo "error: 未対応のアーキテクチャです: $(uname -m)" >&2
      return 1
      ;;
  esac
}
