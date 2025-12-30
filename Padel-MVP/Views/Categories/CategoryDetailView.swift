import SwiftUI
import SwiftData

struct CategoryDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: CategoryDetailViewModel
    @State private var showingAddPlayer = false
    @State private var showingRegenerateConfirmation = false
    @State private var showingGenerateConfirmation = false
    @State private var calendarError: String?

    init(category: Category, modelContainer: ModelContainer) {
        let playerRepository = PlayerRepository(modelContainer: modelContainer)
        let categoryRepository = CategoryRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: CategoryDetailViewModel(
            category: category,
            playerRepository: playerRepository,
            categoryRepository: categoryRepository
        ))
    }

    var hasCalendar: Bool {
        !viewModel.category.matchDays.isEmpty
    }

    var canGenerateCalendar: Bool {
        viewModel.players.count == 16
    }

    var calendarStatusText: String {
        if hasCalendar {
            return "Calendar active (\(viewModel.category.matchDays.count) matchdays)"
        } else if viewModel.players.count < 16 {
            return "Need 16 players (current: \(viewModel.players.count))"
        } else if viewModel.players.count > 16 {
            return "Too many players (current: \(viewModel.players.count), max: 16)"
        } else {
            return "Ready to generate calendar"
        }
    }

    var calendarStatusColor: Color {
        if hasCalendar {
            return .green
        } else if canGenerateCalendar {
            return .blue
        } else {
            return .orange
        }
    }

    var body: some View {
        List {
            Section("Category Info") {
                HStack {
                    Text("Name")
                    Spacer()
                    Text(viewModel.category.name)
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Level")
                    Spacer()
                    Text(viewModel.category.level)
                        .foregroundColor(.secondary)
                }
                if let season = viewModel.category.season {
                    HStack {
                        Text("Season")
                        Spacer()
                        Text(season.name)
                            .foregroundColor(.secondary)
                    }
                }

                // Color picker
                ColorPicker("Category Color", selection: Binding(
                    get: { viewModel.category.color },
                    set: { newColor in
                        viewModel.updateCategoryColor(newColor)
                    }
                ))
            }

            Section("Calendar Management") {
                // Calendar Status
                HStack {
                    Image(systemName: hasCalendar ? "checkmark.circle.fill" : "exclamationmark.circle")
                        .foregroundColor(calendarStatusColor)
                    Text(calendarStatusText)
                        .font(.subheadline)
                    Spacer()
                }

                // View Calendar (if exists)
                if hasCalendar {
                    NavigationLink {
                        MatchDaysListView(category: viewModel.category, modelContainer: modelContext.container)
                    } label: {
                        HStack {
                            Image(systemName: "calendar")
                            Text("View Match Days")
                            Spacer()
                            Text("\(viewModel.category.matchDays.count) matchdays")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    // Regenerate Calendar (danger)
                    Button(role: .destructive) {
                        showingRegenerateConfirmation = true
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise.circle.fill")
                            Text("Regenerate Calendar")
                            Spacer()
                            Text("Danger")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                } else {
                    // Generate Calendar
                    Button {
                        if canGenerateCalendar {
                            showingGenerateConfirmation = true
                        } else {
                            calendarError = "Exactly 16 players required. Current: \(viewModel.players.count)"
                        }
                    } label: {
                        HStack {
                            Image(systemName: "calendar.badge.plus")
                            Text("Generate Calendar")
                            Spacer()
                        }
                    }
                    .disabled(!canGenerateCalendar)
                }
            }

            Section("Rankings") {
                NavigationLink {
                    RankingView(category: viewModel.category, modelContainer: modelContext.container)
                } label: {
                    HStack {
                        Image(systemName: "chart.bar.fill")
                        Text("View Rankings")
                        Spacer()
                        if !viewModel.players.isEmpty {
                            Text("\(viewModel.players.count) players")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            Section("Players") {
                if viewModel.players.isEmpty {
                    Text("No players yet")
                        .foregroundColor(.secondary)
                        .font(.subheadline)
                } else {
                    ForEach(viewModel.players) { player in
                        NavigationLink {
                            PlayerEditView(player: player, modelContainer: modelContext.container) {
                                // Refresh when returning
                                viewModel.loadPlayers()
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(player.name)
                                        .font(.headline)
                                    Spacer()
                                }
                                if let email = player.email {
                                    Text(email)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                if let phone = player.phoneNumber {
                                    Text(phone)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .onDelete(perform: deletePlayers)
                }
            }
        }
        .navigationTitle(viewModel.category.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddPlayer = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddPlayer) {
            PlayerFormView(modelContainer: modelContext.container) { name, email, phone in
                viewModel.createPlayer(name: name, email: email, phoneNumber: phone)
            }
        }
        .onAppear {
            viewModel.loadPlayers()
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
        .alert("Calendar Error", isPresented: .constant(calendarError != nil)) {
            Button("OK") {
                calendarError = nil
            }
        } message: {
            if let error = calendarError {
                Text(error)
            }
        }
        .alert("Generate Calendar?", isPresented: $showingGenerateConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Generate") {
                generateCalendar()
            }
        } message: {
            Text("This will create 5 matchdays with organized groups and rotations for all 16 players.")
        }
        .alert("Regenerate Calendar?", isPresented: $showingRegenerateConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Regenerate", role: .destructive) {
                regenerateCalendar()
            }
        } message: {
            Text("⚠️ WARNING: This will permanently delete all matchdays, groups, rotations, match scores, court assignments, and point adjustments.\n\nA new calendar will be generated from scratch.")
        }
    }

    private func deletePlayers(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deletePlayer(viewModel.players[index])
        }
    }

    private func generateCalendar() {
        let calendarGenerator = CalendarGenerator(modelContext: modelContext)
        do {
            try calendarGenerator.generateCalendar(for: viewModel.category)
            viewModel.loadPlayers() // Refresh to update view
        } catch let error as CalendarGenerationError {
            calendarError = error.message
        } catch {
            calendarError = "Failed to generate calendar: \(error.localizedDescription)"
        }
    }

    private func regenerateCalendar() {
        let calendarGenerator = CalendarGenerator(modelContext: modelContext)
        do {
            // Delete existing calendar and all related data
            try calendarGenerator.deleteCalendarCompletely(for: viewModel.category, modelContext: modelContext)

            // Generate new calendar
            try calendarGenerator.generateCalendar(for: viewModel.category)

            viewModel.loadPlayers() // Refresh to update view
        } catch let error as CalendarGenerationError {
            calendarError = error.message
        } catch {
            calendarError = "Failed to regenerate calendar: \(error.localizedDescription)"
        }
    }
}
