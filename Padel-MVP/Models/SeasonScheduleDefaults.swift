import Foundation
import SwiftData

@Model
final class SeasonScheduleDefaults {
    var id: UUID
    var season: Season?
    var defaultNumberOfCourts: Int
    var defaultTimeSlots: [Date] // Ordered list of times (stored as Date, only time component used)

    init(
        id: UUID = UUID(),
        season: Season? = nil,
        defaultNumberOfCourts: Int = 4,
        defaultTimeSlots: [Date] = []
    ) {
        self.id = id
        self.season = season
        self.defaultNumberOfCourts = defaultNumberOfCourts
        self.defaultTimeSlots = defaultTimeSlots.isEmpty ? Self.createDefaultTimeSlots() : defaultTimeSlots
    }

    // Create default time slots: 6:30 PM, 7:45 PM, 9:00 PM
    static func createDefaultTimeSlots() -> [Date] {
        let calendar = Calendar.current
        let baseDate = Date()

        return [
            calendar.date(bySettingHour: 18, minute: 30, second: 0, of: baseDate)!,
            calendar.date(bySettingHour: 19, minute: 45, second: 0, of: baseDate)!,
            calendar.date(bySettingHour: 21, minute: 0, second: 0, of: baseDate)!
        ]
    }

    func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}
