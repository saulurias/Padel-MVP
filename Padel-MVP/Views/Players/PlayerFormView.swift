import SwiftUI
import SwiftData

struct PlayerFormView: View {
    @Environment(\.dismiss) private var dismiss
    let modelContainer: ModelContainer
    let onSave: (String, String?, String?) -> Void

    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phoneNumber: String = ""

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
                        let emailOpt = email.isEmpty ? nil : email
                        onSave(name, emailOpt, phone)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
