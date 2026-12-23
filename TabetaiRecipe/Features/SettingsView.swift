import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(RecipeStore.self) private var store
    @AppStorage(SettingsKey.aiConsent) private var aiConsent = false
    @State private var isConfirmingDelete = false

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if aiConsent {
                        Button("AIへの送信の同意を取り消す", role: .destructive) { aiConsent = false }
                    } else {
                        Text("まだ同意していません。レシピを作るときに確認します。")
                    }
                } header: {
                    Text("AIの利用")
                } footer: {
                    Text("入力内容は、レシピ作成のためAnthropic社へ送信されます。")
                }
                Section("サポート") {
                    if let url = AppConfig.privacyPolicy { Link("プライバシーポリシー", destination: url) }
                    if let url = AppConfig.support { Link("お問い合わせ・問題の報告", destination: url) }
                    LabeledContent("バージョン", value: version)
                }
                Section {
                    Button("すべてのレシピを削除", role: .destructive) { isConfirmingDelete = true }
                        .disabled(store.saved.isEmpty && store.recent.isEmpty)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完了") { dismiss() } } }
            .confirmationDialog("すべてのレシピを削除しますか？", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("削除する", role: .destructive) { store.deleteAll() }
            } message: {
                Text("元に戻せません。")
            }
        }
    }
}
