import Foundation

/// 公開前に設定する値。秘密情報（APIキーなど）はここに書かない。
enum AppConfig {
    /// 例: https://<project-ref>.supabase.co/functions/v1/recipe
    static let recipeAPI = URL(string: "")
    static let privacyPolicy = URL(string: "")
    static let support = URL(string: "")
}
