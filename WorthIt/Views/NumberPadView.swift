import SwiftUI

struct NumberPadView: View {
    let onDigit: (String) -> Void
    let onDecimal: () -> Void
    let onDelete: () -> Void
    let onConfirm: () -> Void
    let onHistory: () -> Void
    let onUnit: (String) -> Void
    let confirmLabel: String

    var body: some View {
        Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            GridRow {
                numButton("7")
                numButton("8")
                numButton("9")
                quickButton("99")
                unitButton("g")
            }
            GridRow {
                numButton("4")
                numButton("5")
                numButton("6")
                quickButton("98")
                unitButton("kg")
            }
            GridRow {
                numButton("1")
                numButton("2")
                numButton("3")
                quickButton("95")
                Button(action: onDelete) {
                    Image(systemName: "delete.left")
                        .font(.caption)
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.bordered)
            }
            GridRow {
                Button(action: onHistory) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.caption)
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.bordered)

                numButton("0")
                numButton("00")

                Button(action: onDecimal) {
                    Text(".")
                        .font(.callout.weight(.medium))
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.bordered)

                quickButton("88")
            }
            GridRow {
                Button(action: onConfirm) {
                    Text(confirmLabel)
                        .font(.callout.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.borderedProminent)
                .gridCellColumns(5)
            }
        }
    }

    private func numButton(_ digit: String) -> some View {
        Button(action: { onDigit(digit) }) {
            Text(digit)
                .font(.callout.weight(.medium))
                .frame(maxWidth: .infinity, minHeight: 36)
        }
        .buttonStyle(.bordered)
    }

    private func quickButton(_ value: String) -> some View {
        Button(action: { onDigit(value) }) {
            Text(value)
                .font(.callout.weight(.medium))
                .frame(maxWidth: .infinity, minHeight: 36)
        }
        .buttonStyle(.bordered)
        .tint(.mint)
    }

    private func unitButton(_ unit: String) -> some View {
        Button(action: { onUnit(unit) }) {
            Text(unit)
                .font(.callout.weight(.medium))
                .frame(maxWidth: .infinity, minHeight: 36)
        }
        .buttonStyle(.bordered)
        .tint(.orange)
    }
}
