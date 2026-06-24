import SwiftUI

struct ResultDisplayView: View {
    let result: Double?
    let inputSummary: String?
    let currentUnit: WeightUnit
    let priceText: String
    let weightText: String
    let inputStep: InputStep
    let onUnitTap: () -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            // 左列：用户输入
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(priceText.isEmpty ? "0" : priceText)
                        .font(.system(size: inputStep == .price ? 32 : 22, weight: .bold, design: .rounded))
                        .foregroundStyle(inputStep == .price ? .primary : .secondary)
                    Text("元")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if inputStep == .weight || !weightText.isEmpty {
                        Text("/")
                            .font(.subheadline)
                            .foregroundStyle(.tertiary)
                        Text(weightText.isEmpty ? "0" : weightText)
                            .font(.system(size: inputStep == .weight ? 32 : 22, weight: .bold, design: .rounded))
                            .foregroundStyle(inputStep == .weight ? .primary : .secondary)
                        Text("g")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)

            // 分隔线
            Rectangle()
                .fill(Color(.separator))
                .frame(width: 1, height: 40)

            // 右列：换算结果
            VStack(spacing: 0) {
                if let result {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(String(format: "%.2f", result))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                        Text("元/\(currentUnit.displayName)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .onTapGesture { onUnitTap() }
                } else {
                    Text("— 元/\(currentUnit.displayName)")
                        .font(.system(size: 22, weight: .regular, design: .rounded))
                        .foregroundStyle(.quaternary)
                        .onTapGesture { onUnitTap() }
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.vertical, 32)
        .padding(.horizontal, 16)
    }
}
