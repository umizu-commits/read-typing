# ER図

この図は `db/schema.rb`（2026-12-07時点）をもとに作成しています。DB上のテーブル、カラム、外部キーを示します。`NULL可`は値を省略できるカラムです。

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

## 補足

- `article_tags`は`articles`と`tags`を結ぶ中間テーブルです。同じ記事・タグの組み合わせは重複登録できません。
- `favorites`はユーザーと記事を結び、同じユーザーが同じ記事を重複してお気に入り登録できない制約があります。
- `user_achievements`はユーザーと実績を結び、同じ実績の重複登録を防ぐ制約があります。
- `articles.user_id`がNULLのレコードはユーザーに紐づかない記事です。`expires_at`はNULLを許容します。
- `typing_results.article_id`がNULLでもタイピング結果を保存できます。`typing_results.article_text`には1〜10,000文字の制約があります。
- `typing_results`には正確率、CPM、WPM、経過秒数、ミス数などの範囲チェック制約があります。図では読みやすさのため、各数値の範囲までは表示していません。
- `users`の`email`、`tags.name`は一意です。`users`の`provider`と`uid`の組み合わせ、各関連テーブルの組み合わせにも一意制約があります。
- 各テーブルには主キー`id`があります。外部キーは図中に明示したカラムです。
