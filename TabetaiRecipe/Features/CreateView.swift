import SwiftUI

struct CreateView: View {
    @State private var generator = RecipeGenerator()
    @State private var isShowingSettings = false
    @FocusState private var isDishFocused: Bool

    @AppStorage("dish") private var dish = ""
    @AppStorage("servings") private var servings = 2
    @AppStorage("time") private var time = ""
    @AppStorage("style") private var style = ""
    @AppStorage(SettingsKey.avoid) private var avoid = ""
    @AppStorage("stock") private var stock = ""

    private let ideas = ["とろとろのオムライス", "さっぱりした麺", "子どもが喜ぶ魚料理", "余った白菜で鍋"]
    private let times = ["10分以内", "20分以内", "30分以内", "60分以内"]
    private let styles = ["かんたん", "ヘルシー", "節約", "本格的"]

    private var canSubmit: Bool { !dish.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Image("Bowl")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 170)
                        .accessibilityHidden(true)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Section("料理名でも、気分でも") {
                    TextField("例：とろとろのオムライス", text: $dish, axis: .vertical)
                        .font(.title3.bold())
                        .focused($isDishFocused)
                        .onChange(of: dish) { limit($dish, to: 100) }
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(ideas, id: \.self) { idea in
                                Button(idea) { dish = idea }
                                    .buttonStyle(.bordered)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }

                Section("条件") {
                    Stepper("\(servings)人分", value: $servings, in: 1...12)
                    Picker("時間", selection: $time) {
                        Text("指定なし").tag("")
                        ForEach(times, id: \.self) { Text($0).tag($0) }
                    }
                    Picker("こだわり", selection: $style) {
                        Text("なし").tag("")
                        ForEach(styles, id: \.self) { Text($0).tag($0) }
                    }
                }

                Section("アレルギー・避けたい食材") {
                    TextField("例：えび、そば", text: $avoid)
                        .onChange(of: avoid) { limit($avoid, to: 120) }
                }

                Section("家にある食材") {
                    TextField("例：鶏もも肉、玉ねぎ", text: $stock)
                        .onChange(of: stock) { limit($stock, to: 200) }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("Yolk"))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("何が食べたい？")
            .toolbar {
                Button("設定", systemImage: "gearshape") { isShowingSettings = true }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: submit) {
                    Text("レシピを作る").font(.headline).frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canSubmit)
                .padding()
                .background(.bar)
            }
            .sheet(isPresented: $isShowingSettings) { SettingsView() }
            .generation(generator)
        }
    }

    /// 変更が必要なときだけ書き戻す。毎回代入すると、日本語の変換中に入力が乱れるため。
    private func limit(_ text: Binding<String>, to count: Int) {
        let cleaned = String(text.wrappedValue.replacingOccurrences(of: "\n", with: "").prefix(count))
        if cleaned != text.wrappedValue { text.wrappedValue = cleaned }
    }

    private func submit() {
        isDishFocused = false
        generator.submit(RecipeRequest(dish: dish, servings: servings, time: time, style: style, avoid: avoid, stock: stock))
    }
}
