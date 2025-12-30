import SwiftUI
import SwiftData

struct RotationsListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: RotationsViewModel

    init(dayGroup: DayGroup, modelContainer: ModelContainer) {
        let rotationRepository = RotationRepository(modelContainer: modelContainer)
        let doublesMatchRepository = DoublesMatchRepository(modelContainer: modelContainer)
        let rotationGenerator = RotationGenerator(modelContext: modelContainer.mainContext)
        let dayGroupRepository = DayGroupRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: RotationsViewModel(
            dayGroup: dayGroup,
            rotationRepository: rotationRepository,
            doublesMatchRepository: doublesMatchRepository,
            rotationGenerator: rotationGenerator,
            dayGroupRepository: dayGroupRepository
        ))
    }

    var body: some View {
        Group {
            if viewModel.rotations.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 60))
                        .foregroundColor(.orange)

                    Text("No rotations found")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Rotations should have been created automatically when the calendar was generated. Please regenerate the calendar if this issue persists.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(viewModel.rotations) { rotation in
                            if let match = viewModel.fetchMatch(for: rotation) {
                                RotationMatchCard(
                                    rotation: rotation,
                                    match: match,
                                    viewModel: viewModel
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Rotations")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.loadRotations()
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
}

struct RotationMatchCard: View {
    let rotation: Rotation
    let match: DoublesMatch
    let viewModel: RotationsViewModel

    @State private var showingScorePicker: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text("Rotation \(rotation.rotationNumber)")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                if match.isPlayed {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }

            Divider()

            // Teams
            let playerDict = viewModel.fetchPlayersForMatch(match)

            VStack(spacing: 16) {
                // Team 1
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Team 1")
                            .font(.caption)
                            .foregroundColor(.secondary)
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
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(match.winningTeam == 1 ? .green : .primary)
                    } else {
                        Text("-")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(match.winningTeam == 1 ? Color.green.opacity(0.1) : Color.gray.opacity(0.1))
                )

                Text("vs")
                    .font(.caption)
                    .foregroundColor(.secondary)

                // Team 2
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Team 2")
                            .font(.caption)
                            .foregroundColor(.secondary)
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
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(match.winningTeam == 2 ? .green : .primary)
                    } else {
                        Text("-")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(match.winningTeam == 2 ? Color.green.opacity(0.1) : Color.gray.opacity(0.1))
                )
            }

            // Score input button
            Button {
                showingScorePicker = true
            } label: {
                HStack {
                    Spacer()
                    Image(systemName: match.isPlayed ? "pencil" : "plus.circle")
                    Text(match.isPlayed ? "Edit Score" : "Enter Score")
                    Spacer()
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(8)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(uiColor: .systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
        .sheet(isPresented: $showingScorePicker) {
            ScorePickerView(match: match, viewModel: viewModel)
        }
    }
}

struct ScorePickerView: View {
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
