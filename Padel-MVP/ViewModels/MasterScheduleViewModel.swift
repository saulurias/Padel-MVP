import Foundation
import SwiftData

struct ScheduleGridCell: Identifiable {
    let id = UUID()
    let dayGroup: DayGroup
    let category: Category
    let players: [Player] // Ordered: player1, player2, player3, player4
    let completedRotations: Int

    var completionBadge: String {
        "\(completedRotations)/3"
    }

    var isComplete: Bool {
        completedRotations == 3
    }
}

@MainActor
@Observable
class MasterScheduleViewModel {
    private let modelContext: ModelContext
    private let season: Season
    private let seasonDefaultsRepository: SeasonScheduleDefaultsRepository
    private let overridesRepository: MatchdayScheduleOverridesRepository
    private let categoryRepository: CategoryRepository

    var selectedMatchdayNumber: Int = 1
    var seasonDefaults: SeasonScheduleDefaults?
    var matchdayOverrides: MatchdayScheduleOverrides?
    var errorMessage: String?

    // Grid data: [courtIndex][timeSlot] = cell
    var gridData: [Int: [Date: ScheduleGridCell]] = [:]
    var unassignedGroups: [ScheduleGridCell] = []

    // Category filter
    var selectedCategories: Set<UUID> = []
    var allCategories: [Category] = []

    init(
        season: Season,
        modelContext: ModelContext,
        seasonDefaultsRepository: SeasonScheduleDefaultsRepository,
        overridesRepository: MatchdayScheduleOverridesRepository,
        categoryRepository: CategoryRepository
    ) {
        self.season = season
        self.modelContext = modelContext
        self.seasonDefaultsRepository = seasonDefaultsRepository
        self.overridesRepository = overridesRepository
        self.categoryRepository = categoryRepository
    }

    func loadSchedule() {
        do {
            // Load season defaults
            seasonDefaults = try seasonDefaultsRepository.fetchOrCreate(for: season)

            // Load or create matchday overrides
            let defaultDate = Calendar.current.date(byAdding: .day, value: selectedMatchdayNumber - 1, to: Date()) ?? Date()
            matchdayOverrides = try overridesRepository.fetchOrCreate(
                season: season,
                matchdayNumber: selectedMatchdayNumber,
                defaultDate: defaultDate
            )

            // Load all categories
            allCategories = try categoryRepository.fetchBySeason(season)

            // Initialize category filter if empty
            if selectedCategories.isEmpty {
                selectedCategories = Set(allCategories.map { $0.id })
            }

            // Build grid
            buildGrid()
        } catch {
            errorMessage = "Failed to load schedule: \(error.localizedDescription)"
        }
    }

    private func buildGrid() {
        gridData = [:]
        unassignedGroups = []

        guard let defaults = seasonDefaults, let overrides = matchdayOverrides else {
            return
        }

        let effectiveCourts = overrides.effectiveNumberOfCourts(seasonDefaults: defaults)
        let effectiveTimeSlots = overrides.effectiveTimeSlots(seasonDefaults: defaults)

        // Gather all DayGroups for selected matchday across filtered categories
        for category in allCategories {
            // Skip if category not selected in filter
            if !selectedCategories.contains(category.id) {
                continue
            }

            // Find matching matchday
            guard let matchDay = category.matchDays.first(where: { $0.matchNumber == selectedMatchdayNumber }) else {
                continue
            }

            // Process each DayGroup
            for dayGroup in matchDay.dayGroups {
                // Fetch players
                let players = fetchPlayers(for: dayGroup)

                // Calculate completion
                let completed = countCompletedRotations(dayGroup)

                let cell = ScheduleGridCell(
                    dayGroup: dayGroup,
                    category: category,
                    players: players,
                    completedRotations: completed
                )

                // Check if assigned and still fits current settings
                if let courtIndex = dayGroup.courtIndex,
                   let timeSlot = dayGroup.timeSlot,
                   courtIndex >= 1 && courtIndex <= effectiveCourts,
                   effectiveTimeSlots.contains(where: { timeMatches($0, timeSlot) }) {
                    // Assigned and valid
                    if gridData[courtIndex] == nil {
                        gridData[courtIndex] = [:]
                    }
                    // Use the timeSlot from settings (matching time)
                    if let matchingSlot = effectiveTimeSlots.first(where: { timeMatches($0, timeSlot) }) {
                        gridData[courtIndex]?[matchingSlot] = cell
                    }
                } else {
                    // Unassigned or doesn't fit current settings
                    unassignedGroups.append(cell)
                }
            }
        }
    }

