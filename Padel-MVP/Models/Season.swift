import Foundation
import SwiftData

@Model
final class Season {
    var id: UUID
    var name: String
    var startDate: Date
    var endDate: Date?
    var isActive: Bool

    @Relationship(deleteRule: .cascade, inverse: \Category.season)
    var categories: [Category]

    init(
        id: UUID = UUID(),
        name: String,
        startDate: Date,
        endDate: Date? = nil,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.isActive = isActive
        self.categories = []
    }
}
