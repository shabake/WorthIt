import SwiftUI

final class UserSettings: ObservableObject {
    @AppStorage("defaultUnit") var defaultUnit: String = WeightUnit.jin.rawValue
    @AppStorage("weightPresets") var weightPresetsData: String = "200,250,300,500"

    var selectedUnit: WeightUnit {
        get { WeightUnit(rawValue: defaultUnit) ?? .jin }
        set { defaultUnit = newValue.rawValue }
    }

    var weightPresets: [Double] {
        get { weightPresetsData.split(separator: ",").compactMap { Double($0) } }
        set { weightPresetsData = newValue.map { String(Int($0)) }.joined(separator: ",") }
    }
}
