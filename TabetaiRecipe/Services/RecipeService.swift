import Foundation

protocol RecipeService: Sendable {
    func makeRecipe(_ request: RecipeRequest) async throws -> Recipe
}

enum RecipeError: LocalizedError, Equatable {
    case notConfigured, offline, timeout, limited, invalidResponse
    case declined(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured: "レシピ作成サーバーが設定されていません。"
        case .offline: "インターネットに接続できません。通信環境を確認してください。"
        case .timeout: "時間内に作れませんでした。もう一度お試しください。"
        case .limited: "本日の利用上限に達したか、混み合っています。時間をおいてお試しください。"
        case .invalidResponse: "レシピをうまく作れませんでした。もう一度お試しください。"
        case .declined(let reason): reason
        }
    }
}

struct RemoteRecipeService: RecipeService {
    let endpoint: URL
    var session: URLSession = .shared

    private struct Success: Decodable { let recipe: RecipeContent }
    private struct Failure: Decodable { let code: String; let message: String? }

    func makeRecipe(_ request: RecipeRequest) async throws -> Recipe {
        var urlRequest = URLRequest(url: endpoint, timeoutInterval: 120)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let error as URLError {
            switch error.code {
            case .cancelled: throw CancellationError()
            case .timedOut: throw RecipeError.timeout
            default: throw RecipeError.offline
            }
        }
        return try Self.decode(data, status: (response as? HTTPURLResponse)?.statusCode ?? 0)
    }

    static func decode(_ data: Data, status: Int) throws -> Recipe {
        guard status == 200 else {
            let failure = try? JSONDecoder().decode(Failure.self, from: data)
            if status == 429 { throw RecipeError.limited }
            if failure?.code == "declined", let message = failure?.message { throw RecipeError.declined(message) }
            throw RecipeError.invalidResponse
        }
        guard let content = try? JSONDecoder().decode(Success.self, from: data).recipe, content.isValid else {
            throw RecipeError.invalidResponse
        }
        return Recipe(content: content)
    }
}

private struct UnconfiguredRecipeService: RecipeService {
    func makeRecipe(_ request: RecipeRequest) async throws -> Recipe { throw RecipeError.notConfigured }
}

#if DEBUG
/// 画面の確認と自動テスト用。AIを呼ばずに見本を返す。
private struct SampleRecipeService: RecipeService {
    func makeRecipe(_ request: RecipeRequest) async throws -> Recipe {
        try await Task.sleep(for: .seconds(1))
        return Recipe(content: Recipe.sample.content)
    }
}
#endif

enum RecipeServiceFactory {
    static func make() -> any RecipeService {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--sample-recipe") { return SampleRecipeService() }
        #endif
        guard let url = AppConfig.recipeAPI, url.scheme == "https" else { return UnconfiguredRecipeService() }
        return RemoteRecipeService(endpoint: url)
    }
}
