import Foundation
import SwiftData

@MainActor
@Observable
class RankingViewModel {
    private let rankingCalculator: RankingCalculator
    private let category: Category

    var standings: [PlayerStanding] = []
    var errorMessage: String?
    var isLoading: Bool = false

    init(category: Category, rankingCalculator: RankingCalculator) {
        self.category = category
        self.rankingCalculator = rankingCalculator
    }

    func loadStandings() {
        isLoading = true
        errorMessage = nil

        do {
            standings = try rankingCalculator.calculateStandings(for: category)
        } catch {
            errorMessage = "Failed to calculate standings: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func refresh() {
        loadStandings()
    }
}
