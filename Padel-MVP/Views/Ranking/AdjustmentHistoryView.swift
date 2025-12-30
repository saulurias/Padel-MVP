import SwiftUI
import SwiftData

struct AdjustmentHistoryView: View {
    @Environment(\.modelContext) private var modelContext

    let player: Player
    let category: Category

    @State private var adjustments: [Adjustment] = []
    @State private var errorMessage: String?

    var totalAdjustment: Int {
        adjustments.reduce(0) { $0 + $1.value }
    }

    var body: some View {
        List {
            Section {
                HStack {
                    Text("Total Adjustment")
                        .fontWeight(.semibold)
                    Spacer()
                    Text(totalAdjustment >= 0 ? "+\(totalAdjustment)" : "\(totalAdjustment)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(totalAdjustment > 0 ? .green : totalAdjustment < 0 ? .red : .primary)
                }
            }

            if adjustments.isEmpty {
                Section {
                    Text("No adjustments yet")
                        .foregroundColor(.secondary)
                        .font(.subheadline)
                }
            } else {
                Section("History") {
                    ForEach(adjustments) { adjustment in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(adjustment.value >= 0 ? "+\(adjustment.value)" : "\(adjustment.value)")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(adjustment.value > 0 ? .green : .red)

                                Spacer()

                                Text(adjustment.createdAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Text(adjustment.reason)
                                .font(.subheadline)
                                .foregroundColor(.primary)

                            if let season = adjustment.season {
                                Text("Season: \(season.name)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: deleteAdjustments)
                }
            }
        }
        .navigationTitle("Adjustment History")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadAdjustments()
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") {
                errorMessage = nil
            }
        } message: {
            if let error = errorMessage {
                Text(error)
            }
        }
    }

    private func loadAdjustments() {
        let playerID = player.id
        let categoryID = category.id

        let descriptor = FetchDescriptor<Adjustment>(
            predicate: #Predicate {
                $0.player?.id == playerID && $0.category?.id == categoryID
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        do {
            adjustments = try modelContext.fetch(descriptor)
        } catch {
            errorMessage = "Failed to load adjustments: \(error.localizedDescription)"
        }
    }

    private func deleteAdjustments(at offsets: IndexSet) {
        for index in offsets {
            let adjustment = adjustments[index]
            modelContext.delete(adjustment)
        }

        do {
            try modelContext.save()
            loadAdjustments()
        } catch {
            errorMessage = "Failed to delete adjustment: \(error.localizedDescription)"
        }
    }
}
