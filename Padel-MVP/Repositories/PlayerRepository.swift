import Foundation
import SwiftData

@MainActor
class PlayerRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Create
    func create(_ player: Player) throws {
        modelContext.insert(player)
        try modelContext.save()
    }

    // Read all
    func fetchAll() throws -> [Player] {
        let descriptor = FetchDescriptor<Player>(
            sortBy: [SortDescriptor(\.ranking), SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by ID
    func fetchByID(_ id: UUID) throws -> Player? {
        let descriptor = FetchDescriptor<Player>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Read by Category
    func fetchByCategory(_ category: Category) throws -> [Player] {
        let categoryID = category.id
        let descriptor = FetchDescriptor<Player>(
            predicate: #Predicate { $0.category?.id == categoryID },
            sortBy: [SortDescriptor(\.ranking), SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Update
    func update(_ player: Player) throws {
        try modelContext.save()
    }

    // Delete
    func delete(_ player: Player) throws {
        modelContext.delete(player)
        try modelContext.save()
    }
}
