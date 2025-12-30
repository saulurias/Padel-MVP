import Foundation
import SwiftData

@MainActor
class RankingCalculator {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func calculateStandings(for category: Category) throws -> [PlayerStanding] {
        // Get all players in the category
        let players = category.players
        guard !players.isEmpty else {
            return []
        }

        // Initialize standings for all players
        var standingsDict: [UUID: PlayerStanding] = [:]
        for player in players {
            standingsDict[player.id] = PlayerStanding(player: player)
        }

        // Get all match days for this category
        let categoryID = category.id
        let matchDayDescriptor = FetchDescriptor<MatchDay>(
            predicate: #Predicate { $0.category?.id == categoryID }
        )
        let matchDays = try modelContext.fetch(matchDayDescriptor)

        // For each match day, get all day groups
        for matchDay in matchDays {
            let matchDayID = matchDay.id
            let dayGroupDescriptor = FetchDescriptor<DayGroup>(
                predicate: #Predicate { $0.matchDay?.id == matchDayID }
            )
            let dayGroups = try modelContext.fetch(dayGroupDescriptor)

            // For each day group, get all rotations
            for dayGroup in dayGroups {
                let dayGroupID = dayGroup.id
                let rotationDescriptor = FetchDescriptor<Rotation>(
                    predicate: #Predicate { $0.dayGroup?.id == dayGroupID }
                )
                let rotations = try modelContext.fetch(rotationDescriptor)

                // For each rotation, get the doubles match
                for rotation in rotations {
                    let rotationID = rotation.id
                    let matchDescriptor = FetchDescriptor<DoublesMatch>(
                        predicate: #Predicate { $0.rotation?.id == rotationID }
                    )
                    let matches = try modelContext.fetch(matchDescriptor)

                    // Process each match
                    for match in matches {
                        processMatch(match, standings: &standingsDict)
                    }
                }
            }
        }

        // Fetch and apply adjustments
        let adjustmentDescriptor = FetchDescriptor<Adjustment>(
            predicate: #Predicate { $0.category?.id == categoryID }
        )
        let adjustments = try modelContext.fetch(adjustmentDescriptor)

        // Group adjustments by player
        var adjustmentsByPlayer: [UUID: Int] = [:]
        for adjustment in adjustments {
            if let playerID = adjustment.player?.id {
                adjustmentsByPlayer[playerID, default: 0] += adjustment.value
            }
        }

        // Apply adjustments to standings
        for (playerID, totalAdjustment) in adjustmentsByPlayer {
            if var standing = standingsDict[playerID] {
                standing.adjustment = totalAdjustment
                standingsDict[playerID] = standing
            }
        }

        // Convert to array and sort
        let standings = Array(standingsDict.values)
        return standings.sorted(by: PlayerStanding.compare)
    }

    private func processMatch(_ match: DoublesMatch, standings: inout [UUID: PlayerStanding]) {
        // Only process played matches with valid scores
        guard match.isPlayed && match.isValidScore else {
            return
        }

        guard let scoreTeam1 = match.scoreTeam1,
              let scoreTeam2 = match.scoreTeam2,
              let team1Player1ID = match.team1Player1ID,
              let team1Player2ID = match.team1Player2ID,
              let team2Player1ID = match.team2Player1ID,
              let team2Player2ID = match.team2Player2ID else {
            return
        }

        // Determine winning team using score comparison (robust for any valid score)
        let team1Won = scoreTeam1 > scoreTeam2
        let team2Won = scoreTeam2 > scoreTeam1

        // Update Team 1 players
        if var standing1 = standings[team1Player1ID] {
            standing1.pointsFor += scoreTeam1
            standing1.pointsAgainst += scoreTeam2
            if team1Won {
                standing1.gamesWon += 1
            } else if team2Won {
                standing1.gamesLost += 1
            }
            standings[team1Player1ID] = standing1
        }

        if var standing2 = standings[team1Player2ID] {
            standing2.pointsFor += scoreTeam1
            standing2.pointsAgainst += scoreTeam2
            if team1Won {
                standing2.gamesWon += 1
            } else if team2Won {
                standing2.gamesLost += 1
            }
            standings[team1Player2ID] = standing2
        }

        // Update Team 2 players
        if var standing3 = standings[team2Player1ID] {
            standing3.pointsFor += scoreTeam2
            standing3.pointsAgainst += scoreTeam1
            if team2Won {
                standing3.gamesWon += 1
            } else if team1Won {
                standing3.gamesLost += 1
            }
            standings[team2Player1ID] = standing3
        }

        if var standing4 = standings[team2Player2ID] {
            standing4.pointsFor += scoreTeam2
            standing4.pointsAgainst += scoreTeam1
            if team2Won {
                standing4.gamesWon += 1
            } else if team1Won {
                standing4.gamesLost += 1
            }
            standings[team2Player2ID] = standing4
        }
    }
}
