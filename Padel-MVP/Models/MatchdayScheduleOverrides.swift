import Foundation
import SwiftData

@Model
final class MatchdayScheduleOverrides {
    var id: UUID
    var season: Season?
    var matchdayNumber: Int // 1..5
    var matchDate: Date
    var numberOfCourtsOverride: Int? // nil means use season default
    var timeSlotsOverride: [Date]? // nil means use season default

    init(
        id: UUID = UUID(),
        season: Season? = nil,
        matchdayNumber: Int,
        matchDate: Date,
        numberOfCourtsOverride: Int? = nil,
        timeSlotsOverride: [Date]? = nil
    ) {
        self.id = id
        self.season = season
        self.matchdayNumber = matchdayNumber
        self.matchDate = matchDate
        self.numberOfCourtsOverride = numberOfCourtsOverride
        self.timeSlotsOverride = timeSlotsOverride
    }

    // Get effective values by falling back to season defaults
    func effectiveNumberOfCourts(seasonDefaults: SeasonScheduleDefaults) -> Int {
        return numberOfCourtsOverride ?? seasonDefaults.defaultNumberOfCourts
    }

    func effectiveTimeSlots(seasonDefaults: SeasonScheduleDefaults) -> [Date] {
        return timeSlotsOverride ?? seasonDefaults.defaultTimeSlots
    }

    func resetToDefaults() {
        numberOfCourtsOverride = nil
        timeSlotsOverride = nil
    }
}
