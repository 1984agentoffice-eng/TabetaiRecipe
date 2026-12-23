import SwiftUI

/// 同意画面・作成中の表示・エラー・完成後の画面遷移をまとめて付ける。
private struct GenerationModifier: ViewModifier {
    @Environment(RecipeStore.self) private var store
    @Bindable var generator: RecipeGenerator

    func body(content: Content) -> some View {
        content
            .disabled(generator.isRunning)
            .overlay {
                if generator.isRunning {
                    VStack(spacing: 16) {
                        ProgressView().controlSize(.large)
                        Text("レシピを考えています").font(.headline)
                        Text("1分ほどかかることがあります").font(.subheadline).foregroundStyle(.secondary)
                        Button("やめる", role: .cancel) { generator.cancel() }.buttonStyle(.bordered)
                    }
                    .padding(28)
                    .background(.regularMaterial, in: .rect(cornerRadius: 20))
                    .accessibilityElement(children: .contain)
                }
            }
            .sheet(isPresented: $generator.needsConsent) {
                ConsentView { generator.approveConsent() }
            }
            .alert("作れませんでした", isPresented: Binding(
                get: { generator.errorMessage != nil },
                set: { if !$0 { generator.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(generator.errorMessage ?? "")
            }
            .navigationDestination(item: $generator.result) { RecipeDetailView(recipe: $0) }
            .onChange(of: generator.result) { _, recipe in
                if let recipe { store.addRecent(recipe) }
            }
    }
}

extension View {
    func generation(_ generator: RecipeGenerator) -> some View {
        modifier(GenerationModifier(generator: generator))
    }
}
