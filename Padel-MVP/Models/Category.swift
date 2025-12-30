import Foundation
import SwiftData
import SwiftUI

@Model
final class Category {
    var id: UUID
    var name: String
    var level: String

    // Color stored as RGB components (0-1)
    var colorRed: Double
    var colorGreen: Double
    var colorBlue: Double

    var season: Season?

    @Relationship(deleteRule: .cascade, inverse: \Player.category)
    var players: [Player]

    @Relationship(deleteRule: .cascade, inverse: \MatchDay.category)
    var matchDays: [MatchDay]

    init(
        id: UUID = UUID(),
        name: String,
        level: String,
        season: Season? = nil,
        color: Color = .blue
    ) {
        self.id = id
        self.name = name
        self.level = level
        self.season = season

        // Extract RGB components from Color
        let uiColor = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        self.colorRed = Double(red)
        self.colorGreen = Double(green)
        self.colorBlue = Double(blue)

        self.players = []
        self.matchDays = []
    }

    // Helper to get SwiftUI Color
    var color: Color {
        get {
            Color(red: colorRed, green: colorGreen, blue: colorBlue)
        }
        set {
            let uiColor = UIColor(newValue)
            var red: CGFloat = 0
            var green: CGFloat = 0
            var blue: CGFloat = 0
            var alpha: CGFloat = 0
            uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

            self.colorRed = Double(red)
            self.colorGreen = Double(green)
            self.colorBlue = Double(blue)
        }
    }
}
