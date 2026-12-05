# 性格類型データベース（公開版・最小構成）

物・動物などを対象に、MBTI（4軸）とエニアグラムのウィングでタイプを投票・集計するサイトです。
Next.js（App Router）+ TypeScript + Supabase で動きます。スマホ優先の簡素なUI、日本語のみ。

## 機能（最小版＋ログイン）

- トップ：対象一覧、カテゴリー（物・動物・文字）絞り込み、文字は50音順＋行絞り込み、名前・タグ検索
- 詳細：暫定タイプ表示、MBTI 4軸（I/E・N/S・F/T・J/P）の集計％と組み合わせタイプ表示、ウィング集計
- 投票：ログイン中ユーザーのみ、4軸＋ウィングに投票可（1人1軸1票、変更可）
- ログイン／新規登録：Supabase Auth（メール＋パスワード）
- マイページ：自分のMBTI＋エニアグラム（1〜9の数字のみ）登録、自己認識チェック3つ
  - 「MBTI®公式を受検したことがある」「自己分析が進んでいる（あくまで自己認識でok）」「とりあえず診断をしたくらい」
- ニュース：リンク一覧（現時点は `src/lib/newsLinks.ts` の静的配列。links テーブル作成後に移行予定）
- 追加リクエスト：追加・修正リクエストの送信フォーム（通報・削除依頼の導線はありません）

## 仕様上の決まり

- エニアグラムは **数字のみ** 表示（日本語通称は付けない）
- カテゴリーは **物・動物・文字** の3つのみ（50音は表示順・絞り込みであってカテゴリーではない）
- タイプは投票にもとづく推測であり、公式な診断ではない旨を画面に明記

## ローカルで動かす

```bash
npm install
cp .env.example .env.local   # 値を自分のプロジェクトのものに書き換える
npm run dev                  # http://localhost:3000
```

`.env.local` には Supabase ダッシュボード > Settings > API から：

- `NEXT_PUBLIC_SUPABASE_URL` … Project URL
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` … anon public キー

## Supabase 側の準備（初回のみ）

1. SQL Editor で `supabase/schema.sql` を実行（テーブル作成）
2. 続けて `supabase/rls.sql` を実行（RLS有効化＋ポリシー）
3. Table Editor > subjects > Import data で `supabase/subjects_import.csv` を取り込む（47件）
4. SQL Editor で `supabase/seed_provisional_votes.sql` を1回だけ実行（暫定タイプを各1票に分解）
5. Authentication > Providers > Email が有効であることを確認する
   - メール確認をONにしている場合、新規登録後に確認メールのリンクを踏むまでログインできません

## RLS（Row Level Security）について

このサイトは RLS 前提で設計しています。`supabase/rls.sql` を実行しないと、
anon キー（公開キー）からの読み書きが想定どおりに制限されません。**公開前に必ず実行してください。**

ポリシーの方針：

| テーブル | 読み取り | 書き込み |
|---|---|---|
| categories / subjects | 全員可 | ポリシーなし（管理はダッシュボード／service_role のみ） |
| votes_mbti_axis / votes_wing | 全員可（集計表示のため） | ログイン中ユーザー本人の票のみ（暫定票は一般ユーザーが作れない） |
| profiles | 本人のみ | 本人のみ |
| requests | ポリシーなし（一般からは読めない） | 誰でも送信可（ログイン時は本人の user_id のみ） |

注意：

- `SUPABASE_SERVICE_ROLE_KEY` は RLS を bypass する強力なキーです。ブラウザに出るコードや `.env.local` の `NEXT_PUBLIC_` 変数には絶対に入れないでください（この最小版では未使用）。
- 対象の追加・編集などの管理作業は、当面 Supabase ダッシュボードから直接行う想定です。

## Vercel へのデプロイ手順

1. このフォルダを GitHub リポジトリに push する（`.env.local` は `.gitignore` 済みなので含まれない）
2. Vercel にログインし、Add New > Project でそのリポジトリを Import する
3. Environment Variables に2つ設定する：
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
4. Deploy を押す。以後は GitHub に push するたびに自動で再デプロイされる
5. 公開後、Supabase ダッシュボード > Authentication > URL Configuration の
   Site URL / Redirect URLs に Vercel の公開URLを追加する（メール確認リンク用）

## ディレクトリ

```
src/app/            画面（トップ / 詳細 / ログイン / マイページ / ニュース / 追加リクエスト）
src/components/     下部ナビ＋ヘッダー
src/lib/            Supabaseクライアント、定数（軸・ウィング・50音）、型、ニュースリンク
supabase/           schema.sql / rls.sql / seed_provisional_votes.sql / subjects_import.csv
```

## 未対応（今後の拡張）

- 管理画面（当面は Supabase ダッシュボードで代用）
- ニュースの links テーブル化（現状は静的配列＋TODO）
- お気に入り機能、対象の画像
