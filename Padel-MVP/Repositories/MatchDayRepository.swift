import Foundation
import SwiftData

@MainActor
class MatchDayRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Read by Category
    func fetchByCategory(_ category: Category) throws -> [MatchDay] {
        let categoryID = category.id
        let descriptor = FetchDescriptor<MatchDay>(
            predicate: #Predicate { $0.category?.id == categoryID },
            sortBy: [SortDescriptor(\.matchNumber)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by ID
    func fetchByID(_ id: UUID) throws -> MatchDay? {
        let descriptor = FetchDescriptor<MatchDay>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Update
    func update(_ matchDay: MatchDay) throws {
        try modelContext.save()
    }

    // Delete
    func delete(_ matchDay: MatchDay) throws {
        modelContext.delete(matchDay)
        try modelContext.save()
    }
}
