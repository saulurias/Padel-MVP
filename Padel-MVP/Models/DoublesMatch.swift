import Foundation
import SwiftData

@Model
final class DoublesMatch {
    var id: UUID
    var rotation: Rotation?

    // Team 1 players (store IDs)
    var team1Player1ID: UUID?
    var team1Player2ID: UUID?

    // Team 2 players (store IDs)
    var team2Player1ID: UUID?
    var team2Player2ID: UUID?

    // Scores (nil means not played yet)
    var scoreTeam1: Int?
    var scoreTeam2: Int?

    init(
        id: UUID = UUID(),
        rotation: Rotation? = nil,
        team1Player1ID: UUID? = nil,
        team1Player2ID: UUID? = nil,
        team2Player1ID: UUID? = nil,
        team2Player2ID: UUID? = nil,
        scoreTeam1: Int? = nil,
        scoreTeam2: Int? = nil
    ) {
        self.id = id
        self.rotation = rotation
        self.team1Player1ID = team1Player1ID
        self.team1Player2ID = team1Player2ID
        self.team2Player1ID = team2Player1ID
        self.team2Player2ID = team2Player2ID
        self.scoreTeam1 = scoreTeam1
        self.scoreTeam2 = scoreTeam2
    }

    // Helper properties
    var isPlayed: Bool {
        scoreTeam1 != nil && scoreTeam2 != nil
    }

    var isValidScore: Bool {
        guard let s1 = scoreTeam1, let s2 = scoreTeam2 else { return false }

        // One team must have 6
        guard s1 == 6 || s2 == 6 else { return false }

        // Winner has 6, loser has 0-5
        if s1 == 6 {
            return s2 >= 0 && s2 <= 5
        } else {
            return s1 >= 0 && s1 <= 5
        }
    }

    var winningTeam: Int? {
        guard isPlayed && isValidScore else { return nil }
        guard let s1 = scoreTeam1, let s2 = scoreTeam2 else { return nil }

        if s1 == 6 { return 1 }
        if s2 == 6 { return 2 }
        return nil
    }
}
