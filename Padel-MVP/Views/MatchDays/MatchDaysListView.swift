import SwiftUI
import SwiftData

struct MatchDaysListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: MatchDaysViewModel
    @State private var showingConfirmation = false

    init(category: Category, modelContainer: ModelContainer) {
        let matchDayRepository = MatchDayRepository(modelContainer: modelContainer)
        let calendarGenerator = CalendarGenerator(modelContext: modelContainer.mainContext)
        _viewModel = State(initialValue: MatchDaysViewModel(
            category: category,
            matchDayRepository: matchDayRepository,
            calendarGenerator: calendarGenerator
        ))
    }

    var body: some View {
        Group {
            if viewModel.matchDays.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)

                    Text("No calendar generated")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Generate a calendar to organize 5 matchdays with 4 groups each.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Text("Requires exactly 16 players")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .padding(.horizontal)

                    Button {
                        viewModel.generateCalendar()
                    } label: {
                        HStack {
                            Image(systemName: "calendar.badge.plus")
                            Text("Generate Calendar")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(viewModel.isGenerating)
                }
                .padding()
            } else {
                List {
                    Section {
                        ForEach(viewModel.matchDays) { matchDay in
                            NavigationLink {
                                MatchDayDetailView(matchDay: matchDay, modelContainer: modelContext.container)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Match Day \(matchDay.matchNumber)")
                                            .font(.headline)
                                        Text("\(matchDay.dayGroups.count) groups")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    } header: {
                        HStack {
                            Text("Match Days")
                            Spacer()
                            Button("Regenerate") {
                                showingConfirmation = true
                            }
                            .font(.caption)
                            .foregroundColor(.orange)
                        }
                    }
                }
                .confirmationDialog("Regenerate Calendar?", isPresented: $showingConfirmation) {
                    Button("Regenerate", role: .destructive) {
                        viewModel.generateCalendar()
                    }
                    Button("Cancel", role: .cancel) { }
                } message: {
                    Text("This will delete the current calendar and generate a new one.")
                }
            }
        }
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.loadMatchDays()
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
