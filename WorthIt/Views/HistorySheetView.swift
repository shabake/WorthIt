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
