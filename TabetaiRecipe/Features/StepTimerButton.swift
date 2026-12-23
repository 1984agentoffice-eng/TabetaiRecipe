import SwiftUI

struct StepTimerButton: View {
    @Environment(CookingTimers.self) private var timers
    let recipeID: UUID
    let index: Int
    let step: RecipeStep

    private var key: CookingTimers.Key { .init(recipeID: recipeID, step: index) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                HStack {
                    Button { timers.toggle(key, seconds: step.seconds, title: step.title) } label: {
                        Label(label(at: context.date), systemImage: symbol(at: context.date)).monospacedDigit()
                    }
                    .buttonStyle(.bordered)
                    if timers.states[key] != nil {
                        Button("リセット") { timers.reset(key) }.buttonStyle(.borderless)
                    }
                }
            }
            if timers.isNotificationDenied, timers.states[key] != nil {
                Text("通知がオフのため、終了時に音が鳴りません。設定アプリで許可できます。")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private func label(at date: Date) -> String {
        switch timers.states[key] {
        case nil: "\(DurationText.label(step.seconds))タイマー"
        case .running(let end) where end <= date: "時間です（もう一度）"
        case .running(let end): "\(DurationText.clock(end.timeIntervalSince(date))) 一時停止"
        case .paused(let remaining): "\(DurationText.clock(remaining)) 再開"
        }
    }

    private func symbol(at date: Date) -> String {
        switch timers.states[key] {
        case nil: "timer"
        case .running(let end): end <= date ? "bell.fill" : "pause.fill"
        case .paused: "play.fill"
        }
    }
}
