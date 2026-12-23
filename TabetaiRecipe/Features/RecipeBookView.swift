import SwiftUI

struct RecipeBookView: View {
    @Environment(RecipeStore.self) private var store
    @State private var query = ""

    private func filtered(_ recipes: [Recipe]) -> [Recipe] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return recipes }
        return recipes.filter { recipe in
            recipe.content.title.localizedStandardContains(text)
                || recipe.content.ingredients.contains { $0.name.localizedStandardContains(text) }
        }
    }

    var body: some View {
        let saved = filtered(store.saved)
        let recent = filtered(store.recent)

        NavigationStack {
            List {
                if !saved.isEmpty {
                    Section("保存したレシピ") {
                        ForEach(saved) { row($0) }
                            .onDelete { offsets in store.delete(ids: Set(offsets.map { saved[$0].id })) }
                    }
                }
                if !recent.isEmpty {
                    Section("最近作ったレシピ") { ForEach(recent) { row($0) } }
                }
            }
            .overlay {
                if saved.isEmpty && recent.isEmpty {
                    if query.isEmpty {
                        ContentUnavailableView("まだレシピがありません", systemImage: "book.closed",
                                               description: Text("「つくる」でレシピを作ると、ここに並びます。"))
                    } else {
                        ContentUnavailableView.search(text: query)
                    }
                }
            }
            .searchable(text: $query, prompt: "料理名・食材で探す")
            .navigationTitle("レシピ帳")
            .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
            .alert("お知らせ", isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.errorMessage ?? "")
            }
        }
    }

    private func row(_ recipe: Recipe) -> some View {
        NavigationLink(value: recipe) {
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.content.title).font(.headline)
                Text(recipe.content.ingredients.prefix(3).map(\.name).joined(separator: "・"))
                    .font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}
