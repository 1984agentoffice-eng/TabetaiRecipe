import SwiftUI

struct ConsentView: View {
    @Environment(\.dismiss) private var dismiss
    let onApprove: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("レシピは、Anthropic社のAI「Claude」が作ります。作成のたびに、次の内容を当アプリのサーバー経由でAnthropic社へ送信します。")
                }
                Section("送信する内容") {
                    Label("食べたいもの、人数、時間、こだわり", systemImage: "fork.knife")
                    Label("アレルギー・避けたい食材", systemImage: "exclamationmark.triangle")
                    Label("家にある食材", systemImage: "refrigerator")
                    Label("アレンジするレシピと希望", systemImage: "slider.horizontal.3")
                }
                Section {
                    Text("名前や連絡先など、個人を特定できる情報は入力しないでください。同意は設定からいつでも取り消せます。")
                    if let url = AppConfig.privacyPolicy { Link("プライバシーポリシー", destination: url) }
                }
            }
            .navigationTitle("AIへの送信について")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(action: onApprove) {
                        Text("同意してレシピを作る").font(.headline).frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.borderedProminent)
                    Button("同意しない") { dismiss() }.frame(minHeight: 44)
                }
                .padding()
                .background(.bar)
            }
        }
    }
}
