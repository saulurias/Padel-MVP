import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
class CategoryDetailViewModel {
    private let playerRepository: PlayerRepository
    private let categoryRepository: CategoryRepository

    var category: Category
    var players: [Player] = []
    var errorMessage: String?

    init(category: Category, playerRepository: PlayerRepository, categoryRepository: CategoryRepository) {
        self.category = category
        self.playerRepository = playerRepository
        self.categoryRepository = categoryRepository
    }

    func loadPlayers() {
        do {
            players = try playerRepository.fetchByCategory(category)
        } catch {
            errorMessage = "Failed to load players: \(error.localizedDescription)"
        }
    }

    func createPlayer(name: String, email: String, phoneNumber: String?, ranking: Int) {
        let player = Player(
            name: name,
            email: email,
            phoneNumber: phoneNumber,
            ranking: ranking,
            category: category
        )
        do {
            try playerRepository.create(player)
            loadPlayers()
        } catch {
            errorMessage = "Failed to create player: \(error.localizedDescription)"
        }
    }

    func updatePlayer(_ player: Player) {
        do {
            try playerRepository.update(player)
            loadPlayers()
        } catch {
            errorMessage = "Failed to update player: \(error.localizedDescription)"
        }
    }

    func deletePlayer(_ player: Player) {
        do {
            try playerRepository.delete(player)
            loadPlayers()
        } catch {
            errorMessage = "Failed to delete player: \(error.localizedDescription)"
        }
    }

    func updateCategory() {
        do {
            try categoryRepository.update(category)
        } catch {
            errorMessage = "Failed to update category: \(error.localizedDescription)"
        }
    }

    func updateCategoryColor(_ color: Color) {
        category.color = color
        updateCategory()
    }
}
