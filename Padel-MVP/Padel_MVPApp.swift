//  Padel_MVPApp.swift
//  Padel-MVP
//
//  Created by Saul on 30/12/25.
//

import SwiftUI
import SwiftData

@main
struct Padel_MVPApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Season.self,
            Category.self,
            Player.self,
            MatchDay.self,
            DayGroup.self,
            Rotation.self,
            DoublesMatch.self,
            Adjustment.self,
            SeasonScheduleDefaults.self,
            MatchdayScheduleOverrides.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])

            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            SeasonsListView(modelContainer: sharedModelContainer)
                .task {
                    await seedIfNeeded()
                }
        }
        .modelContainer(sharedModelContainer)
    }

    @MainActor
    private func seedIfNeeded() async {
        let repository = SeasonRepository(modelContainer: sharedModelContainer)
        do {
            if try repository.isEmpty() {
                Self.seedData(container: sharedModelContainer)
            }
        } catch {
            print("Failed to check or seed data: \\ (error)")
        }
    }

    @MainActor
    private static func seedData(container: ModelContainer) {
        let context = container.mainContext

        // Create sample season
        let season1 = Season(
            name: "Spring 2025",
            startDate: Calendar.current.date(from: DateComponents(year: 2025, month: 3, day: 1))!,
            endDate: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 30)),
            isActive: true
        )

        let season2 = Season(
            name: "Fall 2024",
            startDate: Calendar.current.date(from: DateComponents(year: 2024, month: 9, day: 1))!,
            endDate: Calendar.current.date(from: DateComponents(year: 2024, month: 12, day: 31)),
            isActive: false
        )

        context.insert(season1)
        context.insert(season2)

        // Create sample categories for Spring 2025 with distinct colors
        let categoryA = Category(name: "Category A", level: "Advanced", season: season1, color: .blue)
        let categoryB = Category(name: "Category B", level: "Intermediate", season: season1, color: .green)
        let categoryC = Category(name: "Category C", level: "Beginner", season: season1, color: .orange)

        context.insert(categoryA)
        context.insert(categoryB)
        context.insert(categoryC)

        // Create 16 players for Category A (required for calendar generation)
        let playerNames = [
            "John Doe", "Jane Smith", "Mike Johnson", "Sarah Wilson",
            "Tom Brown", "Emily Davis", "Chris Martinez", "Lisa Anderson",
            "David Taylor", "Maria Garcia", "James Rodriguez", "Anna Lee",
            "Robert White", "Jessica Martinez", "Daniel Kim", "Laura Chen"
        ]

        for (index, name) in playerNames.enumerated() {
            let player = Player(
                name: name,
                email: "\(name.replacingOccurrences(of: " ", with: ".").lowercased())@example.com",
                phoneNumber: index % 2 == 0 ? "+123456789\(index)" : nil,
                category: categoryA
            )
            context.insert(player)
        }

        // Create 16 players for Category B (required for calendar generation)
        let playerNamesB = [
            "Carlos Ruiz", "Nina Patel", "Alex Turner", "Sofia Martinez",
            "Lucas Brown", "Emma Wilson", "Noah Garcia", "Olivia Davis",
            "Liam Rodriguez", "Ava Johnson", "Ethan Lopez", "Mia Anderson",
            "Mason Taylor", "Isabella Thomas", "Logan White", "Charlotte Moore"
        ]

        for (index, name) in playerNamesB.enumerated() {
            let player = Player(
                name: name,
                email: "\(name.replacingOccurrences(of: " ", with: ".").lowercased())@example.com",
                phoneNumber: index % 3 == 0 ? "+1234567\(index + 100)" : nil,
                category: categoryB
            )
            context.insert(player)
        }

        // Create 16 players for Category C (required for calendar generation)
        let playerNamesC = [
            "Ryan Clark", "Sophia Lewis", "Jacob Walker", "Amelia Hall",
            "William Allen", "Harper Young", "James King", "Evelyn Wright",
            "Benjamin Scott", "Abigail Green", "Henry Adams", "Emily Baker",
            "Alexander Nelson", "Elizabeth Hill", "Michael Ramirez", "Avery Campbell"
        ]

        for (index, name) in playerNamesC.enumerated() {
            let player = Player(
                name: name,
                email: "\(name.replacingOccurrences(of: " ", with: ".").lowercased())@example.com",
                phoneNumber: index % 2 == 1 ? "+1234567\(index + 200)" : nil,
                category: categoryC
            )
            context.insert(player)
        }

        do {
            try context.save()
            print("Seed data created successfully")

            // Generate calendars for all categories
            let calendarGenerator = CalendarGenerator(modelContext: context)

            // Generate calendar for Category A
            try calendarGenerator.generateCalendar(for: categoryA)
            print("Calendar generated for Category A")

            // Generate calendar for Category B
            try calendarGenerator.generateCalendar(for: categoryB)
            print("Calendar generated for Category B")

            // Generate calendar for Category C
            try calendarGenerator.generateCalendar(for: categoryC)
            print("Calendar generated for Category C")

        } catch {
            print("Failed to seed data or generate calendars: \(error)")
        }
    }
}

