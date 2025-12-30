import Foundation
import SwiftData

@MainActor
@Observable
class MatchDaysViewModel {
    private let matchDayRepository: MatchDayRepository
    private let calendarGenerator: CalendarGenerator

    var category: Category
    var matchDays: [MatchDay] = []
    var errorMessage: String?
    var isGenerating: Bool = false

    init(category: Category, matchDayRepository: MatchDayRepository, calendarGenerator: CalendarGenerator) {
        self.category = category
        self.matchDayRepository = matchDayRepository
        self.calendarGenerator = calendarGenerator
    }

    func loadMatchDays() {
        do {
            matchDays = try matchDayRepository.fetchByCategory(category)
        } catch {
            errorMessage = "Failed to load match days: \(error.localizedDescription)"
        }
    }

    func generateCalendar() {
        isGenerating = true
        errorMessage = nil

        do {
            try calendarGenerator.generateCalendar(for: category)
            loadMatchDays()
        } catch let error as CalendarGenerationError {
            errorMessage = error.message
        } catch {
            errorMessage = "Failed to generate calendar: \(error.localizedDescription)"
        }

        isGenerating = false
    }

    func deleteCalendar() {
        do {
            try calendarGenerator.deleteCalendar(for: category)
            loadMatchDays()
        } catch {
            errorMessage = "Failed to delete calendar: \(error.localizedDescription)"
        }
    }

    func hasCalendar() -> Bool {
        return calendarGenerator.hasCalendar(for: category)
    }
}
