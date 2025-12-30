import SwiftUI
import SwiftData

struct RankingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: RankingViewModel

    @State private var showingAdjustmentForm = false
    @State private var showingAdjustmentHistory = false
    @State private var selectedStanding: PlayerStanding?

    let category: Category

    init(category: Category, modelContainer: ModelContainer) {
        self.category = category
        let rankingCalculator = RankingCalculator(modelContext: modelContainer.mainContext)
        _viewModel = State(initialValue: RankingViewModel(
            category: category,
            rankingCalculator: rankingCalculator
        ))
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Calculating standings...")
                    .padding()
            } else if viewModel.standings.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)

                    Text("No standings yet")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Play some matches to see the rankings.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        // Header
                        HStack(spacing: 0) {
                            Text("#")
                                .frame(width: 35, alignment: .center)
                                .font(.caption)
                                .fontWeight(.bold)

                            Text("Player")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .font(.caption)
                                .fontWeight(.bold)

                            Text("PF")
                                .frame(width: 45, alignment: .center)
                                .font(.caption)
                                .fontWeight(.bold)

                            Text("Adj")
                                .frame(width: 40, alignment: .center)
                                .font(.caption)
                                .fontWeight(.bold)

                            Text("PA")
                                .frame(width: 45, alignment: .center)
                                .font(.caption)
                                .fontWeight(.bold)

                            Text("W")
                                .frame(width: 40, alignment: .center)
                                .font(.caption)
                                .fontWeight(.bold)

                            Text("L")
                                .frame(width: 40, alignment: .center)
                                .font(.caption)
                                .fontWeight(.bold)

                            Text("Diff")
                                .frame(width: 45, alignment: .center)
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 8)
                        .background(Color(uiColor: .systemGray5))

                        Divider()

                        // Standings rows
                        ForEach(Array(viewModel.standings.enumerated()), id: \.element.id) { index, standing in
                            StandingRow(
                                position: index + 1,
                                standing: standing,
                                isTopThree: index < 3
                            )
                            .contentShape(Rectangle())
                            .contextMenu {
                                Button {
                                    selectedStanding = standing
                                    showingAdjustmentForm = true
                                } label: {
                                    Label("Adjust Points", systemImage: "plus.forwardslash.minus")
                                }

                                Button {
                                    selectedStanding = standing
                                    showingAdjustmentHistory = true
                                } label: {
                                    Label("View History", systemImage: "clock")
                                }
                            }

                            if index < viewModel.standings.count - 1 {
                                Divider()
                                    .padding(.leading, 50)
                            }
                        }
                    }
                    .background(Color(uiColor: .systemBackground))
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                    .padding()
                }
            }
        }
        .navigationTitle("Rankings")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.refresh()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
        .onAppear {
            viewModel.loadStandings()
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
        .sheet(isPresented: $showingAdjustmentForm) {
            if let standing = selectedStanding {
                AdjustmentFormView(
                    player: standing.player,
                    category: category
                ) {
                    viewModel.refresh()
                }
            }
        }
        .sheet(isPresented: $showingAdjustmentHistory) {
            if let standing = selectedStanding {
                NavigationStack {
                    AdjustmentHistoryView(
                        player: standing.player,
                        category: category
                    )
                }
            }
        }
    }
}

struct StandingRow: View {
    let position: Int
    let standing: PlayerStanding
    let isTopThree: Bool

    var positionColor: Color {
        switch position {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return .clear
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            // Position
            ZStack {
                if isTopThree {
                    Circle()
                        .fill(positionColor)
                        .frame(width: 26, height: 26)
                }

                Text("\(position)")
                    .font(isTopThree ? .headline : .body)
                    .fontWeight(isTopThree ? .bold : .regular)
                    .foregroundColor(isTopThree ? .white : .primary)
            }
            .frame(width: 35, alignment: .center)

            // Player name
            VStack(alignment: .leading, spacing: 2) {
                Text(standing.player.name)
                    .font(.body)
                    .fontWeight(isTopThree ? .semibold : .regular)
                Text("Rank: \(standing.player.ranking)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 8)

            // PF (Adjusted Points For)
            Text("\(standing.adjustedPointsFor)")
                .font(.body)
                .fontWeight(.bold)
                .frame(width: 45, alignment: .center)
                .foregroundColor(.blue)

            // Adj (Adjustment)
            Text(standing.adjustment == 0 ? "-" : (standing.adjustment > 0 ? "+\(standing.adjustment)" : "\(standing.adjustment)"))
                .font(.caption)
                .fontWeight(standing.adjustment != 0 ? .semibold : .regular)
                .frame(width: 40, alignment: .center)
                .foregroundColor(standing.adjustment > 0 ? .green : standing.adjustment < 0 ? .red : .secondary)

            // PA (Points Against)
            Text("\(standing.pointsAgainst)")
                .font(.body)
                .frame(width: 45, alignment: .center)
                .foregroundColor(.secondary)

            // W (Games Won)
            Text("\(standing.gamesWon)")
                .font(.body)
                .fontWeight(.medium)
                .frame(width: 40, alignment: .center)
                .foregroundColor(.green)

            // L (Games Lost)
            Text("\(standing.gamesLost)")
                .font(.body)
                .frame(width: 40, alignment: .center)
                .foregroundColor(.red)

            // Diff
            Text(standing.diff >= 0 ? "+\(standing.diff)" : "\(standing.diff)")
                .font(.body)
                .fontWeight(.semibold)
                .frame(width: 45, alignment: .center)
                .foregroundColor(standing.diff > 0 ? .green : standing.diff < 0 ? .red : .secondary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(isTopThree ? positionColor.opacity(0.05) : Color.clear)
    }
}
