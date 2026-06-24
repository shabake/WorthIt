import SwiftUI
import SwiftData

enum InputStep {
    case price
    case weight
}

@Observable
final class CalculatorViewModel {
    var priceText: String = ""
    var weightText: String = ""
    var currentUnit: WeightUnit = .jin
    var inputStep: InputStep = .price

    private(set) var result: Double?

    var currentInputText: String {
        switch inputStep {
        case .price: return priceText
        case .weight: return weightText
        }
    }

    var inputSummary: String? {
        guard !priceText.isEmpty, !weightText.isEmpty,
              let grams = Double(weightText), grams > 0 else { return nil }
        return "\(priceText) 元 / \(Int(grams))g"
    }

    var stepLabel: String {
        switch inputStep {
        case .price: return "输入价格（元）"
        case .weight: return "输入重量"
        }
    }

    func appendDigit(_ digit: String) {
        switch inputStep {
        case .price:
            priceText += digit
        case .weight:
            weightText += digit
            tryCalculate()
        }
    }

    func appendDecimal() {
        switch inputStep {
        case .price:
            if !priceText.contains(".") {
                priceText += priceText.isEmpty ? "0." : "."
            }
        case .weight:
            if !weightText.contains(".") {
                weightText += weightText.isEmpty ? "0." : "."
            }
        }
    }

    func deleteLast() {
        switch inputStep {
        case .price:
            if !priceText.isEmpty { priceText.removeLast() }
        case .weight:
            if !weightText.isEmpty {
                weightText.removeLast()
                tryCalculate()
            }
        }
    }

    func confirmPrice() {
        guard let price = Double(priceText), price > 0 else { return }
        inputStep = .weight
    }

    func clear() {
        priceText = ""
        weightText = ""
        inputStep = .price
        result = nil
    }

    private func tryCalculate() {
        guard let price = Double(priceText), price > 0,
              let grams = Double(weightText), grams > 0 else {
            result = nil
            return
        }
        result = price / grams * currentUnit.gramsPerUnit
    }

    func selectWeightUnit(_ unit: String) {
        guard inputStep == .weight,
              let value = Double(weightText), value > 0 else { return }
        let grams: Double
        switch unit {
        case "kg":
            grams = value * 1000
        default:
            grams = value
        }
        weightText = String(Int(grams))
        tryCalculate()
    }

    func saveRecord(context: ModelContext) {
        guard let result = result,
              let grams = Double(weightText),
              let price = Double(priceText) else { return }
        let record = ConversionRecord(price: price, grams: grams, result: result, unit: currentUnit)
        context.insert(record)
    }
}
