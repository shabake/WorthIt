import SwiftUI

struct WeightPresetsView: View {
    let presets: [Double]
    let selectedGrams: Double?
    let isWeightInputMode: Bool
    let onSelect: (Double) -> Void
    let onCustom: () -> Void
    let onConfirmCustom: () -> Void
    let customWeightText: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(presets, id: \.self) { grams in
                    Button(action: { onSelect(grams) }) {
                        Text("\(Int(grams))g")
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(selectedGrams == grams ? Color.accentColor : Color(.systemGray5))
                            .foregroundStyle(selectedGrams == grams ? .white : .primary)
                            .clipShape(Capsule())
                    }
                }

                if isWeightInputMode {
                    HStack(spacing: 4) {
                        Text("\(customWeightText.isEmpty ? "___" : customWeightText)g")
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 12)
                        Button(action: onConfirmCustom) {
                            Image(systemName: "checkmark.circle.fill")
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.accentColor.opacity(0.15))
                    .clipShape(Capsule())
                } else {
                    Button(action: onCustom) {
                        Text("自定义")
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color(.systemGray5))
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}
