import Foundation
import SwiftData

@Model
final class Rotation {
    var id: UUID
    var rotationNumber: Int // 1, 2, or 3
    var dayGroup: DayGroup?

    @Relationship(deleteRule: .cascade, inverse: \DoublesMatch.rotation)
    var doublesMatch: DoublesMatch?

    init(
        id: UUID = UUID(),
        rotationNumber: Int,
        dayGroup: DayGroup? = nil
    ) {
        self.id = id
        self.rotationNumber = rotationNumber
        self.dayGroup = dayGroup
    }
}
