import Foundation
import SwiftData

enum RotationGenerationError: Error {
    case invalidPlayerCount(Int)
    case dayGroupHasNoPlayers

    var message: String {
        switch self {
        case .invalidPlayerCount(let count):
            return "Group must have exactly 4 players. Current count: \(count)"
        case .dayGroupHasNoPlayers:
            return "Group has no players"
        }
    }
}

@MainActor
class RotationGenerator {
    private let modelContext: ModelContext

    // Rotation configurations
    // Each rotation defines two teams with player indices [0,1,2,3]
    // Format: [(team1Player1, team1Player2), (team2Player1, team2Player2)]
    private let rotationConfigs: [[(Int, Int)]] = [
        [(0, 1), (2, 3)], // Rotation 1: (0,1) vs (2,3)
        [(0, 2), (1, 3)], // Rotation 2: (0,2) vs (1,3)
        [(0, 3), (1, 2)]  // Rotation 3: (0,3) vs (1,2)
    ]

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func generateRotations(for dayGroup: DayGroup, forceRegenerate: Bool = false) throws {
        // Skip if rotations already exist (unless forcing regeneration)
        if !forceRegenerate && !dayGroup.rotations.isEmpty {
            return
        }

        // Validate exactly 4 players
        guard !dayGroup.playerIDs.isEmpty else {
            throw RotationGenerationError.dayGroupHasNoPlayers
        }
        guard dayGroup.playerIDs.count == 4 else {
            throw RotationGenerationError.invalidPlayerCount(dayGroup.playerIDs.count)
        }

        // Clear existing rotations if regenerating
        for rotation in dayGroup.rotations {
            modelContext.delete(rotation)
        }

        let playerIDs = dayGroup.playerIDs

        // Generate 3 rotations
        for (rotationIndex, config) in rotationConfigs.enumerated() {
            let rotation = Rotation(
                rotationNumber: rotationIndex + 1,
                dayGroup: dayGroup
            )
            modelContext.insert(rotation)

            // Extract team configurations
            let team1Config = config[0]
            let team2Config = config[1]

            // Create the doubles match
            let doublesMatch = DoublesMatch(
                rotation: rotation,
                team1Player1ID: playerIDs[team1Config.0],
                team1Player2ID: playerIDs[team1Config.1],
                team2Player1ID: playerIDs[team2Config.0],
                team2Player2ID: playerIDs[team2Config.1]
            )
            modelContext.insert(doublesMatch)
        }

        try modelContext.save()
    }

    func deleteRotations(for dayGroup: DayGroup) throws {
        for rotation in dayGroup.rotations {
            modelContext.delete(rotation)
        }
        try modelContext.save()
    }

    func hasRotations(for dayGroup: DayGroup) -> Bool {
        return !dayGroup.rotations.isEmpty
    }
}
