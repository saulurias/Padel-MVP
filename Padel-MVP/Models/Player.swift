import Foundation
import SwiftData

@Model
final class Player {
    var id: UUID
    var name: String
    var email: String
    var phoneNumber: String?
    var ranking: Int

    var category: Category?

    init(
        id: UUID = UUID(),
        name: String,
        email: String,
        phoneNumber: String? = nil,
        ranking: Int = 0,
        category: Category? = nil
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.phoneNumber = phoneNumber
        self.ranking = ranking
        self.category = category
    }
}
