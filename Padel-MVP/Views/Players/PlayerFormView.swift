import SwiftUI
import SwiftData

struct PlayerFormView: View {
    @Environment(\.dismiss) private var dismiss
    let modelContainer: ModelContainer
    let onSave: (String, String, String?, Int) -> Void

    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phoneNumber: String = ""
    @State private var ranking: Int = 0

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

                Section("Ranking") {
                    Stepper("Ranking: \(ranking)", value: $ranking, in: 0...1000)
                }
            }
            .navigationTitle("New Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let phone = phoneNumber.isEmpty ? nil : phoneNumber
                        onSave(name, email, phone, ranking)
                        dismiss()
                    }
                    .disabled(name.isEmpty || email.isEmpty)
                }
            }
        }
    }
}
