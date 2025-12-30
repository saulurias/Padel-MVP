import Foundation
import SwiftData

@Model
final class MatchdayScheduleSettings {
    var id: UUID
    var season: Season?
    var numberOfCourts: Int
    // Store time slots as array of Date objects (using only time component)
    var timeSlots: [Date]

    init(
        id: UUID = UUID(),
        season: Season? = nil,
        numberOfCourts: Int = 4,
        timeSlots: [Date] = []
    ) {
        self.id = id
        self.season = season
        self.numberOfCourts = numberOfCourts
        self.timeSlots = timeSlots
    }

    // Helper to create default time slots if empty
    static func defaultTimeSlots() -> [Date] {
        let calendar = Calendar.current
        let baseDate = Date()

        return [
            calendar.date(bySettingHour: 18, minute: 30, second: 0, of: baseDate)!,
            calendar.date(bySettingHour: 19, minute: 45, second: 0, of: baseDate)!,
            calendar.date(bySettingHour: 21, minute: 0, second: 0, of: baseDate)!
        ]
    }

    func timeString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
