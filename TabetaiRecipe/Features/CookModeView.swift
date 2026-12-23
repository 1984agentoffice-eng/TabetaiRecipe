import SwiftUI
import UIKit

/// 1手順ずつ大きく表示する。表示中は画面が自動で消えない。
struct CookModeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    let recipe: Recipe

    private var steps: [RecipeStep] { recipe.content.steps }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ProgressView(value: Double(index + 1), total: Double(steps.count))
                    .padding(.horizontal)
                    .accessibilityHidden(true)
                TabView(selection: $index) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { offset, step in
                        ScrollView {
                            VStack(alignment: .leading, spacing: 20) {
                                Text(step.title).font(.largeTitle.bold())
                                Text(step.text).font(.title2).lineSpacing(6)
                                if step.seconds > 0 {
                                    StepTimerButton(recipeID: recipe.id, index: offset, step: step)
                                        .controlSize(.large)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(24)
                        }
                        .tag(offset)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                HStack(spacing: 12) {
                    Button { index -= 1 } label: { Text("戻る").frame(maxWidth: .infinity, minHeight: 44) }
                        .buttonStyle(.bordered)
                        .disabled(index == 0)
                    Button(action: advance) {
                        Text(index == steps.count - 1 ? "できあがり" : "次へ").frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .font(.headline)
                .padding()
            }
            .navigationTitle("\(steps.count)手順中 \(index + 1)番目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
            }
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func advance() {
        if index == steps.count - 1 { dismiss() } else { index += 1 }
    }
}
