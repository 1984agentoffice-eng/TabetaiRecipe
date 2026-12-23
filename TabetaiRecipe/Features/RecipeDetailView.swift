import SwiftUI

struct RecipeDetailView: View {
    @Environment(RecipeStore.self) private var store
    @AppStorage(SettingsKey.avoid) private var avoid = ""
    @State private var generator = RecipeGenerator()
    @State private var servings: Int
    @State private var checked: Set<Int> = []
    @State private var isCooking = false
    @State private var wish = ""

    let recipe: Recipe
    private let tweaks = ["もっと簡単に", "辛めに", "子ども向けに", "野菜を多めに", "似た別の料理に"]

    init(recipe: Recipe) {
        self.recipe = recipe
        _servings = State(initialValue: recipe.content.servings)
    }

    private var content: RecipeContent { recipe.content }
    private var ratio: Double { Double(servings) / Double(content.servings) }
    private var groups: [String] {
        var names: [String] = []
        for item in content.ingredients where !names.contains(item.group) { names.append(item.group) }
        return names
    }

    var body: some View {
        List {
            overview
            ingredients
            steps
            notes
            remix
        }
        .navigationTitle(content.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: recipe.shareText(servings: servings))
                Button(store.isSaved(recipe) ? "保存を取り消す" : "保存する",
                       systemImage: store.isSaved(recipe) ? "bookmark.fill" : "bookmark") {
                    store.toggleSaved(recipe)
                }
            }
        }
        .fullScreenCover(isPresented: $isCooking) { CookModeView(recipe: recipe) }
        .generation(generator)
    }

    private var overview: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Text(content.title).font(.title.bold())
                Text(content.summary)
                HStack(spacing: 20) {
                    if let minutes = content.minutes {
                        Label("約\(DurationText.label(minutes * 60))", systemImage: "clock")
                    }
                    if let kcal = content.kcal {
                        Label("1人分 約\(kcal)kcal", systemImage: "flame")
                    }
                }
                .font(.subheadline.bold())
            }
            .padding(.vertical, 6)

            let matches = recipe.ingredients(matching: avoid)
            if !matches.isEmpty {
                Label("避けたい食材が含まれている可能性があります：\(matches.joined(separator: "、"))",
                      systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(.red)
            }
            Button { isCooking = true } label: {
                Text("調理を始める").font(.headline).frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder private var ingredients: some View {
        Section("人数") {
            Stepper("\(servings)人分", value: $servings, in: 1...12)
        }
        ForEach(groups, id: \.self) { group in
            Section(group) {
                ForEach(Array(content.ingredients.enumerated()), id: \.offset) { index, item in
                    if item.group == group { ingredientRow(item, index: index) }
                }
            }
        }
        Section {
            ShareLink("買い物リストを共有",
                      item: "\(content.title)（\(servings)人分）の買い物\n\(recipe.ingredientLines(servings: servings, excluding: checked))")
                .disabled(checked.count == content.ingredients.count)
        } footer: {
            Text("チェックを付けた材料は、買い物リストに入りません。")
        }
    }

    private func ingredientRow(_ item: Ingredient, index: Int) -> some View {
        let isChecked = checked.contains(index)
        return Button {
            if isChecked { checked.remove(index) } else { checked.insert(index) }
        } label: {
            HStack {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle").foregroundStyle(.tint)
                Text(item.name)
                Spacer()
                Text(QuantityFormatter.string(for: item, ratio: ratio)).bold()
            }
            .foregroundStyle(isChecked ? .secondary : .primary)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChecked ? .isSelected : [])
    }

    private var steps: some View {
        Section("作り方") {
            ForEach(Array(content.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text("\(index + 1)").font(.title2.bold()).foregroundStyle(.tint)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(step.title).font(.headline)
                        Text(step.text)
                        if step.seconds > 0 { StepTimerButton(recipeID: recipe.id, index: index, step: step) }
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    private var notes: some View {
        Section {
            ForEach(content.tips, id: \.self) { Label($0, systemImage: "lightbulb") }
        } header: {
            Text("コツと代用")
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if !content.safety.isEmpty { Text(content.safety).bold() }
                Text("レシピとカロリーはAIによる目安です。アレルギーがある方は、必ず食品表示を確認してください。")
            }
        }
    }

    private var remix: some View {
        Section("このレシピをアレンジ") {
            ForEach(tweaks, id: \.self) { tweak in
                Button(tweak) { submit(tweak) }
            }
            HStack {
                TextField("例：トースターで作りたい", text: $wish)
                    .onSubmit { submit(wish) }
                Button("作り直す") { submit(wish) }
                    .buttonStyle(.bordered)
                    .disabled(wish.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private func submit(_ text: String) {
        let wish = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(100))
        guard !wish.isEmpty else { return }
        generator.submit(RecipeRequest(servings: servings, avoid: avoid, base: content, wish: wish))
    }
}
