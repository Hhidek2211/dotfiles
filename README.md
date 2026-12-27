# dotfiles

エージェント設定と開発環境設定を GitHub で一元管理し、各環境へ同じ設定を届ける。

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

- 🔵 **エージェント設定**: すべての環境に届く
- 🟠 **開発環境設定**: Claude Cloud 以外に届く

## 管理している設定

### 🔵 エージェント設定

| 対象 | 内容 |
|---|---|
| `.claude/CLAUDE.md` | 毎回読まれる永続的な指示 |
| `skills/` | 必要なときに呼び出す知識とワークフロー |

### 🟠 開発環境設定

| 目的 | 設定 | 一緒に入るツール |
|---|---|---|
| シェル | `.aliases`（エイリアスと関数。`dcopen` を含む） | Starship |
| エディタ | `.config/nvim/`（LazyVim） | Neovim、ripgrep、fd、tree-sitter |
| Git / GitHub | `.gitconfig`、`.config/gh/config.yml` | lazygit |
| Claude Code CLI | `.claude/settings.json`、`.claude/statusline.sh` | – |

## 環境ごとの導入

### Mac / Linux

```bash
git clone https://github.com/Hhidek2211/dotfiles.git ~/Develop/dotfiles
cd ~/Develop/dotfiles
bash install.sh
```

`install.sh` は、設定を symlink で配置し、`.zshrc` / `.bashrc` に `.aliases` の読み込みと Starship の起動を追記したうえで、ツールを入れる。

> [!WARNING]
> `~/.gitconfig` など、配置先に同名のファイルがあると symlink に置き換わる。残したい内容は先に退避する。

| | Mac | Linux |
|---|---|---|
| ツールの入れ方 | Homebrew で最新版 | 公式バイナリを固定バージョンで `~/.local/bin` へ |
| 前提 | Homebrew（ない場合、ツールは入らない） | glibc の Linux（Ubuntu、Debian など）と、bash、curl、tar、gzip、ca-certificates |

Linux では root 権限は不要。ただし、Treesitter のパーサーのビルドに使う C コンパイラ（build-essential）だけは、root か sudo が使える場合に限り apt で入れる。使えない場合は警告を出して飛ばす。

### devcontainer

導入済みの Mac / Linux で、開発したいリポジトリに移動して実行する。

```bash
dcopen
```

devcontainer を起動し（起動済みならそのまま）、コンテナの作成時に GitHub からこの dotfiles を取得して `install.sh` を実行したうえで、コンテナ内の bash に入る。`dcopen nvim` のように引数を付けると、そのコマンドを実行する。

- ホストには devcontainer CLI と、ログイン済みの gh が必要。gh がログインしていないと、`dcopen` は起動せずに終わる
- コンテナ内の git と gh は、ホストの gh の認証情報を使う。プロジェクトの `devcontainer.json` に認証の設定は要らない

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

- 認証なしで clone するため、このリポジトリは public にしている。秘密情報や個人情報はコミットしない
- 末尾の `|| true` は、clone に失敗してもセッションを起動させるためのもの。スキルが見つからないときは、Setup script のログを確認する

## 更新を取り込む

GitHub の更新は、各環境へ自動では届かない。

| 環境 | 取り込み方 |
|---|---|
| Mac / Linux | dotfiles のディレクトリで `git pull` |
| devcontainer | コンテナ内の `~/dotfiles` で `git pull`、またはコンテナを削除して `dcopen` で作り直す |
| Claude Cloud | 新しいセッションを始める。環境のキャッシュが残っている間（目安は約 2 日）は、古い内容のことがある |

Mac / Linux と devcontainer では、次の変更を取り込んだときに `bash install.sh` も再実行する。それ以外は symlink 経由でそのまま反映される。

- スキルの追加・削除
- ツールの追加・バージョン変更
- `install.sh` 自体の変更

## 導入スクリプトの構成

| ファイル | 役割 |
|---|---|
| `install.sh` | Mac / Linux / devcontainer 共通の入口 |
| `install/cloud.sh` | Claude Cloud 用の入口 |
| `install/mac/Brewfile` | Mac で入れるツール（dotfiles が管理する設定に必要なものだけ） |
| `install/linux/versions.sh` | Linux で入れるツールの固定バージョン。上げるときはここを書き換える |
| `install/linux/packages/` | Linux のツールごとの導入スクリプト。同じバージョンが入っていれば取り直さない |

## 新規プロジェクトの作成

プロジェクトの雛形は GitHub のテンプレートリポジトリで管理している（ローカルは `~/Develop/Templete/` 配下）。

```bash
gh repo create <name> --private --template Hhidek2211/DevStarter --clone
```
