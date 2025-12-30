import Foundation
import SwiftData

@Model
final class Player {
    var id: UUID
    var name: String
    var email: String?
    var phoneNumber: String?

    var category: Category?

    init(
        id: UUID = UUID(),
        name: String,
        email: String? = nil,
        phoneNumber: String? = nil,
        category: Category? = nil
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.phoneNumber = phoneNumber
        self.category = category
    }
}
