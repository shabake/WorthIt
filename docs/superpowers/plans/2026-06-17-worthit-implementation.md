# WorthIt Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a single-screen iOS unit price calculator that converts g/元 to 元/斤 (or 公斤/两) with auto-saved history and a home screen widget entry point.

**Architecture:** Single ViewModel (MVVM) drives a calculator UI. SwiftData persists conversion history. UserDefaults (via @AppStorage) stores preferences. Widget uses URL scheme to deep-link into the app.

**Tech Stack:** SwiftUI, SwiftData, WidgetKit, iOS 17+

---

## File Structure

```
WorthIt/
├── WorthItApp.swift              (modify: add SwiftData container, URL handling)
├── Models/
│   ├── WeightUnit.swift          (create: enum for 斤/公斤/两)
│   └── ConversionRecord.swift    (create: SwiftData model)
├── ViewModels/
│   └── CalculatorViewModel.swift (create: input state, calculation, history)
├── Views/
│   ├── CalculatorView.swift      (create: main single-screen, replaces ContentView)
│   ├── NumberPadView.swift       (create: custom numeric keyboard)
│   ├── WeightPresetsView.swift   (create: horizontal weight buttons)
│   ├── ResultDisplayView.swift   (create: result + input status area)
│   ├── HistorySheetView.swift    (create: bottom sheet with records)
│   └── SettingsView.swift        (create: unit + preset config)
├── Utilities/
│   └── UserSettings.swift        (create: @AppStorage wrapper)
├── ContentView.swift             (delete: replaced by CalculatorView)
WorthItWidget/
├── WorthItWidget.swift           (modify: simplify to entry-point only)
├── WorthItWidgetBundle.swift     (keep as-is)
WorthItTests/
├── CalculatorViewModelTests.swift (create: unit tests)
```

---

### Task 1: Project Setup

**Files:**
- Create: `WorthIt/Models/` directory
- Create: `WorthIt/ViewModels/` directory
- Create: `WorthIt/Views/` directory
- Create: `WorthIt/Utilities/` directory

- [ ] **Step 1: Initialize git repository**

```bash
cd /Users/mac/Desktop/Project/WorthIt
git init
```

- [ ] **Step 2: Create directory structure**

```bash
mkdir -p WorthIt/Models WorthIt/ViewModels WorthIt/Views WorthIt/Utilities
```

- [ ] **Step 3: Add test target in Xcode**

Open `WorthIt.xcodeproj` in Xcode. File → New → Target → Unit Testing Bundle. Name: `WorthItTests`. Language: Swift. Confirm creation.

- [ ] **Step 4: Create .gitignore**

Create `.gitignore` at project root:

```
.DS_Store
xcuserdata/
build/
DerivedData/
*.xcworkspace/xcuserdata/
```

- [ ] **Step 5: Initial commit**

```bash
git add .
git commit -m "chore: initial project setup with directory structure"
```

---

### Task 2: Data Models

**Files:**
- Create: `WorthIt/Models/WeightUnit.swift`
- Create: `WorthIt/Models/ConversionRecord.swift`

- [ ] **Step 1: Write WeightUnit enum**

Create `WorthIt/Models/WeightUnit.swift`:

```swift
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
```

- [ ] **Step 2: Write ConversionRecord SwiftData model**

Create `WorthIt/Models/ConversionRecord.swift`:

```swift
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
```

- [ ] **Step 3: Build to verify models compile**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 4: Commit**

```bash
git add WorthIt/Models/
git commit -m "feat: add WeightUnit enum and ConversionRecord SwiftData model"
```

---

### Task 3: UserSettings

**Files:**
- Create: `WorthIt/Utilities/UserSettings.swift`

- [ ] **Step 1: Write UserSettings**

Create `WorthIt/Utilities/UserSettings.swift`:

```swift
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
```

