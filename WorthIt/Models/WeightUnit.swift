import Foundation

enum WeightUnit: String, CaseIterable, Codable {
    case jin = "斤"
    case gongjin = "公斤"
    case liang = "两"

    var gramsPerUnit: Double {
        switch self {
        case .jin: return 500
        case .gongjin: return 1000
        case .liang: return 50
        }
    }

    var displayName: String {
        rawValue
    }
}
