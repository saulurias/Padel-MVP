import SwiftUI
import SwiftData

struct DayGroupDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DayGroupDetailViewModel
    @State private var rotationsViewModel: RotationsViewModel

    @State private var courtIndex: Int
    @State private var matchDate: Date
    @State private var timeSlot: Date
    // Canonical time slots for this matchday (same source as MasterSchedule)
    @State private var effectiveTimeSlots: [Date] = []

    init(dayGroup: DayGroup, modelContainer: ModelContainer) {
        let dayGroupRepository = DayGroupRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: DayGroupDetailViewModel(
            dayGroup: dayGroup,
            dayGroupRepository: dayGroupRepository
        ))

        // Initialize rotations view model
        let rotationRepository = RotationRepository(modelContainer: modelContainer)
        let doublesMatchRepository = DoublesMatchRepository(modelContainer: modelContainer)
        let rotationGenerator = RotationGenerator(modelContext: modelContainer.mainContext)
        _rotationsViewModel = State(initialValue: RotationsViewModel(
            dayGroup: dayGroup,
            rotationRepository: rotationRepository,
            doublesMatchRepository: doublesMatchRepository,
            rotationGenerator: rotationGenerator,
            dayGroupRepository: dayGroupRepository
        ))

        // Initialize form fields
        _courtIndex = State(initialValue: dayGroup.courtIndex ?? 1)
        _matchDate = State(initialValue: dayGroup.matchDate ?? Date())
        _timeSlot = State(initialValue: dayGroup.timeSlot ?? Date())
    }

    var body: some View {
        List {
            Section("Players") {
                ForEach(viewModel.players, id: \.id) { player in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(player.name)
                            .font(.headline)
                        if let phone = player.phoneNumber, !phone.isEmpty {
                            Text(phone)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            Section("Court Slot Assignment") {
                if viewModel.dayGroup.isCourtSlotAssigned {
                    HStack {
                        Text("Court")
                        Spacer()
                        if let courtIdx = viewModel.dayGroup.courtIndex {
                            Text("Court \(courtIdx)")
                                .foregroundColor(.secondary)
                        }
                    }
                    HStack {
                        Text("Match Date")
                        Spacer()
                        if let date = viewModel.dayGroup.matchDate {
                            Text(date.formatted(date: .abbreviated, time: .omitted))
                                .foregroundColor(.secondary)
                        }
                    }
                    HStack {
                        Text("Time Slot")
                        Spacer()
                        if let time = viewModel.dayGroup.timeSlot {
                            Text(time.formatted(date: .omitted, time: .shortened))
                                .foregroundColor(.secondary)
                        }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Not assigned")
                            .foregroundColor(.secondary)
                            .font(.subheadline)

                        Text("Court assignments are managed from the Master Schedule.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Text("To change court/time, use the Master Schedule screen.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // Show rotations inline
            if rotationsViewModel.rotations.isEmpty {
                Section("Rotations & Matches") {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)

                        Text("No rotations found")
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        Text("Rotations should have been created automatically when the calendar was generated.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            } else {
                ForEach(rotationsViewModel.rotations) { rotation in
                    if let match = rotationsViewModel.fetchMatch(for: rotation) {
                        Section {
                            InlineRotationMatchCard(
                                rotation: rotation,
                                match: match,
                                viewModel: rotationsViewModel
                            )
                        } header: {
                            HStack {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                Text("Rotation \(rotation.rotationNumber)")
                                if match.isPlayed {
                                    Spacer()
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Group \(viewModel.dayGroup.groupNumber)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.loadPlayers()
            rotationsViewModel.loadRotations()
            loadScheduleSettingsAndNormalizeSlot()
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
    }

    private func loadScheduleSettingsAndNormalizeSlot() {
        // Derive matchdayNumber from the DayGroup relationship
        guard let matchdayNumber = viewModel.dayGroup.matchDay?.matchNumber,
              let season = viewModel.dayGroup.matchDay?.category?.season else {
            return
        }

        do {
            let defaultsRepo = SeasonScheduleDefaultsRepository(modelContainer: modelContext.container)
            let overridesRepo = MatchdayScheduleOverridesRepository(modelContainer: modelContext.container)

            let defaults = try defaultsRepo.fetchOrCreate(for: season)
            let defaultDate = Calendar.current.date(byAdding: .day, value: matchdayNumber - 1, to: Date()) ?? Date()
            let overrides = try overridesRepo.fetchOrCreate(
                season: season,
                matchdayNumber: matchdayNumber,
                defaultDate: defaultDate
            )

            // Force matchDate to match overrides (MasterSchedule does this too)
            matchDate = overrides.matchDate

            let slots = overrides.effectiveTimeSlots(seasonDefaults: defaults)
            effectiveTimeSlots = slots.sorted { a, b in
                let cal = Calendar.current
                let ha = cal.component(.hour, from: a)
                let ma = cal.component(.minute, from: a)
                let hb = cal.component(.hour, from: b)
                let mb = cal.component(.minute, from: b)
                return ha < hb || (ha == hb && ma < mb)
            }

            // Normalize currently-selected time slot to canonical slot instance
            if let canonical = effectiveTimeSlots.first(where: { timeMatches($0, timeSlot) }) {
                timeSlot = canonical
            } else if let first = effectiveTimeSlots.first {
                // If current stored time isn't in settings, default to first slot so MasterSchedule can place it.
                timeSlot = first
            }

            // (Optional) Normalize court index range to effective courts
            let effectiveCourts = overrides.effectiveNumberOfCourts(seasonDefaults: defaults)
            courtIndex = min(max(courtIndex, 1), effectiveCourts)

        } catch {
            // Keep UI usable; will fall back to DatePicker.
            viewModel.errorMessage = "Failed to load matchday settings: \(error.localizedDescription)"
        }
    }

    private func timeMatches(_ time1: Date, _ time2: Date) -> Bool {
        let calendar = Calendar.current
        let components1 = calendar.dateComponents([.hour, .minute], from: time1)
        let components2 = calendar.dateComponents([.hour, .minute], from: time2)
        return components1.hour == components2.hour && components1.minute == components2.minute
    }
}

// MARK: - Inline Rotation Match Card

struct InlineRotationMatchCard: View {
    let rotation: Rotation
    let match: DoublesMatch
    let viewModel: RotationsViewModel

    @State private var showingScorePicker: Bool = false

    var body: some View {
        VStack(spacing: 12) {
            // Teams with scores
            let playerDict = viewModel.fetchPlayersForMatch(match)

            // Team 1
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let p1ID = match.team1Player1ID, let p1 = playerDict[p1ID] {
                        Text(p1.name)
                            .font(.subheadline)
                    }
                    if let p2ID = match.team1Player2ID, let p2 = playerDict[p2ID] {
                        Text(p2.name)
                            .font(.subheadline)
                    }
                }
                Spacer()
                if let score = match.scoreTeam1 {
                    Text("\(score)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(match.winningTeam == 1 ? .green : .primary)
                } else {
                    Text("-")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(match.winningTeam == 1 ? Color.green.opacity(0.1) : Color.gray.opacity(0.05))
            )

            Text("vs")
                .font(.caption)
                .foregroundColor(.secondary)

            // Team 2
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let p1ID = match.team2Player1ID, let p1 = playerDict[p1ID] {
                        Text(p1.name)
                            .font(.subheadline)
                    }
                    if let p2ID = match.team2Player2ID, let p2 = playerDict[p2ID] {
                        Text(p2.name)
                            .font(.subheadline)
                    }
                }
                Spacer()
                if let score = match.scoreTeam2 {
                    Text("\(score)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(match.winningTeam == 2 ? .green : .primary)
                } else {
                    Text("-")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(match.winningTeam == 2 ? Color.green.opacity(0.1) : Color.gray.opacity(0.05))
            )

            // Score input button
            Button {
                showingScorePicker = true
            } label: {
                HStack {
                    Image(systemName: match.isPlayed ? "pencil" : "plus.circle")
                    Text(match.isPlayed ? "Edit Score" : "Enter Score")
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(8)
            }
        }
        .sheet(isPresented: $showingScorePicker) {
            ImprovedScorePickerView(match: match, viewModel: viewModel)
        }
    }
}

// MARK: - Improved Score Picker

struct ImprovedScorePickerView: View {
    @Environment(\.dismiss) private var dismiss
    let match: DoublesMatch
    let viewModel: RotationsViewModel

    @State private var scoreTeam1Text: String = ""
    @State private var scoreTeam2Text: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        Text("One set only, max score 6")
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        Text("Valid scores: 6-0, 6-1, 6-2, 6-3, 6-4, 6-5")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text("Golden point at 5-5 (no ties allowed)")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .italic()
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 8)
                }

                Section("Team 1 Score") {
                    TextField("", text: $scoreTeam1Text)
                        .keyboardType(.numberPad)
                        .font(.title)
                        .multilineTextAlignment(.center)
                }

                Section("Team 2 Score") {
                    TextField("", text: $scoreTeam2Text)
                        .keyboardType(.numberPad)
                        .font(.title)
                        .multilineTextAlignment(.center)
                }

                if let s1 = Int(scoreTeam1Text), let s2 = Int(scoreTeam2Text) {
                    Section {
                        Text("\(s1) - \(s2)")
                            .font(.system(size: 44, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundColor(determineWinner(s1: s1, s2: s2))
                    }
                }
            }
            .navigationTitle("Enter Score")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveScore()
                    }
                    .disabled(!canSave)
                }
            }
            .onAppear {
                if let s1 = match.scoreTeam1 {
                    scoreTeam1Text = "\(s1)"
                }
                if let s2 = match.scoreTeam2 {
                    scoreTeam2Text = "\(s2)"
                }
            }
        }
    }

    private var canSave: Bool {
        guard let s1 = Int(scoreTeam1Text), let s2 = Int(scoreTeam2Text) else {
            return false
        }
        return s1 >= 0 && s1 <= 6 && s2 >= 0 && s2 <= 6
    }

    private func determineWinner(s1: Int, s2: Int) -> Color {
        if s1 > s2 {
            return .green
        } else if s2 > s1 {
            return .green
        } else {
            return .primary
        }
    }

    private func saveScore() {
        guard let s1 = Int(scoreTeam1Text), let s2 = Int(scoreTeam2Text) else {
            return
        }
        viewModel.updateMatchScore(match, scoreTeam1: s1, scoreTeam2: s2)
        dismiss()
    }
}
