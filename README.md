# dotfiles

エージェント設定と開発環境設定を GitHub で一元管理し、各環境へ同じ設定を届ける。

## 管理している設定

### 🔵 エージェント設定

すべての環境に届く。

| 目的 | 対象 | 内容 |
|---|---|---|
| 進め方の共通ルール | `.claude/CLAUDE.md` | 毎回読まれる永続的な指示 |
| 作業ごとの手順 | `skills/` | 必要なときに呼び出す知識とワークフロー |

### 🟠 開発環境設定

Claude Cloud 以外の環境に届く。

| 目的 | 対象 | 内容 |
|---|---|---|
| シェル | `.aliases` | エイリアスと関数（`dcopen` を含む） |
| | Starship | プロンプトの表示 |
| エディタ | Neovim | エディタ本体 |
| | `.config/nvim/` | Neovim の設定（LazyVim） |
| | ripgrep、fd | 文字列とファイルの検索 |
| | tree-sitter | 構文解析用パーサーのビルド |
| Git / GitHub | `.gitconfig` | Git のユーザー設定 |
| | `.config/gh/config.yml` | GitHub CLI の設定 |
| | lazygit | Git の操作画面 |
| Claude Code CLI | `.claude/settings.json` | Claude Code 本体の設定 |
| | `.claude/statusline.sh` | ステータスラインの表示内容 |

## 設定が届く流れ

```mermaid
flowchart LR
    repo["GitHub（dotfiles）"]:::repo
    i1(["install.sh"]):::means
    i2(["install.sh"]):::means
    setup(["Setup script"]):::means
    dcopen(["dcopen"]):::means
    mac["Mac"]:::env
    linux["Linux"]:::env
    cloud["Claude Cloud"]:::env
    dc["devcontainer"]:::env

    %% エージェント設定（青）: 0〜8 本目
    repo --- i1 --> mac --- dcopen
    repo --- i2 --> linux --- dcopen
    dcopen --> dc
    repo --- setup --> cloud

    %% 開発環境設定（オレンジ）: 9〜15 本目
    repo --- i1 --> mac --- dcopen
    repo --- i2 --> linux --- dcopen
    dcopen --> dc

    linkStyle 0,1,2,3,4,5,6,7,8 stroke:#2563eb,stroke-width:4px
    linkStyle 9,10,11,12,13,14,15 stroke:#ea7a0c,stroke-width:4px

    classDef repo fill:#1f2933,stroke:#9aa5b1,color:#ffffff
    classDef means fill:#e4e7eb,stroke:#7b8794,color:#1f2933
    classDef env fill:#d1fae5,stroke:#059669,color:#064e3b
```

## 導入する

### Mac / Linux

```bash
git clone https://github.com/Hhidek2211/dotfiles.git ~/Develop/dotfiles
cd ~/Develop/dotfiles
bash install.sh
```

`install.sh` は、設定を symlink で配置し、`.zshrc` / `.bashrc` に `.aliases` の読み込みと Starship の起動を追記したうえで、ツールを入れる。ツールは、Mac では Homebrew の最新版、Linux では固定バージョンになる。

> [!WARNING]
> `~/.gitconfig` など、配置先に同名のファイルがあると symlink に置き換わる。残したい内容は先に退避する。

### devcontainer

前提として、ホストの Mac / Linux に次のものが必要。

- 導入済みの dotfiles（`dcopen` を使うため）
- devcontainer CLI
- ログイン済みの gh（コンテナ内の git と gh が、この認証情報を使う）

開発したいリポジトリに移動して実行する。

```bash
dcopen
```

devcontainer を起動し（起動済みならそのまま）、コンテナの作成時に GitHub からこの dotfiles を取得して `install.sh` を実行したうえで、コンテナ内の bash に入る。`dcopen nvim` のように引数を付けると、そのコマンドを実行する。

コンテナで使う場合の注意点:

- コンテナのイメージは glibc の Linux（Ubuntu、Debian など）にする。Alpine は対象外
- イメージに git、bash、curl、tar、gzip、ca-certificates が入っている必要がある
- root も sudo も使えないコンテナでは、C コンパイラ（build-essential）が入らない。その場合、Neovim の構文解析用パーサーをビルドできない
- プロジェクトの `devcontainer.json` に、GitHub の認証の設定は要らない

<details>
<summary>認証情報の渡し方</summary>

`gh auth token` で取ったトークンを `GH_TOKEN` として、git の https 認証を gh に任せる設定（`GIT_CONFIG_*`）と一緒に、`up` と `exec` の `--remote-env` で渡す。

トークンはコンテナのメタデータやファイルには残らない。`dcopen` で入ったシェルと、そこから起動したプロセスの環境変数にだけある。

</details>

### Claude Cloud

クラウド環境の「Setup script」に次を貼る。エージェント設定だけが `~/.claude/` に symlink される。

```bash
#!/bin/bash
git clone --depth 1 https://github.com/Hhidek2211/dotfiles.git "$HOME/dotfiles" && bash "$HOME/dotfiles/install/cloud.sh" || true
```

## 更新を取り込む

GitHub の更新は、各環境へ自動では届かない。

### Mac / Linux

```bash
cd ~/Develop/dotfiles
git pull
bash install.sh
```

既存の設定ファイルの変更は、`git pull` だけで反映される。`install.sh` が必要なのは、スキルの追加・削除や、ツールの追加・バージョン変更があったとき。

### devcontainer

コンテナ内で実行する。

```bash
cd ~/dotfiles
git pull
bash install.sh
```

コンテナを削除して `dcopen` で作り直しても、最新の内容になる。起動済みのコンテナに `dcopen` で入り直すだけでは更新されない。

### Claude Cloud

新しいセッションを始める。環境のキャッシュが残っている間（目安は約 2 日）は、古い内容のことがある。
