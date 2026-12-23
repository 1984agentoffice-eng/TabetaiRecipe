import Foundation
import Observation
import UserNotifications

/// 手順ごとのタイマー。画面を閉じていても、終了時刻に通知で知らせる。
@MainActor
@Observable
final class CookingTimers {
    struct Key: Hashable {
        let recipeID: UUID
        let step: Int
        var identifier: String { "\(recipeID.uuidString)-\(step)" }
    }

    enum State: Equatable {
        case running(until: Date)
        case paused(remaining: TimeInterval)
    }

    private(set) var states: [Key: State] = [:]
    private(set) var isNotificationDenied = false
    @ObservationIgnored private let presenter = NotificationPresenter()

    init() {
        UNUserNotificationCenter.current().delegate = presenter
    }

    func toggle(_ key: Key, seconds: Int, title: String) {
        switch states[key] {
        case .running(let end) where end > Date():
            states[key] = .paused(remaining: end.timeIntervalSinceNow)
            cancelNotification(key)
        case .paused(let remaining):
            run(key, for: remaining, title: title)
        default:
            run(key, for: TimeInterval(seconds), title: title)
        }
    }

    func reset(_ key: Key) {
        states[key] = nil
        cancelNotification(key)
    }

    private func run(_ key: Key, for interval: TimeInterval, title: String) {
        let end = Date().addingTimeInterval(interval)
        states[key] = .running(until: end)
        Task { await schedule(key, end: end, title: title) }
    }

    private func schedule(_ key: Key, end: Date, title: String) async {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        isNotificationDenied = !granted
        // 許可を待つ間に止められた場合は予約しない。
        guard granted, states[key] == .running(until: end), end.timeIntervalSinceNow > 0 else { return }
        let content = UNMutableNotificationContent()
        content.title = "タイマーが終わりました"
        content.body = title
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, end.timeIntervalSinceNow), repeats: false)
        try? await center.add(UNNotificationRequest(identifier: key.identifier, content: content, trigger: trigger))
        if states[key] != .running(until: end) { cancelNotification(key) }
    }

    private func cancelNotification(_ key: Key) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [key.identifier])
    }
}

/// アプリを開いている間も、通知と音を出す。
private final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
