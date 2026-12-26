# dotfiles

## セットアップ

```bash
git clone https://github.com/Hhidek2211/dotfiles.git ~/Develop/dotfiles
cd ~/Develop/dotfiles
bash install.sh
```

## 管理ファイル一覧

| ファイル | 説明 |
|---|---|
| `.gitconfig` | Git ユーザー設定 |
| `.aliases` | シェルエイリアスと関数（devcontainer を開く `dcopen` を含む） |
| `.config/gh/config.yml` | GitHub CLI 設定 |
| `.config/nvim/` | Neovim 設定（LazyVim。`~/.config/nvim` へ symlink） |
| `.claude/CLAUDE.md` | Claude Code グローバル設定 |
| `.claude/settings.json` | Claude Code 設定（statusLine） |
| `.claude/statusline.sh` | Claude Code のステータスライン |
| `skills/` | エージェント共通スキル（`~/.claude/skills/` へ symlink） |
| `install/mac/Brewfile` | Mac で入れるツール（dotfiles が管理する設定に必要なものだけ） |
| `install/cloud.sh` | クラウドの Claude 環境で使う symlink スクリプト（CLAUDE.md とスキルだけ） |
| `install/linux/` | Linux で入れるツール（`versions.sh` に固定バージョン、`packages/` にツールごとの導入スクリプト） |

`install.sh` は symlink を張り、`.zshrc` / `.bashrc` に `.aliases` の読み込みと Starship の起動を追記したうえで、OS ごとにツールを入れる（Mac は `brew bundle` で最新、Linux は公式バイナリを固定バージョンで `~/.local/bin` へ）。

## Linux（コンテナ）で使う場合

- 前提: glibc の Linux（Ubuntu、Debian など）で、bash、curl、tar、gzip、ca-certificates が入っていること
- root 権限は不要。ただし Treesitter のパーサーのビルドに使う C コンパイラ（build-essential）だけは、sudo が使える場合に限り apt で入れる。使えない場合は警告を出して飛ばす
- ツールのバージョンを上げるときは `install/linux/versions.sh` を書き換えて `bash install.sh` を再実行する。入っているバージョンと同じなら取り直さない

スキルを追加・削除したら `bash install.sh` を再実行して symlink を張り直す。

## クラウドの Claude で使う場合

クラウド環境の「Setup script」に次を貼る。`.claude/CLAUDE.md` と `skills/` の各スキルが `~/.claude/` に symlink される。

```bash
#!/bin/bash
git clone --depth 1 https://github.com/Hhidek2211/dotfiles.git "$HOME/dotfiles" && bash "$HOME/dotfiles/install/cloud.sh" || true
```

- 認証なしで clone するため、このリポジトリは public にしている。秘密情報や個人情報はコミットしない
- 末尾の `|| true` は、clone に失敗してもセッションを起動させるためのもの。スキルが見つからないときは、セットアップスクリプトのログを確認する

## devcontainer で開発する

`dcopen` は、リポジトリの devcontainer を起動し（起動済みならそのまま）、この dotfiles を入れたうえでコンテナ内の bash に入る。`dcopen nvim` のように引数を付けると、そのコマンドを実行する。

コンテナ内の git と gh には、ホストの gh の認証情報を持ち込む。`dcopen` は、`gh auth token` で取ったトークンを `GH_TOKEN` として、git の https 認証を gh に任せる設定（`GIT_CONFIG_*`）と一緒に、`up` と `exec` の `--remote-env` で渡す。プロジェクトの devcontainer.json に認証の設定は要らない。

- ホストの gh がログインしていないと、`dcopen` は起動せずに終わる
- トークンはコンテナのメタデータやファイルには残らない。`dcopen` で入ったシェルと、そこから起動したプロセスの環境変数にだけある

## 新規プロジェクトの作成

プロジェクトの雛形は GitHub のテンプレートリポジトリで管理している（ローカルは `~/Develop/Templete/` 配下）。

```bash
gh repo create <name> --private --template Hhidek2211/DevStarter --clone
```
