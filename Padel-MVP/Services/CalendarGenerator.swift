import Foundation
import SwiftData

enum CalendarGenerationError: Error {
    case invalidPlayerCount(Int)
    case categoryHasNoPlayers

    var message: String {
        switch self {
        case .invalidPlayerCount(let count):
            return "Category must have exactly 16 players. Current count: \(count)"
        case .categoryHasNoPlayers:
            return "Category has no players"
        }
    }
}

@MainActor
class CalendarGenerator {
    private let modelContext: ModelContext
    private let rotationGenerator: RotationGenerator

    // Fixed configuration for 5 rounds with 4 groups each
    // Each group contains 4 player indices
    private let roundsConfig: [[[Int]]] = [
        [[0,1,2,3], [4,5,6,7], [8,9,10,11], [12,13,14,15]],
        [[0,4,8,12], [1,5,9,13], [2,6,10,14], [3,7,11,15]],
        [[0,5,10,15], [1,4,11,14], [2,7,8,13], [3,6,9,12]],
        [[0,13,6,11], [1,7,10,12], [2,4,9,15], [3,5,8,14]],
        [[0,7,9,14], [1,6,8,15], [2,5,11,12], [3,4,10,13]]
    ]

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.rotationGenerator = RotationGenerator(modelContext: modelContext)
    }

    func generateCalendar(for category: Category) throws {
        // Validate exactly 16 players
        let players = category.players.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        guard !players.isEmpty else {
            throw CalendarGenerationError.categoryHasNoPlayers
        }
        guard players.count == 16 else {
            throw CalendarGenerationError.invalidPlayerCount(players.count)
        }

        // Clear existing match days if any
        for matchDay in category.matchDays {
            modelContext.delete(matchDay)
        }

        // Generate 5 match days with groups, rotations, and matches
        for (roundIndex, groupsConfig) in roundsConfig.enumerated() {
            let matchDay = MatchDay(
                matchNumber: roundIndex + 1,
                category: category
            )
            modelContext.insert(matchDay)

            // Generate 4 groups for this match day
            for (groupIndex, playerIndices) in groupsConfig.enumerated() {
                // Get player IDs based on indices
                let groupPlayerIDs = playerIndices.map { players[$0].id }

                let dayGroup = DayGroup(
                    groupNumber: groupIndex + 1,
                    matchDay: matchDay,
                    playerIDs: groupPlayerIDs
                )
                modelContext.insert(dayGroup)

                // Pre-generate 3 rotations and matches for this group
                try rotationGenerator.generateRotations(for: dayGroup)
            }
        }

        try modelContext.save()
    }

    func deleteCalendar(for category: Category) throws {
        for matchDay in category.matchDays {
            modelContext.delete(matchDay)
        }
        try modelContext.save()
    }

    func deleteCalendarCompletely(for category: Category, modelContext: ModelContext) throws {
        let categoryID = category.id

        // Delete all adjustments for this category
        let adjustmentDescriptor = FetchDescriptor<Adjustment>(
            predicate: #Predicate { $0.category?.id == categoryID }
        )
        let adjustments = try modelContext.fetch(adjustmentDescriptor)
        for adjustment in adjustments {
            modelContext.delete(adjustment)
        }

        // Delete all match days (cascade deletes groups, rotations, matches)
        for matchDay in category.matchDays {
            modelContext.delete(matchDay)
        }

        try modelContext.save()
    }

    func hasCalendar(for category: Category) -> Bool {
        return !category.matchDays.isEmpty
    }
}
