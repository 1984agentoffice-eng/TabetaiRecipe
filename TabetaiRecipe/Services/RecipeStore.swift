import Foundation
import Observation

/// 保存したレシピと最近作ったレシピを、端末内のファイルに保存する。
@MainActor
@Observable
final class RecipeStore {
    private struct Archive: Codable {
        var saved: [Recipe] = []
        var recent: [Recipe] = []
    }

    static let recentLimit = 20
    private(set) var saved: [Recipe] = []
    private(set) var recent: [Recipe] = []
    var errorMessage: String?

    @ObservationIgnored private let fileURL: URL

    init(fileURL: URL = URL.applicationSupportDirectory.appending(path: "recipes.json")) {
        self.fileURL = fileURL
        load()
    }

    func isSaved(_ recipe: Recipe) -> Bool { saved.contains { $0.id == recipe.id } }

    func toggleSaved(_ recipe: Recipe) {
        if isSaved(recipe) { saved.removeAll { $0.id == recipe.id } } else { saved.insert(recipe, at: 0) }
        persist()
    }

    func delete(ids: Set<UUID>) {
        saved.removeAll { ids.contains($0.id) }
        persist()
    }

    func addRecent(_ recipe: Recipe) {
        recent.removeAll { $0.id == recipe.id }
        recent = Array(([recipe] + recent).prefix(Self.recentLimit))
        persist()
    }

    func deleteAll() {
        saved = []
        recent = []
        persist()
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let archive = try JSONDecoder().decode(Archive.self, from: Data(contentsOf: fileURL))
            saved = archive.saved
            recent = archive.recent
        } catch {
            // 読めないファイルを空のデータで上書きしないよう、別名で残す。
            let backup = fileURL.appendingPathExtension("broken-\(Int(Date().timeIntervalSince1970))")
            try? FileManager.default.moveItem(at: fileURL, to: backup)
            errorMessage = "保存したレシピを読み込めませんでした。"
        }
    }

    private func persist() {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(Archive(saved: saved, recent: recent))
            try data.write(to: fileURL, options: .atomic)
        } catch {
            errorMessage = "レシピを保存できませんでした。空き容量を確認してください。"
        }
    }
}
