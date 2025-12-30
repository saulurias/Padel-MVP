import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
class SeasonDetailViewModel {
    private let categoryRepository: CategoryRepository
    private let seasonRepository: SeasonRepository

    var season: Season
    var categories: [Category] = []
    var errorMessage: String?

    init(season: Season, categoryRepository: CategoryRepository, seasonRepository: SeasonRepository) {
        self.season = season
        self.categoryRepository = categoryRepository
        self.seasonRepository = seasonRepository
    }

    func loadCategories() {
        do {
            categories = try categoryRepository.fetchBySeason(season)
        } catch {
            errorMessage = "Failed to load categories: \(error.localizedDescription)"
        }
    }

    func createCategory(name: String, level: String, color: Color = .blue) {
        let category = Category(
            name: name,
            level: level,
            season: season,
            color: color
        )
        do {
            try categoryRepository.create(category)
            loadCategories()
        } catch {
            errorMessage = "Failed to create category: \(error.localizedDescription)"
        }
    }

    func updateCategory(_ category: Category) {
        do {
            try categoryRepository.update(category)
            loadCategories()
        } catch {
            errorMessage = "Failed to update category: \(error.localizedDescription)"
        }
    }

    func deleteCategory(_ category: Category) {
        do {
            try categoryRepository.delete(category)
            loadCategories()
        } catch {
            errorMessage = "Failed to delete category: \(error.localizedDescription)"
        }
    }

    func updateSeason() {
        do {
            try seasonRepository.update(season)
        } catch {
            errorMessage = "Failed to update season: \(error.localizedDescription)"
        }
    }
}
