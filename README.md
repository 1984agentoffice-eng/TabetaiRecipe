# 食べたいレシピ（iPhone）

SwiftUI・iOS 17以降・iPhone専用。Xcode 26以降で `TabetaiRecipe.xcodeproj` を開く。

- `TabetaiRecipe/` アプリ本体（Models / Services / Features）
- `TabetaiRecipeTests/` 単体テスト、`TabetaiRecipeUITests/` 画面の操作テスト
- `.github/workflows/ios.yml` GitHubのMacでビルドとテスト
- `supabase/` Claude APIを呼ぶサーバーと、1日の利用回数の制限
- `docs/` ストア掲載文、審査の確認項目、公開用のサポートページとプライバシーポリシー

サーバー未設定のデバッグ版は、見本のレシピを返す。リリース版ではエラーを表示する。

## サーバーの設定

Supabaseで新しいプロジェクトを作り、このフォルダで実行する。

```sh
supabase login
supabase link --project-ref <project-ref>
supabase db push
supabase secrets set HASH_SECRET="$(openssl rand -hex 32)"
supabase functions deploy recipe
```

`ANTHROPIC_API_KEY` は、Supabaseの管理画面（Edge FunctionsのSecrets）で自分で登録する。アプリやGitには書かない。
Claude Consoleでも、月の利用上限を必ず設定する。

任意の設定: `RECIPE_MODEL`（既定 claude-sonnet-5-6）、`CLIENT_DAILY_LIMIT`（既定20）、`TOTAL_DAILY_LIMIT`（既定300）。

その後、`TabetaiRecipe/App/AppConfig.swift` の `recipeAPI` に `https://<project-ref>.supabase.co/functions/v1/recipe` を入れる。

## 公開前に変える値

1. Bundle ID: `com.agentoffice1984.tabetairecipe`（登録前なら変更できる）
2. Signing & CapabilitiesのTeam
3. `AppConfig.swift` の `recipeAPI`
4. `docs/legal/` の2ページを、公開リポジトリ `tabetairecipe-legal` のGitHub Pagesで公開
