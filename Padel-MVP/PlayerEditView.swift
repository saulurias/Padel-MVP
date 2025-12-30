import SwiftUI
import SwiftData

struct PlayerEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let modelContainer: ModelContainer
    @Bindable var player: Player
    let onSave: (() -> Void)?

    @State private var name: String
    @State private var email: String
    @State private var phoneNumber: String

    init(player: Player, modelContainer: ModelContainer, onSave: (() -> Void)? = nil) {
        self.player = player
        self.modelContainer = modelContainer
        self.onSave = onSave
        _name = State(initialValue: player.name)
        _email = State(initialValue: player.email ?? "")
        _phoneNumber = State(initialValue: player.phoneNumber ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Player Information") {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("Phone Number (Optional)", text: $phoneNumber)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                }
            }
            .navigationTitle("Edit Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func saveChanges() {
        // Update the player model
        player.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        player.email = trimmedEmail.isEmpty ? nil : trimmedEmail
        let trimmedPhone = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        player.phoneNumber = trimmedPhone.isEmpty ? nil : trimmedPhone

        // Persist using SwiftData
        do {
            try modelContext.save()
            onSave?()
            dismiss()
        } catch {
            // In a production app, present an error. For now, just print.
            print("Failed to save player changes: \(error)")
        }
    }
}

#if DEBUG
import SwiftData
struct PlayerEditView_Previews: PreviewProvider {
    static var previews: some View {
        // Minimal preview with an in-memory model container
        let schema = Schema([Player.self, Category.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        let context = container.mainContext

        let category = Category(name: "Category A", level: "Advanced", season: nil, color: .blue)
        let player = Player(name: "Jane Smith", email: "jane@example.com", phoneNumber: "+123456789", category: category)
        context.insert(category)
        context.insert(player)
        try! context.save()

        return PlayerEditView(player: player, modelContainer: container)
            .modelContainer(container)
    }
}
#endif

