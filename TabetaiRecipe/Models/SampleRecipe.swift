import Foundation

extension Recipe {
    static let sample = Recipe(content: RecipeContent(
        title: "ふわとろ親子丼（見本）",
        summary: "卵を2回に分けて入れ、半熟の部分を残す基本の親子丼。",
        minutes: 20, kcal: 650, servings: 2,
        ingredients: [
            Ingredient(name: "鶏もも肉", amount: 200, unit: "g", group: "材料"),
            Ingredient(name: "玉ねぎ", amount: 0.5, unit: "個", group: "材料"),
            Ingredient(name: "卵", amount: 4, unit: "個", group: "材料"),
            Ingredient(name: "温かいごはん", amount: 400, unit: "g", group: "材料"),
            Ingredient(name: "三つ葉", amount: nil, unit: "適量", group: "材料"),
            Ingredient(name: "だし汁", amount: 150, unit: "ml", group: "調味料"),
            Ingredient(name: "しょうゆ", amount: 2, unit: "大さじ", group: "調味料"),
            Ingredient(name: "みりん", amount: 2, unit: "大さじ", group: "調味料"),
            Ingredient(name: "砂糖", amount: 2, unit: "小さじ", group: "調味料")
        ],
        steps: [
            RecipeStep(title: "材料を切る", text: "鶏肉は2cm角、玉ねぎは薄切りにする。卵は箸で軽く10回ほど溶く。", seconds: 0),
            RecipeStep(title: "煮汁で煮る", text: "フライパンにだし汁と調味料、玉ねぎを入れて中火で煮立て、鶏肉を加える。途中で返し、中心まで火を通す。", seconds: 360),
            RecipeStep(title: "卵を入れる", text: "溶き卵の3分の2を回し入れ、ふちが固まるまで待つ。", seconds: 60),
            RecipeStep(title: "仕上げる", text: "残りの卵を加えて火を止め、ふたをして蒸らす。ごはんにのせ、三つ葉を添える。", seconds: 60)
        ],
        tips: ["卵は溶きすぎないと、白身と黄身の食感が残ります。", "三つ葉がなければ小ねぎで代用できます。"],
        safety: "小さな子ども、妊娠中の方、高齢の方は、卵に完全に火を通してください。"
    ))
}
