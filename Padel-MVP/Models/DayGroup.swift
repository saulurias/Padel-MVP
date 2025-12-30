import Foundation
import SwiftData

@Model
final class DayGroup {
    var id: UUID
    var groupNumber: Int
    var matchDay: MatchDay?

    // Store player IDs to reference players (ordered: player1, player2, player3, player4)
    var playerIDs: [UUID]

    // Court slot information (scheduling)
    var matchDate: Date?
    var timeSlot: Date? // Time-only, stored as Date but only time component used
    var courtIndex: Int? // 1-based court number

    @Relationship(deleteRule: .cascade, inverse: \Rotation.dayGroup)
    var rotations: [Rotation]

    init(
        id: UUID = UUID(),
        groupNumber: Int,
        matchDay: MatchDay? = nil,
        playerIDs: [UUID] = [],
        matchDate: Date? = nil,
        timeSlot: Date? = nil,
        courtIndex: Int? = nil
    ) {
        self.id = id
        self.groupNumber = groupNumber
        self.matchDay = matchDay
        self.playerIDs = playerIDs
        self.matchDate = matchDate
        self.timeSlot = timeSlot
        self.courtIndex = courtIndex
        self.rotations = []
    }

    // Helper to check if court slot is assigned
    var isCourtSlotAssigned: Bool {
        matchDate != nil && timeSlot != nil && courtIndex != nil
    }

    // Helper to check if rotations are generated
    var hasRotations: Bool {
        return !rotations.isEmpty
    }
}
