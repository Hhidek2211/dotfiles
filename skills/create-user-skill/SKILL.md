---
name: create-user-skill
description: 環境を跨いで使うユーザーレベルのスキルを新規作成・編集する時は必ずこのスキルを使う。~/.claude/skills/ に直接作るのではなく dotfiles リポジトリの skills/ に作成し、install.sh で symlink を張り直し、dotfiles をコミット・プッシュするところまで行う。「スキルを作って」「スキル化して」「この手順をスキルにしたい」と言われたら、プロジェクト固有だと明言されない限りこれを使う。
---

# ユーザーレベルスキルの作成・編集

## 1. 置き場所の判断

| 種別 | 置き場所 |
|---|---|
| 環境を跨いで使う（ユーザーレベル） | dotfiles の `skills/<name>/` ← このスキルの対象 |
| そのプロジェクト専用 | プロジェクトの `.claude/skills/<name>/` |

`~/.claude/skills/` に直接スキルを作らないこと。dotfiles に入らないため、環境を移ると消える。`~/.claude/skills/synced/` は claude.ai からの同期物なので手で触らない。

迷ったら「複数のプロジェクト・複数のマシンで使うか」を基準にする。使うなら dotfiles 側。

## 2. 新規作成の手順

1. dotfiles の場所を解決する。環境変数 `DOTFILES` があればそれを使い、無ければ `$HOME/Develop/dotfiles` を使う。
2. `$DOTFILES/skills/<kebab-case-name>/SKILL.md` を作成する。同期済みの `skill-creator` スキルが使える環境ならそれを併用してよい（インタビュー形式での作成、`quick_validate.py` によるバリデーションを提供している）。
3. 下記「3. 書き方の規約」に沿って `SKILL.md` を書く。
4. `bash "$DOTFILES/install.sh"` を実行して symlink を張る（ローカルへの反映）。
5. `~/.claude/skills/<name>` が dotfiles の実体を指す symlink になっていることを確認する。
6. dotfiles リポジトリで変更を `git add` → コミット → プッシュする。コミットメッセージは日本語 + `feat:` / `fix:` の prefix（既存の履歴の慣習に合わせる）。
7. 新しく作ったスキルは新しいセッションでないと認識されない旨をユーザーに伝える。

## 3. 書き方の規約

構成: `SKILL.md` が必須。補助ファイル（`scripts/` 決定的な処理の実行コード、`references/` 必要な時だけ読むドキュメント、`assets/` 出力に使うテンプレやフォント）は必要になった時だけ足す。事前に雛形として作らない。

frontmatter テンプレ:

```markdown
---
name: skill-name
description: いつこのスキルを使うかが分かる一文。エージェントはこの description だけを見て起動を判断するため、トリガー条件をここに全部書く。
---

# Skill Name

（手順本文）
```

移植性のための約束事（他のエージェント・他のマシンでもそのまま使えるようにする）:

- 本文に `~/.claude/...` のような Claude Code 固有のパスを埋め込まない。
- ツール名（`Bash`, `Edit` 等）に依存した指示を避け、「〜を実行する」という行為レベルで書く。
- マシン固有の絶対パスを書かない。`$HOME` や環境変数を使う。
- 補助ファイルは `SKILL.md` からの相対パスで参照する。
- dotfiles は public リポジトリなので、秘密情報や個人情報を書かない。

## 4. 既存スキルの編集

dotfiles 側の実体を編集すれば symlink 経由で即座にローカルへ反映される（`install.sh` の再実行は不要）。ただしコミット・プッシュは必要。新規追加・削除の時だけ `install.sh` の再実行が要る。
