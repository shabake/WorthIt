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
