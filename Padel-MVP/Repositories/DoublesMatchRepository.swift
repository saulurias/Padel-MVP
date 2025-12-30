import Foundation
import SwiftData

enum ScoreValidationError: Error {
    case invalidScore(String)

    var message: String {
        switch self {
        case .invalidScore(let details):
            return details
        }
    }
}

@MainActor
class DoublesMatchRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Read by Rotation
    func fetchByRotation(_ rotation: Rotation) throws -> DoublesMatch? {
        let rotationID = rotation.id
        let descriptor = FetchDescriptor<DoublesMatch>(
            predicate: #Predicate { $0.rotation?.id == rotationID }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Read by ID
    func fetchByID(_ id: UUID) throws -> DoublesMatch? {
        let descriptor = FetchDescriptor<DoublesMatch>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Update match score
    func updateScore(_ match: DoublesMatch, scoreTeam1: Int?, scoreTeam2: Int?) throws {
        // Validate score if both are provided
        if let s1 = scoreTeam1, let s2 = scoreTeam2 {
            // One team must have 6
            guard s1 == 6 || s2 == 6 else {
                throw ScoreValidationError.invalidScore("Invalid score: One team must score 6 points. Provided: \(s1)-\(s2)")
            }

            // Winner has 6, loser has 0-5
            if s1 == 6 {
                guard s2 >= 0 && s2 <= 5 else {
                    throw ScoreValidationError.invalidScore("Invalid score: When Team 1 wins 6-\(s2), Team 2 score must be 0-5. Golden point rule applies at 5-5.")
                }
            } else if s2 == 6 {
                guard s1 >= 0 && s1 <= 5 else {
                    throw ScoreValidationError.invalidScore("Invalid score: When Team 2 wins \(s1)-6, Team 1 score must be 0-5. Golden point rule applies at 5-5.")
                }
            }

            // No ties allowed
            if s1 == s2 {
                throw ScoreValidationError.invalidScore("Invalid score: Ties are not allowed. Use golden point at 5-5.")
            }
        }

        match.scoreTeam1 = scoreTeam1
        match.scoreTeam2 = scoreTeam2
        try modelContext.save()
    }

    // Update
    func update(_ match: DoublesMatch) throws {
        try modelContext.save()
    }

    // Delete
    func delete(_ match: DoublesMatch) throws {
        modelContext.delete(match)
        try modelContext.save()
    }

    // Fetch players for a match
    func fetchPlayersForMatch(_ match: DoublesMatch) throws -> [UUID: Player] {
        var playerDict: [UUID: Player] = [:]

        let allPlayerIDs = [
            match.team1Player1ID,
            match.team1Player2ID,
            match.team2Player1ID,
            match.team2Player2ID
        ].compactMap { $0 }

        let descriptor = FetchDescriptor<Player>(
            predicate: #Predicate { player in
                allPlayerIDs.contains(player.id)
            }
        )

        let players = try modelContext.fetch(descriptor)
        for player in players {
            playerDict[player.id] = player
        }

        return playerDict
    }
}
