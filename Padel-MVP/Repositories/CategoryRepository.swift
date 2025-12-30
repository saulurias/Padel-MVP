import Foundation
import SwiftData

@MainActor
class CategoryRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Create
    func create(_ category: Category) throws {
        modelContext.insert(category)
        try modelContext.save()
    }

    // Read all
    func fetchAll() throws -> [Category] {
        let descriptor = FetchDescriptor<Category>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by ID
    func fetchByID(_ id: UUID) throws -> Category? {
        let descriptor = FetchDescriptor<Category>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Read by Season
    func fetchBySeason(_ season: Season) throws -> [Category] {
        let seasonID = season.id
        let descriptor = FetchDescriptor<Category>(
            predicate: #Predicate { $0.season?.id == seasonID },
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Update
    func update(_ category: Category) throws {
        try modelContext.save()
    }

    // Delete
    func delete(_ category: Category) throws {
        modelContext.delete(category)
        try modelContext.save()
    }
}
