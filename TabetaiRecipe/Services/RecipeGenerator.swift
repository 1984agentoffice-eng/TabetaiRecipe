import Foundation
import Observation

enum SettingsKey {
    static let aiConsent = "aiConsent"
    static let avoid = "avoid"
}

/// AI利用の同意確認から、レシピの作成・中止・失敗までを管理する。
@MainActor
@Observable
final class RecipeGenerator {
    var result: Recipe?
    var errorMessage: String?
    var needsConsent = false
    private(set) var isRunning = false

    @ObservationIgnored private let service: any RecipeService
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var pending: RecipeRequest?

    init(service: any RecipeService = RecipeServiceFactory.make(), defaults: UserDefaults = .standard) {
        self.service = service
        self.defaults = defaults
    }

    func submit(_ request: RecipeRequest) {
        guard !isRunning else { return }
        if defaults.bool(forKey: SettingsKey.aiConsent) {
            start(request)
        } else {
            pending = request
            needsConsent = true
        }
    }

    func approveConsent() {
        defaults.set(true, forKey: SettingsKey.aiConsent)
        needsConsent = false
        if let request = pending {
            pending = nil
            start(request)
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        isRunning = false
    }

    private func start(_ request: RecipeRequest) {
        isRunning = true
        task = Task { [weak self, service] in
            do {
                let recipe = try await service.makeRecipe(request)
                guard !Task.isCancelled else { return }
                self?.finish(recipe: recipe, error: nil)
            } catch {
                guard !Task.isCancelled else { return }
                self?.finish(recipe: nil, error: error)
            }
        }
    }

    private func finish(recipe: Recipe?, error: (any Error)?) {
        isRunning = false
        task = nil
        result = recipe
        if let error { errorMessage = error.localizedDescription }
    }
}
