import Foundation

struct Ingredient: Codable, Hashable, Sendable {
    var name: String
    var amount: Double?
    var unit: String
    var group: String
}

struct RecipeStep: Codable, Hashable, Sendable {
    var title: String
    var text: String
    var seconds: Int
}

/// サーバーとやり取りするレシピの中身。
struct RecipeContent: Codable, Hashable, Sendable {
    var title: String
    var summary: String
    var minutes: Int?
    var kcal: Int?
    var servings: Int
    var ingredients: [Ingredient]
    var steps: [RecipeStep]
    var tips: [String]
    var safety: String

    var isValid: Bool {
        !title.isEmpty && !ingredients.isEmpty && !steps.isEmpty && (1...12).contains(servings)
    }
}

/// 端末に保存するレシピ。
struct Recipe: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var createdAt = Date()
    var content: RecipeContent

    /// 避けたい食材の語が材料名に含まれるものを返す。表記ゆれまでは検出できない。
    func ingredients(matching avoid: String) -> [String] {
        let separators = CharacterSet(charactersIn: "、,，・").union(.whitespacesAndNewlines)
        let terms = avoid.components(separatedBy: separators).filter { !$0.isEmpty }
        return content.ingredients.map(\.name).filter { name in
            terms.contains { name.localizedCaseInsensitiveContains($0) }
        }
    }

    func ingredientLines(servings: Int, excluding checked: Set<Int> = []) -> String {
        let ratio = Double(servings) / Double(content.servings)
        return content.ingredients.enumerated()
            .filter { !checked.contains($0.offset) }
            .map { "・\($0.element.name) \(QuantityFormatter.string(for: $0.element, ratio: ratio))" }
            .joined(separator: "\n")
    }

    func shareText(servings: Int) -> String {
        let steps = content.steps.enumerated()
            .map { "\($0.offset + 1). \($0.element.text)" }
            .joined(separator: "\n")
        var text = "\(content.title)（\(servings)人分）\n\n【材料】\n\(ingredientLines(servings: servings))\n\n【作り方】\n\(steps)"
        if !content.safety.isEmpty { text += "\n\n【注意】\n\(content.safety)" }
        return text
    }
}

struct RecipeRequest: Encodable, Sendable {
    var dish = ""
    var servings = 2
    var time = ""
    var style = ""
    var avoid = ""
    var stock = ""
    /// アレンジのときだけ使う。
    var base: RecipeContent?
    var wish: String?
}
