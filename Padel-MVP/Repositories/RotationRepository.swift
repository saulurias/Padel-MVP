import Foundation
import SwiftData

@MainActor
class RotationRepository {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }

    // Read by DayGroup
    func fetchByDayGroup(_ dayGroup: DayGroup) throws -> [Rotation] {
        let dayGroupID = dayGroup.id
        let descriptor = FetchDescriptor<Rotation>(
            predicate: #Predicate { $0.dayGroup?.id == dayGroupID },
            sortBy: [SortDescriptor(\.rotationNumber)]
        )
        return try modelContext.fetch(descriptor)
    }

    // Read by ID
    func fetchByID(_ id: UUID) throws -> Rotation? {
        let descriptor = FetchDescriptor<Rotation>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    // Update
    func update(_ rotation: Rotation) throws {
        try modelContext.save()
    }

    // Delete
    func delete(_ rotation: Rotation) throws {
        modelContext.delete(rotation)
        try modelContext.save()
    }
}
