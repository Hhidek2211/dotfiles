# 画像生成の準備

キーの発行と登録は、ユーザー自身が行う。キーをチャットに貼らせない。Claudeは、キーの値を表示するコマンドを実行しない。

## 今の環境を見分ける

| 環境 | 見分け方 | 進む先 |
|---|---|---|
| Claude Cloud | 環境変数 `CLAUDE_CODE_REMOTE` が `true` | 「1. キーの発行」→「Claude Cloud」 |
| Mac | `uname -s` が `Darwin` | 「1. キーの発行」→「Mac」 |
| devcontainer | 上のどちらでもなく、`dcopen` で入ったコンテナ | 「devcontainer」 |

どれでもないLinuxでは、実行するシェルの環境変数 `GEMINI_API_KEY` にキーを入れれば動く。

## 1. キーの発行

Google AI Studioで行う。このモデルに無料枠はないため、課金の設定が必要になる。

1. [API Keys](https://aistudio.google.com/api-keys) を開き、「Create API key」でキーを作る。Mac用とCloud用は別のキーにする。片方だけを無効にでき、使用量も分けて見られる。
2. 同じ画面の「Billing Tier」列の「Set up billing」から課金を設定する。前払い（Prepay）になった場合は、先に残高を購入する（通常は最低5ドル）。
3. [Spend](https://aistudio.google.com/spend) の「Monthly spend cap」→「Edit spend cap」で、プロジェクトの月の上限を設定する。反映に10分ほど遅れるため、上限を少し超えることがある。

作った直後のキーは、有効になるまで1分ほどかかることがある。

## 2. キーの登録

### Mac

ユーザーが自分のターミナルで実行し、入力欄にキーを貼る。入力は画面に表示されず、確認のため2回求められる。

```bash
security add-generic-password -a "$USER" -s gemini-api-key -w
```

`-w` の後ろにキーを書かない。シェルの履歴に残る。

登録できたかは、値を表示せずに確かめられる。

```bash
security find-generic-password -s gemini-api-key >/dev/null 2>&1 && echo 登録済み
```

### devcontainer

コンテナ内での登録は要らない。Macで `dcopen` を実行すると、キーチェーンのキーが `GEMINI_API_KEY` として渡る。

1. Macにキーが未登録なら、上の「Mac」の手順で登録する。
2. コンテナのシェルを抜け、Macで `dcopen` を実行して入り直す。Claude Codeも、入り直したシェルで起動し直す。

`dcopen` を使わずに入ったシェル（VS Codeのターミナルなど）には、キーは渡らない。

コンテナ内に `python3` が必要。なければ、そのプロジェクトのイメージに追加する。

### Claude Cloud

1. [claude.ai/code](https://claude.ai/code) で、使っている環境の編集画面を開く。
2. 「Network secrets」→「Add secret」を選び、次を入力する。

   | 項目 | 値 |
   |---|---|
   | Secret type | Bearer（標準のまま） |
   | Allowed websites | `generativelanguage.googleapis.com` |
   | Header name | `x-goog-api-key` |
   | Prefix | 空にする（標準の `Bearer` を消す） |
   | Value | Cloud用のキー |

3. 「Add」で保存する。保存後は値を表示できない。
4. 元の依頼を再実行する。キーが届かなければ、新しいセッションで試す。

TeamとEnterpriseのプランでは、権限によって入力画面が異なる。その場合はHeaderに `x-goog-api-key` を、Tokenにキーを入れる。

キーは環境変数（Environment variables）に入れない。その環境を使う人とセッションから値が読めてしまう。

## キーの入れ替え

1. AI Studioで新しいキーを作る。
2. 登録を更新する。
   - Mac: `-U` を付けて上書きする。

     ```bash
     security add-generic-password -U -a "$USER" -s gemini-api-key -w
     ```

   - devcontainer: Macのキーを更新したあと、`dcopen` で入り直す。
   - Claude Cloud: 古いシークレットを削除し、新しいキーで追加し直す。同じ宛先のものが2つあると、片方しか送られない。
3. 画像を生成できることを確かめてから、古いキーを削除する。

## キーや課金が拒否されたとき（終了コード4）

表示されたHTTPステータスで切り分ける。

| 表示 | 主な原因 | 対応 |
|---|---|---|
| 401 | キーが無効、期限切れ。または発行直後 | 発行直後なら1分待って再実行する。続くなら登録し直す |
| 400（API key not valid） | キーの写し間違い、削除済みのキー | 登録し直す |
| 400 `failed_precondition` | 課金が無効 | 課金の設定を確かめる |
| 402 | 前払いの残高切れ | [Billing](https://aistudio.google.com/billing) で残高を追加する |
| 403 | Claude Cloudでキーが未登録。漏洩の報告によるキーの停止、権限やプロジェクトの制限 | Claude CloudならNetwork secretsの登録を確かめる。漏洩なら新しいキーに入れ替える。それ以外は、API Keysの画面でキーとプロジェクトの状態を確かめる |
| 429（limit: 0 ... Free Tier） | キーのプロジェクトで課金が有効になっていない | 待っても直らない。「1. キーの発行」の手順で、そのプロジェクトに課金を設定する |

Claude Cloudでは、Prefixに `Bearer` が残っていないか、宛先とヘッダー名が正しいか、一覧に「Not sent」と出ていないかも見る。

環境変数 `GEMINI_API_KEY` は、Macのキーチェーンより優先される。Macで登録し直しても直らないときは、古い値が環境変数に残っていないかを確かめる（値は表示しない）。

```bash
[ -n "$GEMINI_API_KEY" ] && echo 環境変数あり
```
