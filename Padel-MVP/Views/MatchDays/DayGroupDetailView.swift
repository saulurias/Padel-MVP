import SwiftUI
import SwiftData

struct DayGroupDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DayGroupDetailViewModel
    @State private var rotationsViewModel: RotationsViewModel

    @State private var courtIndex: Int
    @State private var matchDate: Date
    @State private var timeSlot: Date
    @State private var isEditingCourt: Bool = false
    @State private var showingRotationsView: Bool = false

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
        _isEditingCourt = State(initialValue: !dayGroup.isCourtSlotAssigned)
    }

    var body: some View {
        List {
            Section("Players") {
                ForEach(viewModel.players) { player in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(player.name)
                                .font(.headline)
                            Text(player.email)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("Rank: \(player.ranking)")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .foregroundColor(.blue)
                            .cornerRadius(4)
                    }
                    .padding(.vertical, 4)
                }
            }

            Section("Court Slot Assignment") {
                if isEditingCourt {
                    Stepper("Court: \(courtIndex)", value: $courtIndex, in: 1...10)
                    DatePicker("Match Date", selection: $matchDate, displayedComponents: .date)
                    DatePicker("Time Slot", selection: $timeSlot, displayedComponents: .hourAndMinute)

                    Button {
                        saveCourtSlot()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Save Court Slot")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                } else {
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
                        Button {
                            isEditingCourt = true
                        } label: {
                            HStack {
                                Spacer()
                                Text("Edit Court Slot")
                                Spacer()
                            }
                        }
                    } else {
                        Text("No court slot assigned yet")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                        Button {
                            isEditingCourt = true
                        } label: {
                            HStack {
                                Spacer()
                                Text("Assign Court Slot")
                                Spacer()
                            }
                        }
                    }
                }
            }

            Section("Rotations & Matches") {
                NavigationLink {
                    RotationsListView(
                        dayGroup: viewModel.dayGroup,
                        modelContainer: modelContext.container
                    )
                } label: {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("View Rotations")
                        Spacer()
                        if viewModel.dayGroup.hasRotations {
                            Text("\(viewModel.dayGroup.rotations.count) rotations")
                                .font(.caption)
                                .foregroundColor(.secondary)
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

    private func saveCourtSlot() {
        viewModel.updateCourtSlot(
            courtIndex: courtIndex,
            matchDate: matchDate,
            timeSlot: timeSlot
        )
        isEditingCourt = false
    }
}