- [ ] **Step 2: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WorthIt/Utilities/
git commit -m "feat: add UserSettings with default unit and weight presets"
```

---

### Task 4: CalculatorViewModel with TDD

**Files:**
- Create: `WorthIt/ViewModels/CalculatorViewModel.swift`
- Create: `WorthItTests/CalculatorViewModelTests.swift`

- [ ] **Step 1: Write failing tests for calculation logic**

Create `WorthItTests/CalculatorViewModelTests.swift`:

```swift
import XCTest
@testable import WorthIt

final class CalculatorViewModelTests: XCTestCase {

    func testBasicConversionToJin() {
        let vm = CalculatorViewModel()
        vm.priceText = "12.8"
        vm.selectWeight(grams: 250)

        XCTAssertEqual(vm.result, 25.6, accuracy: 0.01)
        XCTAssertEqual(vm.currentUnit, .jin)
    }

    func testConversionToGongjin() {
        let vm = CalculatorViewModel()
        vm.currentUnit = .gongjin
        vm.priceText = "12.8"
        vm.selectWeight(grams: 250)

        XCTAssertEqual(vm.result, 51.2, accuracy: 0.01)
    }

    func testConversionToLiang() {
        let vm = CalculatorViewModel()
        vm.currentUnit = .liang
        vm.priceText = "12.8"
        vm.selectWeight(grams: 250)

        XCTAssertEqual(vm.result, 2.56, accuracy: 0.01)
    }

    func testEmptyPriceReturnsNil() {
        let vm = CalculatorViewModel()
        vm.priceText = ""
        vm.selectWeight(grams: 250)

        XCTAssertNil(vm.result)
    }

    func testZeroGramsReturnsNil() {
        let vm = CalculatorViewModel()
        vm.priceText = "10"
        vm.selectWeight(grams: 0)

        XCTAssertNil(vm.result)
    }

    func testAppendDigit() {
        let vm = CalculatorViewModel()
        vm.appendDigit("1")
        vm.appendDigit("2")
        vm.appendDecimal()
        vm.appendDigit("8")

        XCTAssertEqual(vm.priceText, "12.8")
    }

    func testDeleteLastCharacter() {
        let vm = CalculatorViewModel()
        vm.priceText = "12.8"
        vm.deleteLast()

        XCTAssertEqual(vm.priceText, "12.")
    }

