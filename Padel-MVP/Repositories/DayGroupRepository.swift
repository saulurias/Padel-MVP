import Foundation
import SwiftData

@MainActor
class DayGroupRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Read by MatchDay
    func fetchByMatchDay(_ matchDay: MatchDay) throws -> [DayGroup] {
        let matchDayID = matchDay.id
        let descriptor = FetchDescriptor<DayGroup>(
            predicate: #Predicate { $0.matchDay?.id == matchDayID },
            sortBy: [SortDescriptor(\.groupNumber)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by ID
    func fetchByID(_ id: UUID) throws -> DayGroup? {
        let descriptor = FetchDescriptor<DayGroup>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Update
    func update(_ dayGroup: DayGroup) throws {
        try modelContext.save()
    }

    // Delete
    func delete(_ dayGroup: DayGroup) throws {
        modelContext.delete(dayGroup)
        try modelContext.save()
    }

    // Fetch players for a day group
    func fetchPlayers(for dayGroup: DayGroup) throws -> [Player] {
        let playerIDs = dayGroup.playerIDs
        let descriptor = FetchDescriptor<Player>(
            predicate: #Predicate { player in
                playerIDs.contains(player.id)
            },
            sortBy: [SortDescriptor(\.ranking)]
        )
        return try modelContext.fetch(descriptor)
    }
}
