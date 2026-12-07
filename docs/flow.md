# 画面遷移図

ログイン前後の利用可能な機能と、練習結果の保存経路を示しています。

```mermaid
flowchart TD
    HOME[トップ / 練習内容の入力]
    TERMS[利用規約]
    PRIVACY[プライバシーポリシー]
    HELP[ヘルプ]

    HOME --> URL[記事URLを入力]
    HOME --> TEXT[テキストを入力]
    HOME --> TERMS
    HOME --> PRIVACY
    HOME --> HELP

    URL -->|取得して練習| FETCH[URLから記事を取得]
    FETCH --> PRACTICE[タイピング練習]
    URL -->|保存せずに開始| FETCH_TEMP[本文を取得・一時利用]
    FETCH_TEMP --> PRACTICE
    TEXT -->|練習を開始| PRACTICE
    URL -->|ログイン時：保存のみ| LIBRARY
    TEXT -->|ログイン時：保存のみ| LIBRARY

    PRACTICE -->|完了または途中終了| RESULT[練習結果]
    RESULT -->|同じ文章で再練習| PRACTICE
    RESULT -->|別の文章で練習| HOME
    RESULT -->|ゲスト：結果を保存したい| SIGNIN
    RESULT -->|ゲスト：アカウントを作成| SIGNUP

    subgraph AUTH[認証]
        SIGNIN[ログイン]
        SIGNUP[新規登録]
        OAUTH[GitHub / Google認証]
        CONFIRM[メールアドレス確認]
        PWREQUEST[パスワード再設定の申請]
        PWEDIT[新しいパスワードの設定]
        SIGNIN --> SIGNUP
        SIGNUP -->|メール登録| CONFIRM
        SIGNUP -->|OAuth登録| OAUTH
        SIGNIN -->|GitHub / Google| OAUTH
        SIGNIN --> PWREQUEST
        PWREQUEST -->|メール内リンク| PWEDIT
        PWEDIT --> SIGNIN
        CONFIRM -->|確認後| HOME
        OAUTH -->|認証成功| HOME
        SIGNIN -->|認証成功| HOME
    end

    RESULT -.->|ゲスト結果はセッションに保持| PENDING[(一時保持中の練習結果)]
    PENDING -.->|登録・ログイン後に保存| HISTORY

    subgraph MEMBER[ログイン時に利用できる画面・操作]
        LIBRARY[保存記事一覧]
        DETAIL[保存記事詳細]
        EDIT[保存記事の編集]
        HISTORY[履歴 / 成長サマリー・一覧]
        HISTORY_DETAIL[履歴詳細]
        ACCOUNT[退会確認]
        LOGOUT[ログアウト]

        LIBRARY --> DETAIL
        DETAIL -->|練習を開始| PRACTICE
        DETAIL --> EDIT
        EDIT --> LIBRARY
        LIBRARY -->|検索・カテゴリ・タグ・お気に入りで絞り込み| LIBRARY
        HISTORY --> HISTORY_DETAIL
        HISTORY_DETAIL -->|記事が紐づく記録| DETAIL
        HISTORY_DETAIL -->|再練習| PRACTICE
        HOME -->|保存記事メニュー| LIBRARY
        HOME -->|履歴メニュー| HISTORY
        HOME -->|退会メニュー| ACCOUNT
        ACCOUNT -->|退会| HOME
        HOME -->|ログアウト| LOGOUT
        LOGOUT --> HOME
    end

    RESULT -->|ログイン済み：結果を保存| HISTORY
    HISTORY -->|ログアウト| HOME
```

## 補足

- ゲストも記事URLまたはテキストから練習を開始できます。記事の保存一覧、記事管理、履歴・成長サマリーの利用にはログインが必要です。
- ゲストの練習結果はログイン前にセッションへ一時保持され、登録・ログイン後にアカウントへ保存されます。
- URL取得・本文入力から練習へ進む際には、記事データが練習対象として作成される経路があります。ゲストには保存記事一覧や記事管理機能を提供していません。
- メール登録では確認メールを経由します。GitHub・Google登録はOAuth認証を経由します。
- ヘルプ、利用規約、プライバシーポリシーは独立した画面として示し、すべての遷移元は図を簡潔にするため省略しています。
- ログアウト後はトップへ戻ります。認証が必要な画面へ未ログインでアクセスした場合はログイン画面へ誘導されます。
