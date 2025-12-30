import SwiftUI
import SwiftData

struct AdjustmentFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let player: Player
    let category: Category
    let onSave: () -> Void

    @State private var value: String = ""
    @State private var reason: String = ""
    @State private var isPositive: Bool = true

    var adjustmentValue: Int {
        let intValue = Int(value) ?? 0
        return isPositive ? intValue : -intValue
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Player") {
                    Text(player.name)
                        .font(.headline)
                }

                Section("Adjustment") {
                    Picker("Type", selection: $isPositive) {
                        Text("Add Points (+)").tag(true)
                        Text("Subtract Points (−)").tag(false)
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Text(isPositive ? "+" : "−")
                            .font(.title2)
                            .foregroundColor(isPositive ? .green : .red)
                            .frame(width: 30)

                        TextField("Points", text: $value)
                            .keyboardType(.numberPad)
                            .font(.title2)
                            .multilineTextAlignment(.leading)
                    }

                    if let intValue = Int(value), intValue > 0 {
                        Text("Adjustment: \(isPositive ? "+" : "")\(adjustmentValue) points")
                            .font(.caption)
                            .foregroundColor(isPositive ? .green : .red)
                    }
                }

                Section("Reason") {
                    TextEditor(text: $reason)
                        .frame(minHeight: 80)
                }

                Section {
                    Text("This adjustment will affect the player's Points For (PF) in the rankings.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Adjust Points")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveAdjustment()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private var canSave: Bool {
        guard let intValue = Int(value), intValue > 0 else {
            return false
        }
        return !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func saveAdjustment() {
        let adjustment = Adjustment(
            player: player,
            category: category,
            season: category.season,
            value: adjustmentValue,
            reason: reason.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        modelContext.insert(adjustment)
        do {
            try modelContext.save()
            onSave()
            dismiss()
        } catch {
            print("Failed to save adjustment: \(error)")
        }
    }
}
