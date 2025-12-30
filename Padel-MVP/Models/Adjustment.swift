import Foundation
import SwiftData

@Model
final class Adjustment {
    var id: UUID
    var player: Player?
    var category: Category?
    var season: Season?
    var value: Int
    var reason: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        player: Player? = nil,
        category: Category? = nil,
        season: Season? = nil,
        value: Int,
        reason: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.player = player
        self.category = category
        self.season = season
        self.value = value
        self.reason = reason
        self.createdAt = createdAt
    }
}
