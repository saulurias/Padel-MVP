import Foundation
import SwiftData

@MainActor
class AdjustmentRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Create
    func create(_ adjustment: Adjustment) throws {
        modelContext.insert(adjustment)
        try modelContext.save()
    }

    // Read by Player
    func fetchByPlayer(_ player: Player) throws -> [Adjustment] {
        let playerID = player.id
        let descriptor = FetchDescriptor<Adjustment>(
            predicate: #Predicate { $0.player?.id == playerID },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by Category
    func fetchByCategory(_ category: Category) throws -> [Adjustment] {
        let categoryID = category.id
        let descriptor = FetchDescriptor<Adjustment>(
            predicate: #Predicate { $0.category?.id == categoryID },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by Player and Category
    func fetchByPlayerAndCategory(_ player: Player, category: Category) throws -> [Adjustment] {
        let playerID = player.id
        let categoryID = category.id
        let descriptor = FetchDescriptor<Adjustment>(
            predicate: #Predicate {
                $0.player?.id == playerID && $0.category?.id == categoryID
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Calculate total adjustment for a player in a category
    func calculateTotalAdjustment(for player: Player, in category: Category) throws -> Int {
        let adjustments = try fetchByPlayerAndCategory(player, category: category)
        return adjustments.reduce(0) { $0 + $1.value }
    }

    // Delete
    func delete(_ adjustment: Adjustment) throws {
        modelContext.delete(adjustment)
        try modelContext.save()
    }

    // Update
    func update(_ adjustment: Adjustment) throws {
        try modelContext.save()
    }
}
