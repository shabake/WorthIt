import SwiftUI
import SwiftData

struct CalculatorView: View {
    @State private var viewModel = CalculatorViewModel()
    @StateObject private var settings = UserSettings()
    @State private var showHistory = false
    @State private var showSettings = false
    @State private var showUnitPicker = false
    @Environment(\.modelContext) private var context

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(action: { showSettings = true }) {
                    Image(systemName: "gearshape")
                        .font(.title3)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            Spacer()

            ResultDisplayView(
                result: viewModel.result,
                inputSummary: viewModel.inputSummary,
                currentUnit: viewModel.currentUnit,
                priceText: viewModel.priceText,
                weightText: viewModel.weightText,
                inputStep: viewModel.inputStep,
                onUnitTap: { showUnitPicker = true }
            )

            Spacer()

            Text(viewModel.stepLabel)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.bottom, 8)

            NumberPadView(
                onDigit: { viewModel.appendDigit($0) },
                onDecimal: { viewModel.appendDecimal() },
                onDelete: { viewModel.deleteLast() },
                onConfirm: { confirmAction() },
                onHistory: { showHistory = true },
                onUnit: { viewModel.selectWeightUnit($0) },
                confirmLabel: confirmButtonLabel
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .onAppear {
            viewModel.currentUnit = settings.selectedUnit
        }
        .sheet(isPresented: $showHistory) {
            HistorySheetView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(settings: settings)
        }
        .confirmationDialog("选择单位", isPresented: $showUnitPicker) {
            ForEach(WeightUnit.allCases, id: \.rawValue) { unit in
                Button("元/\(unit.displayName)") {
                    viewModel.currentUnit = unit
                }
            }
        }
    }

    private var confirmButtonLabel: String {
        switch viewModel.inputStep {
        case .price: return "下一步"
        case .weight: return "重新计算"
        }
    }

    private func confirmAction() {
        switch viewModel.inputStep {
        case .price:
            viewModel.confirmPrice()
        case .weight:
            if viewModel.result != nil {
                viewModel.saveRecord(context: context)
            }
            viewModel.clear()
        }
    }
}
