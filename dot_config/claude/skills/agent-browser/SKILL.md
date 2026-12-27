---
name: agent-browser
description: |
  agent-browser（ブラウザ操作の CLI）でページを開く・操作する・撮影する・内容を取り出す。
  使い方は CLI から版に合ったものを読み、呼び出しはサンドボックスの除外に当たる形に揃える。
  Triggers: 「agent-browser で」「ブラウザで開いて」「スクリーンショットを撮って」「画面を確かめて」、
  または Web ページや HTML ファイルをブラウザで動かして確かめる作業。
---

# agent-browser

## 最初に

使い方はここに書かない。インストール済みの版に合った手引きを CLI から読む。

```bash
agent-browser skills get core
```

## 呼び方

`agent-browser *` は sandbox の `excludedCommands` に入っていて、サンドボックスの外で動く（中ではソケットを作れず起動しない）。除外はコマンドの文字列で照合されるので、次の形を守る。

- 名前で呼ぶ。フルパスや変数（`AB=…; $AB …`）にしない
- `--session` などのオプションはサブコマンドの後ろに書く（`agent-browser open <url> --session <name>`）。前に書くと許可の設定に一致せず、毎回確認が出る。手引きの例は前に書いているので、読み替える
- 1 回の Bash では agent-browser だけを実行する。続けるときは `agent-browser … && agent-browser …`
- パイプ・リダイレクト・`$(…)`・`cd`・変数の代入を付けない
- 手引きがパイプやヒアドキュメントで渡している `eval --stdin` は、`agent-browser eval -b <base64>` にする
- ファイルに出すときは `agent-browser screenshot <path>` のように引数で渡す。同じ名前のファイルは確認なしで上書きされるので、新しい名前にする。出力の加工は、結果を受け取ってから別の Bash で行う
- `command not found` なら、セッションの PATH が mise で入れる前のまま。フルパスで代用せず、ユーザーに再起動を頼む
- `dangerouslyDisableSandbox` で実行し直さない。サンドボックス内で失敗したら、まず呼び方が上の形かを見直す

## ブラウザが見つからないとき

macOS では入っている Chrome が使われる。見つからないというエラーになったら、ユーザーに `agent-browser install`（Linux は `agent-browser install --with-deps`）の実行を頼む。

## ユーザーに確かめること

手動の権限モードで確認なしに動くのは、開く・読む・撮るといった閲覧の操作だけ。次のものは、確認が出たら理由を伝えて判断を待つ。

- `--profile` や `--auto-connect` などで普段の Chrome のプロファイルやログイン状態を使うとき
- `upload` で手元のファイルをサイトに送るとき
- `eval` や `batch` を使うとき
- `file://` で手元のファイルを開くとき。`Read` の拒否設定が効かないため。確認を減らしたいときは、開発サーバーなどの `http://localhost` で開く
