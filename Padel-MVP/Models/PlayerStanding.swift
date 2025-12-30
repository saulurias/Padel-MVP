import Foundation

struct PlayerStanding: Identifiable {
    let player: Player
    var pointsFor: Int = 0          // PF (from matches)
    var pointsAgainst: Int = 0      // PA
    var gamesWon: Int = 0           // GW
    var gamesLost: Int = 0          // GL
    var adjustment: Int = 0         // Manual adjustment

    var id: UUID {
        player.id
    }

    var adjustedPointsFor: Int {
        pointsFor + adjustment
    }

    var diff: Int {
        pointsFor - pointsAgainst
    }

    // For sorting - uses adjusted PF
    static func compare(_ lhs: PlayerStanding, _ rhs: PlayerStanding) -> Bool {
        // 1) Adjusted Points For (PF_adjusted) - descending
        if lhs.adjustedPointsFor != rhs.adjustedPointsFor {
            return lhs.adjustedPointsFor > rhs.adjustedPointsFor
        }

        // 2) Games Won (GW) - descending
        if lhs.gamesWon != rhs.gamesWon {
            return lhs.gamesWon > rhs.gamesWon
        }

        // 3) Diff - descending
        return lhs.diff > rhs.diff
    }
}