    func timeMatches(_ time1: Date, _ time2: Date) -> Bool {
        let calendar = Calendar.current
        let components1 = calendar.dateComponents([.hour, .minute], from: time1)
        let components2 = calendar.dateComponents([.hour, .minute], from: time2)
        return components1.hour == components2.hour && components1.minute == components2.minute
    }

    private func fetchPlayers(for dayGroup: DayGroup) -> [Player] {
        var players: [Player] = []
        let playerIDs = dayGroup.playerIDs

        let descriptor = FetchDescriptor<Player>()

        do {
            let allPlayers = try modelContext.fetch(descriptor)
            // Maintain order from playerIDs
            for playerID in playerIDs {
                if let player = allPlayers.first(where: { $0.id == playerID }) {
                    players.append(player)
                }
            }
        } catch {
            errorMessage = "Failed to fetch players: \(error.localizedDescription)"
        }

        return players
    }

    private func countCompletedRotations(_ dayGroup: DayGroup) -> Int {
        var count = 0
        for rotation in dayGroup.rotations {
            if let match = rotation.doublesMatch, match.isPlayed {
                count += 1
            }
        }
        return count
    }

    // MARK: - Assignment

    func assignDayGroup(_ dayGroup: DayGroup, courtIndex: Int, timeSlot: Date) {
        guard let overrides = matchdayOverrides else { return }

        // Check for conflicts
        if let existingCell = gridData[courtIndex]?[timeSlot] {
            errorMessage = "Conflict: Court \(courtIndex) at \(formatTime(timeSlot)) is already occupied by \(existingCell.category.name) Group \(existingCell.dayGroup.groupNumber)"
            return
        }

        dayGroup.courtIndex = courtIndex
        dayGroup.timeSlot = timeSlot
        dayGroup.matchDate = overrides.matchDate

        do {
            try modelContext.save()
            loadSchedule()
        } catch {
            errorMessage = "Failed to assign: \(error.localizedDescription)"
        }
    }

    func clearAssignment(_ dayGroup: DayGroup) {
        dayGroup.courtIndex = nil
        dayGroup.timeSlot = nil
        dayGroup.matchDate = nil

        do {
            try modelContext.save()
            loadSchedule()
        } catch {
            errorMessage = "Failed to clear assignment: \(error.localizedDescription)"
        }
    }

    func updateAssignment(_ dayGroup: DayGroup, courtIndex: Int, timeSlot: Date) {
        guard let overrides = matchdayOverrides else { return }

        // Check if it's the same slot
        let isSameSlot = courtIndex == dayGroup.courtIndex && timeMatches(timeSlot, dayGroup.timeSlot ?? Date())

        // Only check for conflicts if it's a different slot
        if !isSameSlot, let existingCell = gridData[courtIndex]?[timeSlot] {
            errorMessage = "Conflict: Court \(courtIndex) at \(formatTime(timeSlot)) is already occupied by \(existingCell.category.name) Group \(existingCell.dayGroup.groupNumber)"
            return
        }

        dayGroup.courtIndex = courtIndex
        dayGroup.timeSlot = timeSlot
        dayGroup.matchDate = overrides.matchDate

        do {
            try modelContext.save()
            loadSchedule()
        } catch {
            errorMessage = "Failed to update assignment: \(error.localizedDescription)"
        }
    }

    // MARK: - Helpers

    func effectiveNumberOfCourts() -> Int {
        guard let defaults = seasonDefaults, let overrides = matchdayOverrides else {
            return 4
        }
        return overrides.effectiveNumberOfCourts(seasonDefaults: defaults)
    }

    func effectiveTimeSlots() -> [Date] {
        guard let defaults = seasonDefaults, let overrides = matchdayOverrides else {
            return []
        }
        return overrides.effectiveTimeSlots(seasonDefaults: defaults).sorted { timeSlot1, timeSlot2 in
            let calendar = Calendar.current
            let hour1 = calendar.component(.hour, from: timeSlot1)
            let minute1 = calendar.component(.minute, from: timeSlot1)
            let hour2 = calendar.component(.hour, from: timeSlot2)
            let minute2 = calendar.component(.minute, from: timeSlot2)
            return hour1 < hour2 || (hour1 == hour2 && minute1 < minute2)
        }
    }

    func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    func toggleCategoryFilter(_ category: Category) {
        if selectedCategories.contains(category.id) {
            selectedCategories.remove(category.id)
        } else {
            selectedCategories.insert(category.id)
        }
        loadSchedule()
    }
}