    func testClear() {
        let vm = CalculatorViewModel()
        vm.priceText = "12.8"
        vm.selectedGrams = 250
        vm.clear()

        XCTAssertEqual(vm.priceText, "")
        XCTAssertNil(vm.selectedGrams)
        XCTAssertNil(vm.result)
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `xcodebuild test -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | grep -E "(Test|FAIL|error)"`

Expected: Compilation errors (CalculatorViewModel not defined)

- [ ] **Step 3: Implement CalculatorViewModel**

Create `WorthIt/ViewModels/CalculatorViewModel.swift`:

```swift
import SwiftUI
import SwiftData

@Observable
final class CalculatorViewModel {
    var priceText: String = ""
    var selectedGrams: Double?
    var currentUnit: WeightUnit = .jin
    var isWeightInputMode: Bool = false
    var customWeightText: String = ""

    private(set) var result: Double?

    var inputSummary: String? {
        guard let grams = selectedGrams, !priceText.isEmpty else { return nil }
        return "\(priceText) 元 / \(Int(grams))g"
    }

    func appendDigit(_ digit: String) {
        if isWeightInputMode {
            customWeightText += digit
        } else {
            priceText += digit
        }
    }

    func appendDecimal() {
        if isWeightInputMode {
            if !customWeightText.contains(".") {
                customWeightText += customWeightText.isEmpty ? "0." : "."
            }
        } else {
            if !priceText.contains(".") {
                priceText += priceText.isEmpty ? "0." : "."
            }
        }
    }

    func deleteLast() {
        if isWeightInputMode {
            if !customWeightText.isEmpty { customWeightText.removeLast() }
        } else {
            if !priceText.isEmpty { priceText.removeLast() }
        }
    }

    func clear() {
        priceText = ""
        selectedGrams = nil
        customWeightText = ""
        isWeightInputMode = false
        result = nil
    }

    func selectWeight(grams: Double) {
        selectedGrams = grams
        calculate()
    }

    func confirmCustomWeight() {
        if let grams = Double(customWeightText), grams > 0 {
            selectedGrams = grams
            isWeightInputMode = false
            calculate()
        }
    }

    func enterWeightInputMode() {
        isWeightInputMode = true
        customWeightText = ""
    }

    private func calculate() {
        guard let price = Double(priceText), price > 0,
              let grams = selectedGrams, grams > 0 else {
            result = nil
            return
        }
        result = price / grams * currentUnit.gramsPerUnit
    }

    func saveRecord(context: ModelContext) {
        guard let result = result,
              let grams = selectedGrams,
              let price = Double(priceText) else { return }
        let record = ConversionRecord(price: price, grams: grams, result: result, unit: currentUnit)
        context.insert(record)
    }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `xcodebuild test -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | grep -E "(Test|PASS|FAIL)"`

Expected: All tests PASS

- [ ] **Step 5: Commit**

```bash
git add WorthIt/ViewModels/ WorthItTests/
git commit -m "feat: add CalculatorViewModel with unit tests"
```

---

### Task 5: ResultDisplayView

**Files:**
- Create: `WorthIt/Views/ResultDisplayView.swift`

- [ ] **Step 1: Create ResultDisplayView**

Create `WorthIt/Views/ResultDisplayView.swift`:

```swift
import SwiftUI

struct ResultDisplayView: View {
    let result: Double?
    let inputSummary: String?
    let currentUnit: WeightUnit
    let onUnitTap: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                if let result {
                    Text(String(format: "%.2f", result))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                    Text("元/\(currentUnit.displayName)")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .onTapGesture { onUnitTap() }
                } else {
                    Text("输入价格开始计算")
                        .font(.title2)
                        .foregroundStyle(.tertiary)
                }
            }

            if let inputSummary {
                Text(inputSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
}
```

- [ ] **Step 2: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WorthIt/Views/ResultDisplayView.swift
git commit -m "feat: add ResultDisplayView for showing conversion result"
```

---

### Task 6: NumberPadView

**Files:**
- Create: `WorthIt/Views/NumberPadView.swift`

- [ ] **Step 1: Create NumberPadView**

Create `WorthIt/Views/NumberPadView.swift`:

```swift
import SwiftUI

struct NumberPadView: View {
    let onDigit: (String) -> Void
    let onDecimal: () -> Void
    let onDelete: () -> Void
    let onHistory: () -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                numButton("7")
                numButton("8")
                numButton("9")
            }
            GridRow {
                numButton("4")
                numButton("5")
                numButton("6")
            }
            GridRow {
                numButton("1")
                numButton("2")
                numButton("3")
            }
            GridRow {
                Button(action: onHistory) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.title3)
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.bordered)

                numButton("0")

                Button(action: onDelete) {
                    Image(systemName: "delete.left")
                        .font(.title3)
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.bordered)
            }
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                Button(action: onDecimal) {
                    Text(".")
                        .font(.title2)
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.bordered)
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
        }
    }

    private func numButton(_ digit: String) -> some View {
        Button(action: { onDigit(digit) }) {
            Text(digit)
                .font(.title2)
                .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(.bordered)
    }
}
```

- [ ] **Step 2: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WorthIt/Views/NumberPadView.swift
git commit -m "feat: add NumberPadView custom numeric keyboard"
```

---

### Task 7: WeightPresetsView

**Files:**
- Create: `WorthIt/Views/WeightPresetsView.swift`

- [ ] **Step 1: Create WeightPresetsView**

Create `WorthIt/Views/WeightPresetsView.swift`:

```swift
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
```

- [ ] **Step 2: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WorthIt/Views/WeightPresetsView.swift
git commit -m "feat: add WeightPresetsView with preset buttons and custom input"
```

---

### Task 8: HistorySheetView

**Files:**
- Create: `WorthIt/Views/HistorySheetView.swift`

- [ ] **Step 1: Create HistorySheetView**

Create `WorthIt/Views/HistorySheetView.swift`:

```swift
import SwiftUI
import SwiftData

struct HistorySheetView: View {
    @Query(sort: \ConversionRecord.timestamp, order: .reverse)
    private var records: [ConversionRecord]
    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView("暂无记录", systemImage: "clock")
                } else {
                    List {
                        ForEach(Array(records.prefix(50))) { record in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(String(format: "%.2f 元/\(record.weightUnit.displayName)", record.result))
                                        .font(.headline)
                                    Text("\(String(format: "%.1f", record.price))元 / \(Int(record.grams))g")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(record.timestamp, style: .relative)
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .onDelete(perform: deleteRecords)
                    }
                }
            }
            .navigationTitle("历史记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !records.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("清空", role: .destructive) {
                            clearAll()
                        }
                    }
                }
            }
        }
    }

    private func deleteRecords(at offsets: IndexSet) {
        let recordsToDelete = offsets.map { Array(records.prefix(50))[$0] }
        for record in recordsToDelete {
            context.delete(record)
        }
    }

    private func clearAll() {
        for record in records {
            context.delete(record)
        }
    }
}
```

- [ ] **Step 2: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WorthIt/Views/HistorySheetView.swift
git commit -m "feat: add HistorySheetView with delete and clear all"
```

---

### Task 9: SettingsView

**Files:**
- Create: `WorthIt/Views/SettingsView.swift`

- [ ] **Step 1: Create SettingsView**

Create `WorthIt/Views/SettingsView.swift`:

```swift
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
```

- [ ] **Step 2: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WorthIt/Views/SettingsView.swift
git commit -m "feat: add SettingsView for unit and weight preset configuration"
```

---

### Task 10: CalculatorView (Main Screen Assembly)

**Files:**
- Create: `WorthIt/Views/CalculatorView.swift`
- Delete: `WorthIt/ContentView.swift`

- [ ] **Step 1: Create CalculatorView**

Create `WorthIt/Views/CalculatorView.swift`:

```swift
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
                onUnitTap: { showUnitPicker = true }
            )

            Spacer()

            VStack(spacing: 12) {
                WeightPresetsView(
                    presets: settings.weightPresets,
                    selectedGrams: viewModel.selectedGrams,
                    isWeightInputMode: viewModel.isWeightInputMode,
                    onSelect: { grams in
                        viewModel.selectWeight(grams: grams)
                        autoSave()
                    },
                    onCustom: { viewModel.enterWeightInputMode() },
                    onConfirmCustom: {
                        viewModel.confirmCustomWeight()
                        autoSave()
                    },
                    customWeightText: viewModel.customWeightText
                )

                NumberPadView(
                    onDigit: { viewModel.appendDigit($0) },
                    onDecimal: { viewModel.appendDecimal() },
                    onDelete: { viewModel.deleteLast() },
                    onHistory: { showHistory = true }
                )
                .padding(.horizontal, 16)
            }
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
                    if viewModel.result != nil {
                        viewModel.selectWeight(grams: viewModel.selectedGrams ?? 0)
                    }
                }
            }
        }
    }

    private func autoSave() {
        if viewModel.result != nil {
            viewModel.saveRecord(context: context)
        }
    }
}
```

- [ ] **Step 2: Delete ContentView.swift**

Delete `WorthIt/ContentView.swift` — it's replaced by CalculatorView.

- [ ] **Step 3: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 4: Commit**

```bash
git add WorthIt/Views/CalculatorView.swift
git rm WorthIt/ContentView.swift
git commit -m "feat: add CalculatorView as main screen, remove ContentView"
```

---

### Task 11: Wire Up App Entry Point

**Files:**
- Modify: `WorthIt/WorthItApp.swift`

- [ ] **Step 1: Update WorthItApp with SwiftData and URL handling**

Replace `WorthIt/WorthItApp.swift` with:

```swift
import SwiftUI
import SwiftData

@main
struct WorthItApp: App {
    var body: some Scene {
        WindowGroup {
            CalculatorView()
        }
        .modelContainer(for: ConversionRecord.self)
    }
}
```

- [ ] **Step 2: Build and run in simulator**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WorthIt/WorthItApp.swift
git commit -m "feat: wire up SwiftData container and CalculatorView as root"
```

---

### Task 12: Update Widget

**Files:**
- Modify: `WorthItWidget/WorthItWidget.swift`

- [ ] **Step 1: Simplify widget to entry-point only**

Replace `WorthItWidget/WorthItWidget.swift` with:

```swift
import WidgetKit
import SwiftUI

struct WorthItEntry: TimelineEntry {
    let date: Date
}

struct WorthItProvider: TimelineProvider {
    func placeholder(in context: Context) -> WorthItEntry {
        WorthItEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (WorthItEntry) -> Void) {
        completion(WorthItEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WorthItEntry>) -> Void) {
        let entry = WorthItEntry(date: .now)
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

struct WorthItWidgetEntryView: View {
    var entry: WorthItProvider.Entry

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "scalemass")
                .font(.title)
                .foregroundStyle(.tint)

            Text("算一算")
                .font(.caption)
                .fontWeight(.medium)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct WorthItWidget: Widget {
    let kind: String = "WorthItWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WorthItProvider()) { entry in
            WorthItWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("贵不贵")
        .description("快速打开计算器")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    WorthItWidget()
} timeline: {
    WorthItEntry(date: .now)
}
```

- [ ] **Step 2: Add URL scheme to Info.plist**

In Xcode, go to WorthIt target → Info → URL Types. Add:
- Identifier: `com.worthit.app`
- URL Schemes: `worthit`

The widget already opens the app by default when tapped (StaticConfiguration behavior). No explicit deep link needed for the simple entry-point use case.

- [ ] **Step 3: Build to verify**

Run: `xcodebuild -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | tail -5`

Expected: BUILD SUCCEEDED

- [ ] **Step 4: Commit**

```bash
git add WorthItWidget/WorthItWidget.swift
git commit -m "feat: simplify widget to quick-entry button"
```

---

### Task 13: Final Integration Test

**Files:**
- No new files

- [ ] **Step 1: Run all unit tests**

Run: `xcodebuild test -project WorthIt.xcodeproj -scheme WorthIt -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | grep -E "(Test Suite|Passed|Failed)"`

Expected: All tests pass

- [ ] **Step 2: Run app in simulator and verify flow**

Launch app in simulator. Verify:
1. App opens to calculator screen
2. Type "12.8" on number pad → price shows in input area
3. Tap "250g" preset → result shows "25.6 元/斤"
4. Tap unit label → switch to 公斤 → result updates to "51.2 元/公斤"
5. Tap history → record appears in sheet
6. Tap settings gear → can change default unit and presets
7. Tap "自定义" → keyboard switches to weight mode → type "350" → confirm → result updates

- [ ] **Step 3: Verify widget**

Add widget to simulator home screen. Verify:
1. Widget shows scale icon + "算一算"
2. Tapping widget opens WorthIt app

- [ ] **Step 4: Final commit**

```bash
git add -A
git commit -m "chore: final integration verification complete"
```

---

## Summary

| Task | Component | Key Files |
|------|-----------|-----------|
| 1 | Project setup | directories, .gitignore |
| 2 | Data models | WeightUnit.swift, ConversionRecord.swift |
| 3 | User settings | UserSettings.swift |
| 4 | ViewModel + tests | CalculatorViewModel.swift, tests |
| 5 | Result display | ResultDisplayView.swift |
| 6 | Number pad | NumberPadView.swift |
| 7 | Weight presets | WeightPresetsView.swift |
| 8 | History sheet | HistorySheetView.swift |
| 9 | Settings view | SettingsView.swift |
| 10 | Main screen | CalculatorView.swift |
| 11 | App entry point | WorthItApp.swift |
| 12 | Widget | WorthItWidget.swift |
| 13 | Integration test | manual verification |
