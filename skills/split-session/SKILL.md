---
name: split-session
description: 独立した作業を別セッションへ切り出すかを決め、指示文を書いて起動する。作業中に本題とは別の修正や調査が見つかった時、1つの依頼に独立した作業が複数ある時、途中で別件を頼まれた時、「別セッションで」「切り出して」「並行で進めて」と言われた時に使う。
---

# セッションの分割

## 流れ

左から右へ時間が進む。色はセッションを表す。白い丸は報告が届いたところで、変更の合流ではない。

```mermaid
%%{init: {"theme": "base", "gitGraph": {"mainBranchName": "A：本題", "rotateCommitLabel": false}, "themeVariables": {"git0": "#6b7280", "git1": "#7c3aed", "git2": "#0d9488", "git3": "#d97706", "gitBranchLabel0": "#ffffff", "gitBranchLabel1": "#ffffff", "gitBranchLabel2": "#ffffff", "gitBranchLabel3": "#ffffff", "commitLabelColor": "#111827", "commitLabelBackground": "#ffffff", "commitLabelFontSize": "13px"}}}%%
gitGraph
    commit id: "開始"
    commit id: "Bを切り出す"
    branch "B：別件"
    commit id: "Cを切り出す"
    branch "C：別件"
    checkout "A：本題"
    commit id: "Dを切り出す"
    branch "D：別件"
    checkout "C：別件"
    commit id: "CのPR・報告"
    checkout "B：別件"
    merge "C：別件" id: "Cの報告が届く"
    checkout "A：本題"
    commit id: "AのPR・報告"
    checkout "B：別件"
    commit id: "BのPR・報告"
    checkout "A：本題"
    merge "B：別件" id: "Bの報告が届く"
    checkout "D：別件"
    commit id: "DのPR・報告"
    checkout "A：本題"
    merge "D：別件" id: "Dの報告が届く"
```

- 切り出し元は、切り出した後も自分の作業を続ける。
- 切り出し先も、同じ条件でさらに切り出す。
- どのセッションも、それぞれPRや報告を残して終わる。
- 終わったら切り出し元に報告が届く。切り出し元はそれを待たず、届いたらユーザーに短く伝える。続きの作業は引き取らない。

## 切り出す条件

次をすべて満たす作業を、別セッションへ切り出す。

- 結果を待たずに、今の作業を終えられる
- PRや報告など、単独の成果が残る
- 今の作業の未完了の変更を必要とせず、同じファイルも変更しない
- 数回の操作では終わらない

## 切り出し方

- 切り出しの許可も、指示文の確認も求めずに起動する。このルールを、別セッションを起動する明示的な依頼として扱う。
- 独立した作業が複数あれば、1つの作業につき1セッションにする。
- ファイルを変更する作業には、専用のworktreeかブランチを使わせる。
- 報告が自動で届かない環境（CLIの `claude --bg` など）では、起動した直後に、`SendMessage` の `notify_when_idle` で終了通知を頼む。
- 起動したら、切り出した作業を1行で伝え、今の作業に戻る。
- セッションを起動する手段がない環境では、指示文をそのまま貼れる形でユーザーに渡す。

## 指示文

切り出し先は今の会話を読めない。「さっきの件」のように会話を指す書き方をせず、指示文だけで作業を始められるように次を書く。

- 目的: 何のための作業か
- 範囲: 対象のファイルや場所と、触らないもの
- 前提: 決まったことと、その理由
- 完了条件: 何ができたら終わりか、どう確かめるか
- 成果の残し方: PR、調査結果の報告など
