import Foundation
import SwiftData

@MainActor
class SeasonScheduleDefaultsRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Fetch or create defaults for a season
    func fetchOrCreate(for season: Season) throws -> SeasonScheduleDefaults {
        let seasonID = season.id
        let descriptor = FetchDescriptor<SeasonScheduleDefaults>(
            predicate: #Predicate { $0.season?.id == seasonID }
        )

        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }

        // Create new defaults
        let defaults = SeasonScheduleDefaults(season: season)
        modelContext.insert(defaults)
        try modelContext.save()
        return defaults
    }

    // Update defaults
    func update(_ defaults: SeasonScheduleDefaults) throws {
        try modelContext.save()
    }
}
