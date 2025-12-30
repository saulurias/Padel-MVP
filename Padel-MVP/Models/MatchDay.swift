import Foundation
import SwiftData

@Model
final class MatchDay {
    var id: UUID
    var matchNumber: Int
    var category: Category?

    @Relationship(deleteRule: .cascade, inverse: \DayGroup.matchDay)
    var dayGroups: [DayGroup]

    init(
        id: UUID = UUID(),
        matchNumber: Int,
        category: Category? = nil
    ) {
        self.id = id
        self.matchNumber = matchNumber
        self.category = category
        self.dayGroups = []
    }
}
