import Foundation
import SwiftData

@Model
final class ConversionRecord {
    var price: Double
    var grams: Double
    var result: Double
    var unit: String
    var timestamp: Date

    init(price: Double, grams: Double, result: Double, unit: WeightUnit) {
        self.price = price
        self.grams = grams
        self.result = result
        self.unit = unit.rawValue
        self.timestamp = Date()
    }

    var weightUnit: WeightUnit {
        WeightUnit(rawValue: unit) ?? .jin
    }
}
