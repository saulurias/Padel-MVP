import Foundation
import SwiftData

@MainActor
@Observable
class MatchDayDetailViewModel {
    private let dayGroupRepository: DayGroupRepository
    private let matchDayRepository: MatchDayRepository

    var matchDay: MatchDay
    var dayGroups: [DayGroup] = []
    var errorMessage: String?

    init(matchDay: MatchDay, dayGroupRepository: DayGroupRepository, matchDayRepository: MatchDayRepository) {
        self.matchDay = matchDay
        self.dayGroupRepository = dayGroupRepository
        self.matchDayRepository = matchDayRepository
    }

    func loadDayGroups() {
        do {
            dayGroups = try dayGroupRepository.fetchByMatchDay(matchDay)
        } catch {
            errorMessage = "Failed to load groups: \(error.localizedDescription)"
        }
    }

    func updateMatchDay() {
        do {
            try matchDayRepository.update(matchDay)
        } catch {
            errorMessage = "Failed to update match day: \(error.localizedDescription)"
        }
    }

    func fetchPlayers(for dayGroup: DayGroup) -> [Player] {
        do {
            return try dayGroupRepository.fetchPlayers(for: dayGroup)
        } catch {
            errorMessage = "Failed to fetch players: \(error.localizedDescription)"
            return []
        }
    }
}
