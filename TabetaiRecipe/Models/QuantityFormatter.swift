import Foundation

/// 人数に合わせた分量を、日本のレシピの書き方（大さじ1と1/2 など）で返す。
enum QuantityFormatter {
    private static let metricUnits: Set<String> = ["g", "kg", "ml", "cc", "l", "cm"]
    private static let prefixUnits = ["大さじ", "小さじ", "カップ"]
    private static let fractions: [(value: Double, label: String)] = [
        (0, ""), (0.25, "1/4"), (1.0 / 3, "1/3"), (0.5, "1/2"), (2.0 / 3, "2/3"), (0.75, "3/4"), (1, "")
    ]

    static func string(for ingredient: Ingredient, ratio: Double) -> String {
        guard let amount = ingredient.amount else { return ingredient.unit }
        let value = amount * ratio
        let isMetric = metricUnits.contains(ingredient.unit.lowercased())
        let number = isMetric ? metric(value) : kitchen(value)
        let isPrefix = prefixUnits.contains { ingredient.unit.hasPrefix($0) }
        return isPrefix ? ingredient.unit + number : number + ingredient.unit
    }

    private static func metric(_ value: Double) -> String {
        if value >= 10 { return String(Int(value.rounded())) }
        let rounded = max(0.1, (value * 10).rounded() / 10)
        return rounded == rounded.rounded() ? String(Int(rounded)) : String(rounded)
    }

    private static func kitchen(_ value: Double) -> String {
        if value < 0.2 { return "1/8" }
        let base = value.rounded(.down)
        let rest = value - base
        var nearest = fractions[0]
        for item in fractions where abs(item.value - rest) < abs(nearest.value - rest) { nearest = item }
        let whole = Int(base) + (nearest.value == 1 ? 1 : 0)
        if nearest.label.isEmpty { return String(whole) }
        return whole == 0 ? nearest.label : "\(whole)と\(nearest.label)"
    }
}

enum DurationText {
    static func label(_ seconds: Int) -> String {
        let (h, m, s) = (seconds / 3600, seconds % 3600 / 60, seconds % 60)
        return (h > 0 ? "\(h)時間" : "") + (m > 0 ? "\(m)分" : "") + (s > 0 ? "\(s)秒" : "")
    }

    static func clock(_ interval: TimeInterval) -> String {
        let seconds = max(0, Int(interval.rounded(.up)))
        let tail = String(format: "%02d:%02d", seconds % 3600 / 60, seconds % 60)
        return seconds >= 3600 ? "\(seconds / 3600):\(tail)" : tail
    }
}
