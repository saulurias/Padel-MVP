import SwiftUI
import SwiftData

struct SeasonFormView: View {
    @Environment(\.dismiss) private var dismiss
    let modelContainer: ModelContainer
    let onSave: (String, Date, Date?, Bool) -> Void

    @State private var name: String = ""
    @State private var startDate: Date = Date()
    @State private var hasEndDate: Bool = false
    @State private var endDate: Date = Date()
    @State private var isActive: Bool = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Season Information") {
                    TextField("Season Name", text: $name)
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)

                    Toggle("Has End Date", isOn: $hasEndDate)
                    if hasEndDate {
                        DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                    }

                    Toggle("Active", isOn: $isActive)
                }
            }
            .navigationTitle("New Season")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, startDate, hasEndDate ? endDate : nil, isActive)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
