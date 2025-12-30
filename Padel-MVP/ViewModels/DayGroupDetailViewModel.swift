import Foundation
import SwiftData

@MainActor
@Observable
class DayGroupDetailViewModel {
    private let dayGroupRepository: DayGroupRepository

    var dayGroup: DayGroup
    var players: [Player] = []
    var errorMessage: String?

    init(dayGroup: DayGroup, dayGroupRepository: DayGroupRepository) {
        self.dayGroup = dayGroup
        self.dayGroupRepository = dayGroupRepository
    }

    func loadPlayers() {
        do {
            players = try dayGroupRepository.fetchPlayers(for: dayGroup)
        } catch {
            errorMessage = "Failed to load players: \(error.localizedDescription)"
        }
    }

    func updateCourtSlot(courtIndex: Int?, matchDate: Date?, timeSlot: Date?) {
        dayGroup.courtIndex = courtIndex
        dayGroup.matchDate = matchDate
        dayGroup.timeSlot = timeSlot

        do {
            try dayGroupRepository.update(dayGroup)
        } catch {
            errorMessage = "Failed to update court slot: \(error.localizedDescription)"
        }
    }

    func updateDayGroup() {
        do {
            try dayGroupRepository.update(dayGroup)
        } catch {
            errorMessage = "Failed to update group: \(error.localizedDescription)"
        }
    }
}
