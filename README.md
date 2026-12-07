# ReadTyping

**興味のある記事を読む時間を、タイピング練習にも活かすWebアプリです。**

記事URLまたはテキストを入力すると、本文をタイピング教材にして練習できます。練習結果を記録し、スコアや履歴から成長を振り返れます。

公開URL: [read-typing.com](https://read-typing.com)

開発体制：個人開発

## アプリ画面

### タイピング練習画面

![タイピング練習画面](docs/images/typing-practice.png)

### 練習結果画面

![練習結果画面](docs/images/typing-result.png)

## 1. サービスの背景

プログラミング学習中、タイピングの遅さやミスがコードを書く速さに影響していると感じました。一方、既存の練習文では興味が続きにくく、練習を継続できませんでした。

そこで、普段読んでいる技術記事や英語記事を練習に使い、「読む時間を学習とタイピング練習の両方に活かす」ことを目指しました。

企画時点で想定したユーザーは、用意された練習文では続きにくく、関心のある記事を使って実践的に練習したい人です。企画の課題整理や検討過程は [docs/planning.md](docs/planning.md) にまとめています。

## 2. 主な機能

### ゲスト（ログイン不要）

| 機能 | 内容 |
| --- | --- |
| 記事の取り込み | URLから記事本文を取得するか、テキストを直接入力 |
| タイピング練習 | 文字ごとの入力判定、日本語IMEの変換確定への対応、記号スキップ、進捗表示、画面キーボード |
| 結果表示 | CPM、正答率、ミス数、経過時間、ランク、ミス位置のヒートマップ |
| 結果の引き継ぎ | 練習結果をセッションに一時保持し、登録またはログイン後にアカウントへ保存 |

### ログインユーザー

| 機能 | 内容 |
| --- | --- |
| アカウント | メールアドレス、GitHub、Googleで登録・ログイン |
| 記事管理 | 記事の保存・編集・削除、お気に入り、カテゴリ・タグ、検索・絞り込み・並び替え |
| 履歴・継続支援 | 練習履歴、推移グラフ、継続マップ、実績バッジ |

## 3. 使い方の流れ

```text
記事URLまたは本文を入力
        ↓
本文を確認して練習を開始
        ↓
文章を読みながらタイピング
        ↓
結果を確認
        ↓
ログイン後は結果を履歴に保存
```

## 4. 技術スタック

| 分類 | 技術 | 用途 |
| --- | --- | --- |
| バックエンド | Ruby 3.3.14 / Ruby on Rails 8.1.3 / Kaminari | アプリケーション、ページネーション |
| データベース | PostgreSQL 16 | 記事、ユーザー、練習結果・履歴の管理 |
| 画面・JavaScript | ERB、Hotwire（Turbo / Stimulus）、Importmap、Tailwind CSS 4 | 画面表示、画面遷移、タイピング操作UI |
| 認証・認可 | Devise、OmniAuth（GitHub / Google）、omniauth-rails_csrf_protection、Pundit | アカウント認証、OAuth、アクセス制御 |
| 記事取得・解析 | Nokogiri、SSRF Filter | HTML解析、URL取得時のSSRF対策 |
| セキュリティ | Rack Attack、Brakeman | レート制限、静的セキュリティ解析 |
| テスト・開発 | RSpec、RuboCop、Docker Compose | 自動テスト、コードチェック、開発環境 |
| CI・依存関係管理 | GitHub Actions、Dependabot | CI実行、依存パッケージの更新監視 |
| デプロイ・運用 | Railway、Sentry、Resend | アプリのデプロイ、エラー監視、メール配信 |

### 技術選定の理由

- **Rails / Hotwire**：記事管理、認証、履歴をRailsにまとめ、タイピング中の入力判定や進捗表示はStimulusで実装しました。画面操作に必要なJavaScriptだけを加える構成にし、別のフロントエンドアプリを保守する負担を避けています。
- **PostgreSQL**：ユーザー、記事、タグ、練習結果の関連データを管理します。モデルのバリデーションに加えてDB制約も設け、アプリ経由でない書き込みも含めてデータの整合性を保てるようにしました。
- **SSRF Filter / Nokogiri**：ユーザーが指定する任意のURLを安全に取得し、異なるサイトのHTML構造を解析するために選びました。接続先の制限とHTML解析を専用ライブラリに分けています。

## 5. 設計・実装で工夫した点

### 記事取得処理を段階ごとに分割

記事ごとにHTML構造が異なるため、取得・抽出・前処理を分けています。

```text
ArticleContentFetcher
  └─ ArticleHtmlFetcher → ArticleBodyExtractor → TypingTextPreprocessor
```

`ArticleContentFetcher` が各Serviceを順に呼び出し、途中で失敗した場合は後続の処理を行わずエラーを返します。

- `ArticleHtmlFetcher` はHTTP/HTTPS URLを検証してHTMLを取得します。
- `ArticleBodyExtractor` は `article`、`main`、`body` を順に試す汎用抽出を採用し、サイトごとの個別対応を抑えています。抽出できない場合に備え、本文の直接入力にも対応しています。
- `TypingTextPreprocessor` は空白や改行を整え、制御文字・ゼロ幅文字・絵文字を除去し、練習に使う本文の長さを整えます。

各Serviceと処理のつなぎ込みをRSpecでテストし、失敗時に後続処理を止めることも確認しています。

### 外部URLを複数の段階で制限

ユーザーが入力したURLをサーバーから取得するため、SSRF Filterによる接続先の制限に加え、URL形式、タイムアウト、リダイレクト数、本文サイズを制限しています。Rack Attackによるレート制限、Brakemanによる静的解析、Content Security Policyも組み合わせています。

### IMEの変換中と確定後を分けて入力判定

日本語IMEの変換中に発生するキー入力では誤判定しないよう、`compositionstart` / `compositionupdate` / `compositionend` を扱います。変換中の文字列を画面上部に表示し、確定した文字列を本文と照合します。記号はスキップモードで読み飛ばせるようにしています。

任意の文章に含まれる漢字の読みを自動推定する機能はありません。例えば「日」の読みを文脈から決めるには文章ごとの読み判定が必要なため、今回は実装を見送りました。日本語の練習では、利用者が日本語IMEで読みを入力・変換して確定します。

入力の正誤は本文の文字と変換確定後の文字を完全一致で照合します。大文字・小文字、全角・半角、類似記号の置き換えは行いません。

### 結果の異常値をモデルとDBで制限

練習結果のWPMは400、CPMは2,000を上限として、モデルのバリデーションとPostgreSQLのCHECK制約の両方で検証します。WPMはCPMを5で割った目安として算出するため、2つの上限を揃えています。想定外の値が履歴・集計に混ざらないよう、人間の入力速度を大きく上回る値も許容する余裕のある境界にしています。

## 6. 設計資料

- [画面遷移図（現行実装）](docs/flow.md)

### ER図

```mermaid
erDiagram
    USERS {
        bigint id PK
        string email UK "NOT NULL"
        string encrypted_password "NOT NULL"
        string provider "NULL可"
        string uid "NULL可"
        string confirmation_token UK "NULL可"
        datetime confirmation_sent_at "NULL可"
        datetime confirmed_at "NULL可"
        string unconfirmed_email "NULL可"
        string reset_password_token UK "NULL可"
        datetime reset_password_sent_at "NULL可"
        datetime remember_created_at "NULL可"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    ARTICLES {
        bigint id PK
        bigint user_id FK "NULL可"
        string title "NULL可"
        string url "NULL可"
        text body "NOT NULL"
        string source_type "NOT NULL, default url"
        string category "NULL可"
        datetime expires_at "NULL可"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    TAGS {
        bigint id PK
        string name UK "NOT NULL"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    ARTICLE_TAGS {
        bigint id PK
        bigint article_id FK "NOT NULL"
        bigint tag_id FK "NOT NULL"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    FAVORITES {
        bigint id PK
        bigint user_id FK "NOT NULL"
        bigint article_id FK "NOT NULL"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    TYPING_RESULTS {
        bigint id PK
        bigint user_id FK "NOT NULL"
        bigint article_id FK "NULL可"
        string article_title "NULL可"
        text article_text "NOT NULL"
        integer correct_count "NULL可"
        integer miss_count "NOT NULL"
        integer elapsed_time "NOT NULL"
        float accuracy "NOT NULL"
        float cpm "NOT NULL"
        float wpm "NOT NULL"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    USER_ACHIEVEMENTS {
        bigint id PK
        bigint user_id FK "NOT NULL"
        string achievement_key "NOT NULL"
        datetime achieved_at "NOT NULL"
        datetime notified_at "NULL可"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    USERS o|--o{ ARTICLES : "user_id (NULL可)"
    ARTICLES ||--o{ ARTICLE_TAGS : "article_id"
    TAGS ||--o{ ARTICLE_TAGS : "tag_id"
    USERS ||--o{ FAVORITES : "user_id"
    ARTICLES ||--o{ FAVORITES : "article_id"
    USERS ||--o{ TYPING_RESULTS : "user_id"
    ARTICLES o|--o{ TYPING_RESULTS : "article_id (NULL可)"
    USERS ||--o{ USER_ACHIEVEMENTS : "user_id"
```

カラムの制約やDB設計の補足は[ER図の詳細](docs/erd.md)を参照してください。

### 主なテーブル

| テーブル | 役割 |
| --- | --- |
| `users` | メールアドレス・OAuth情報を持つユーザー |
| `articles` | 練習に使う記事本文。所有者、カテゴリ、URLまたはテキスト入力の区別、ゲスト記事の有効期限を管理 |
| `typing_results` | ユーザーごとのCPM、WPM、正答率、ミス数などの練習結果 |
| `tags` / `article_tags` | 記事に付けるタグと、記事との関連 |
| `favorites` | ユーザーがお気に入りにした記事 |
| `user_achievements` | ユーザーが獲得した実績バッジ |

## 7. 開発環境のセットアップ

### 必要なもの

- Docker / Docker Compose

### 起動手順

リポジトリのルートで、次のコマンドを実行します。

```bash
git clone https://github.com/umizu-commits/read-typing.git
cd read-typing

# データベースを起動
docker compose up -d db

# Webイメージをビルド
docker compose build web

# PostgreSQLの起動完了を待ってからDBを準備
docker compose run --rm web bash -c 'until pg_isready -h db -U postgres; do sleep 1; done; bin/rails db:prepare'

# アプリを起動（このターミナルにログが表示されます）
docker compose up web
```

ブラウザで [http://localhost:3000](http://localhost:3000) を開くとアプリを確認できます。

基本的な画面・タイピング機能の確認には、外部サービスの認証情報は不要です。GitHubまたはGoogleログインをローカルで試す場合は、プロジェクト直下に `.env` を作成し、必要な値を設定してください。

```dotenv
GITHUB_CLIENT_ID=
GITHUB_CLIENT_SECRET=
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
```

メールアドレスで登録した場合、確認メールは [http://localhost:3000/letter_opener](http://localhost:3000/letter_opener) で確認できます。

## 8. テスト・品質チェック

機能や改善点を[GitHub Issues](https://github.com/umizu-commits/read-typing/issues)で整理し、変更を[Pull Requests](https://github.com/umizu-commits/read-typing/pulls)単位で記録しています。GitHub ActionsはPull Requestと`main`へのpushで実行され、RSpec、RuboCop、Brakeman、Importmapの依存関係監査を行います。テストジョブではRSpecの実行前にTailwind CSSのビルドとテスト用DBの準備も行います。

ローカルでチェックを実行する場合は、セットアップ後に次を使います。

```bash
# テスト
docker compose run --rm web bundle exec rspec

# コードスタイル
docker compose run --rm web bin/rubocop

# セキュリティ静的解析
docker compose run --rm web bin/brakeman --no-pager

# JavaScript依存関係の監査
docker compose run --rm web bin/importmap audit
```

RSpecは主に次の観点を扱います。

- **モデル**：バリデーション、関連、制約
- **リクエスト**：記事の作成・更新・削除、ログイン要否、他ユーザーのデータへのアクセス制御、練習結果の保存
- **フォーム・Service**：URL取得、本文抽出・前処理、入力値の検証、処理失敗時の応答
- **その他のService**：練習履歴の集計、実績付与など


## 9. 今後の展望

- 記事のおすすめ機能（まず多くのユーザーが練習している記事を紹介し、次の記事選びを支援）
- 練習結果の分析（ミス傾向の可視化、利用データに基づくスコア算出方法・ランク基準の見直し）
- 匿名記事の有効期限切れデータを削除するタスクの定期実行
- SimpleCovを導入したテストカバレッジの可視化
- 日本語本文の自動読み判定や、表記ゆれを含む入力判定の検討
- URLから記事本文を抽出した際の精度向上

## 10. 企画・設計ドキュメント

サービスの着想から課題整理、想定ユーザー、技術選定の検討過程は[企画・課題整理・技術選定の背景](docs/planning.md)にまとめています。
