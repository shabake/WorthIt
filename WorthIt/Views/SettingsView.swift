import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: UserSettings
    @State private var newPresetText: String = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("默认单位") {
                    Picker("目标单位", selection: $settings.defaultUnit) {
                        ForEach(WeightUnit.allCases, id: \.rawValue) { unit in
                            Text("元/\(unit.displayName)").tag(unit.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("快捷重量") {
                    ForEach(settings.weightPresets, id: \.self) { preset in
                        HStack {
                            Text("\(Int(preset))g")
                            Spacer()
                            Button(role: .destructive) {
                                var presets = settings.weightPresets
                                presets.removeAll { $0 == preset }
                                settings.weightPresets = presets
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                            }
                        }
                    }

                    HStack {
                        TextField("添加克数", text: $newPresetText)
                            .keyboardType(.numberPad)
                        Button("添加") {
                            if let value = Double(newPresetText), value > 0 {
                                var presets = settings.weightPresets
                                presets.append(value)
                                presets.sort()
                                settings.weightPresets = presets
                                newPresetText = ""
                            }
                        }
                        .disabled(newPresetText.isEmpty)
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
