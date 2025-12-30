import SwiftUI
import SwiftData

struct MatchDayDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: MatchDayDetailViewModel

    init(matchDay: MatchDay, modelContainer: ModelContainer) {
        let dayGroupRepository = DayGroupRepository(modelContainer: modelContainer)
        let matchDayRepository = MatchDayRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: MatchDayDetailViewModel(
            matchDay: matchDay,
            dayGroupRepository: dayGroupRepository,
            matchDayRepository: matchDayRepository
        ))
    }

    var body: some View {
        List {
            ForEach(viewModel.dayGroups) { dayGroup in
                NavigationLink {
                    DayGroupDetailView(dayGroup: dayGroup, modelContainer: modelContext.container)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Group \(dayGroup.groupNumber)")
                                .font(.headline)
                            Spacer()
                            if dayGroup.isCourtSlotAssigned {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.caption)
                            } else {
                                Image(systemName: "exclamationmark.circle")
                                    .foregroundColor(.orange)
                                    .font(.caption)
                            }
                        }

                        // Show players
                        let players = viewModel.fetchPlayers(for: dayGroup)
                        if !players.isEmpty {
                            VStack(alignment: .leading, spacing: 2) {
                                ForEach(players) { player in
                                    Text("\(player.name)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }

                        // Show court slot info if assigned
                        if dayGroup.isCourtSlotAssigned {
                            Divider()
                            HStack {
                                if let courtIndex = dayGroup.courtIndex {
                                    Label("Court \(courtIndex)", systemImage: "sportscourt")
                                        .font(.caption)
                                }
                                if let matchDate = dayGroup.matchDate {
                                    Label(matchDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                                        .font(.caption)
                                }
                                if let timeSlot = dayGroup.timeSlot {
                                    Label(timeSlot.formatted(date: .omitted, time: .shortened), systemImage: "clock")
                                        .font(.caption)
                                }
                            }
                            .foregroundColor(.blue)
                        } else {
                            Text("Court slot not assigned")
                                .font(.caption)
                                .foregroundColor(.orange)
                                .italic()
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Match Day \(viewModel.matchDay.matchNumber)")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.loadDayGroups()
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
