import SwiftUI
import SwiftData

struct CategoryFormView: View {
    @Environment(\.dismiss) private var dismiss
    let modelContainer: ModelContainer
    let onSave: (String, String, Color) -> Void

    @State private var name: String = ""
    @State private var level: String = "Beginner"
    @State private var selectedColor: Color = .blue

    let levels = ["Beginner", "Intermediate", "Advanced", "Pro"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Category Information") {
                    TextField("Category Name", text: $name)

                    Picker("Level", selection: $level) {
                        ForEach(levels, id: \.self) { level in
                            Text(level).tag(level)
                        }
                    }

                    ColorPicker("Category Color", selection: $selectedColor)
                }
            }
            .navigationTitle("New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, level, selectedColor)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
