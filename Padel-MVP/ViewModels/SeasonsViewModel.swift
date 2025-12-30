import Foundation
import SwiftData

@MainActor
@Observable
class SeasonsViewModel {
    private let repository: SeasonRepository

    var seasons: [Season] = []
    var errorMessage: String?

    init(repository: SeasonRepository) {
        self.repository = repository
    }

    func loadSeasons() {
        do {
            seasons = try repository.fetchAll()
        } catch {
            errorMessage = "Failed to load seasons: \(error.localizedDescription)"
        }
    }

    func createSeason(name: String, startDate: Date, endDate: Date?, isActive: Bool) {
        let season = Season(
            name: name,
            startDate: startDate,
            endDate: endDate,
            isActive: isActive
        )
        do {
            try repository.create(season)
            loadSeasons()
        } catch {
            errorMessage = "Failed to create season: \(error.localizedDescription)"
        }
    }

    func updateSeason(_ season: Season) {
        do {
            try repository.update(season)
            loadSeasons()
        } catch {
            errorMessage = "Failed to update season: \(error.localizedDescription)"
        }
    }

    func deleteSeason(_ season: Season) {
        do {
            try repository.delete(season)
            loadSeasons()
        } catch {
            errorMessage = "Failed to delete season: \(error.localizedDescription)"
        }
    }
}
