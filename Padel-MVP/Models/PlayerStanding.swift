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

    // Adjusted differential: includes adjustments in the calculation
    // Note: Adjustments affect ranking order, applied to pointsFor in all criteria
    var adjustedDiff: Int {
        adjustedPointsFor - pointsAgainst
    }

    // Ranking criteria (in order):
    // 1. More adjusted pointsFor (descending)
    // 2. Higher adjusted point differential (descending)
    // 3. More gamesWon (descending)
    // 4. Lower player.ranking as final tie-breaker (ascending)
    static func compare(_ lhs: PlayerStanding, _ rhs: PlayerStanding) -> Bool {
        // 1) Adjusted Points For - descending
        if lhs.adjustedPointsFor != rhs.adjustedPointsFor {
            return lhs.adjustedPointsFor > rhs.adjustedPointsFor
        }

        // 2) Adjusted Point Differential - descending
        if lhs.adjustedDiff != rhs.adjustedDiff {
            return lhs.adjustedDiff > rhs.adjustedDiff
        }

        // 3) Games Won - descending
        if lhs.gamesWon != rhs.gamesWon {
            return lhs.gamesWon > rhs.gamesWon
        }

        // 4) Player ranking - ascending (lower ranking number = higher priority)
        return lhs.player.ranking < rhs.player.ranking
    }
}
