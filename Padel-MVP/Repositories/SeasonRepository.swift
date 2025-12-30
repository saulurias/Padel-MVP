import Foundation
import SwiftData

@MainActor
class SeasonRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Create
    func create(_ season: Season) throws {
        modelContext.insert(season)
        try modelContext.save()
    }

    // Read all
    func fetchAll() throws -> [Season] {
        let descriptor = FetchDescriptor<Season>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by ID
    func fetchByID(_ id: UUID) throws -> Season? {
        let descriptor = FetchDescriptor<Season>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Read active seasons
    func fetchActiveSeasons() throws -> [Season] {
        let descriptor = FetchDescriptor<Season>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Update
    func update(_ season: Season) throws {
        try modelContext.save()
    }

    // Delete
    func delete(_ season: Season) throws {
        modelContext.delete(season)
        try modelContext.save()
    }

    // Check if database is empty
    func isEmpty() throws -> Bool {
        let descriptor = FetchDescriptor<Season>()
        let count = try modelContext.fetchCount(descriptor)
        return count == 0
    }
}
