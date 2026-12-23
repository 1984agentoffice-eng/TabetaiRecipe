import XCTest
@testable import TabetaiRecipe

final class TabetaiRecipeTests: XCTestCase {
    private func quantity(_ amount: Double?, _ unit: String, _ ratio: Double) -> String {
        QuantityFormatter.string(for: Ingredient(name: "x", amount: amount, unit: unit, group: ""), ratio: ratio)
    }

    func testQuantityScaling() {
        XCTAssertEqual(quantity(3, "大さじ", 1.5), "大さじ4と1/2")
        XCTAssertEqual(quantity(0.5, "個", 1), "1/2個")
        XCTAssertEqual(quantity(200, "g", 1.5), "300g")
        XCTAssertEqual(quantity(1, "g", 1.5), "1.5g")
        XCTAssertEqual(quantity(nil, "少々", 3), "少々")
        XCTAssertEqual(quantity(1, "個", 0.99), "1個")
    }

    func testAvoidedIngredientIsDetected() {
        XCTAssertEqual(Recipe.sample.ingredients(matching: "そば、卵"), ["卵"])
        XCTAssertTrue(Recipe.sample.ingredients(matching: "").isEmpty)
    }

    func testDecodeResponses() throws {
        struct Body: Encodable { let recipe: RecipeContent }
        let ok = try JSONEncoder().encode(Body(recipe: Recipe.sample.content))
        XCTAssertEqual(try RemoteRecipeService.decode(ok, status: 200).content, Recipe.sample.content)
        XCTAssertThrowsError(try RemoteRecipeService.decode(Data(), status: 429)) { XCTAssertEqual($0 as? RecipeError, .limited) }
        let declined = Data(#"{"code":"declined","message":"理由"}"#.utf8)
        XCTAssertThrowsError(try RemoteRecipeService.decode(declined, status: 422)) { XCTAssertEqual($0 as? RecipeError, .declined("理由")) }
        XCTAssertThrowsError(try RemoteRecipeService.decode(Data("{}".utf8), status: 200)) { XCTAssertEqual($0 as? RecipeError, .invalidResponse) }
    }

    @MainActor
    func testStorePersists() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let store = RecipeStore(fileURL: url)
        store.toggleSaved(.sample)
        XCTAssertEqual(RecipeStore(fileURL: url).saved.map(\.id), [Recipe.sample.id])
        store.toggleSaved(.sample)
        XCTAssertTrue(RecipeStore(fileURL: url).saved.isEmpty)
    }
}
