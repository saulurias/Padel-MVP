import Foundation
import SwiftData

@MainActor
class MatchdayScheduleOverridesRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Fetch overrides for a specific season + matchday
    func fetch(season: Season, matchdayNumber: Int) throws -> MatchdayScheduleOverrides? {
        let seasonID = season.id
        let descriptor = FetchDescriptor<MatchdayScheduleOverrides>(
            predicate: #Predicate {
                $0.season?.id == seasonID && $0.matchdayNumber == matchdayNumber
            }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Create overrides
    func create(season: Season, matchdayNumber: Int, matchDate: Date) throws -> MatchdayScheduleOverrides {
        let overrides = MatchdayScheduleOverrides(
            season: season,
            matchdayNumber: matchdayNumber,
            matchDate: matchDate
        )
        modelContext.insert(overrides)
        try modelContext.save()
        return overrides
    }

    // Fetch or create
    func fetchOrCreate(season: Season, matchdayNumber: Int, defaultDate: Date) throws -> MatchdayScheduleOverrides {
        if let existing = try fetch(season: season, matchdayNumber: matchdayNumber) {
            return existing
        }
        return try create(season: season, matchdayNumber: matchdayNumber, matchDate: defaultDate)
    }

    // Update overrides
    func update(_ overrides: MatchdayScheduleOverrides) throws {
        try modelContext.save()
    }

    // Delete overrides
    func delete(_ overrides: MatchdayScheduleOverrides) throws {
        modelContext.delete(overrides)
        try modelContext.save()
    }
}
