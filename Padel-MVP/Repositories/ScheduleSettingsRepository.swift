import Foundation
import SwiftData

@MainActor
class ScheduleSettingsRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Fetch settings for a season (create if doesn't exist)
    func fetchOrCreate(for season: Season) throws -> MatchdayScheduleSettings {
        let seasonID = season.id
        let descriptor = FetchDescriptor<MatchdayScheduleSettings>(
            predicate: #Predicate { $0.season?.id == seasonID }
        )

        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }

        // Create default settings
        let settings = MatchdayScheduleSettings(
            season: season,
            numberOfCourts: 4,
            timeSlots: MatchdayScheduleSettings.defaultTimeSlots()
        )
        modelContext.insert(settings)
        try modelContext.save()
        return settings
    }

    // Update settings
    func update(_ settings: MatchdayScheduleSettings) throws {
        try modelContext.save()
    }
}
