---
name: create-user-skill
description: 環境を跨いで使うユーザーレベルのスキルを作成・編集・削除する時は必ずこのスキルを使う。~/.claude/skills/ に直接作らず dotfiles リポジトリの skills/ に置き、変更をコミット・プッシュする。「スキルを作って」「スキル化して」「この手順をスキルにしたい」と言われたら、プロジェクト固有だと明言されない限りこれを使う。
---

# ユーザーレベルスキルの置き場所とプッシュ

## 置き場所

| 種別 | 置き場所 |
|---|---|
| 環境を跨いで使う（ユーザーレベル） | dotfiles の `skills/<name>/` ← このスキルの対象 |
| そのプロジェクト専用 | プロジェクトの `.claude/skills/<name>/` |

- dotfiles の場所は、環境変数 `DOTFILES` があればそれを使い、無ければ `$HOME/Develop/dotfiles` を使う。
- `~/.claude/skills/` に直接スキルを作らない。dotfiles に入らないため、環境を移ると消える。
- スキルを追加・削除したら `bash "$DOTFILES/install.sh"` を実行して symlink を張り直す。

## プッシュ

- 作成・編集・削除した変更は、dotfiles でコミットしてプッシュする。
- dotfiles は public リポジトリなので、秘密情報や個人情報を書かない。
