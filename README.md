# 食べたいレシピ（iPhone）

SwiftUI・iOS 17以降・iPhone専用。Xcode 26以降で `TabetaiRecipe.xcodeproj` を開く。

- `TabetaiRecipe/` アプリ本体（Models / Services / Features）
- `TabetaiRecipeTests/` 単体テスト、`TabetaiRecipeUITests/` 画面の操作テスト
- `.github/workflows/ios.yml` GitHubのMacでビルドとテスト
- `supabase/` Claude APIを呼ぶサーバーと、1日の利用回数の制限
- `docs/` ストア掲載文、審査の確認項目、公開用のサポートページとプライバシーポリシー

デバッグ版を起動引数 `--sample-recipe` 付きで起動すると、AIを呼ばずに見本のレシピを返す。画面の操作テストはこの方法で動かす。

## サーバーの設定

無料プロジェクトの上限のため、別アプリと同じSupabaseプロジェクトに同居している。このアプリが使うのは `recipe_private` スキーマと `recipe` 関数だけ。

- 移行履歴が別アプリと共通なので、このフォルダから `supabase db push` や `db reset` を実行しない。
- `RECIPE_ANTHROPIC_API_KEY` は、管理画面のEdge Functions > Secretsで登録する。アプリやGitには書かない。
- Claude Consoleで、このキー専用のワークスペースと月の利用上限を設定する。
- 任意: `RECIPE_MODEL`（既定 claude-sonnet-5-6）、`RECIPE_CLIENT_DAILY_LIMIT`（既定20）、`RECIPE_TOTAL_DAILY_LIMIT`（既定300）。
- 利用者が増えたら、専用プロジェクトへの分離とApp Attestの導入を検討する。

## 公開前に変える値

1. Bundle ID: `com.agentoffice1984.tabetairecipe`（登録前なら変更できる）
2. Signing & CapabilitiesのTeam
3. `docs/legal/` の2ページを、公開リポジトリ `tabetairecipe-legal` のGitHub Pagesで公開
