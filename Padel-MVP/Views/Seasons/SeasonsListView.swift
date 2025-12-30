import SwiftUI
import SwiftData

struct SeasonsListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SeasonsViewModel
    @State private var showingAddSeason = false

    init(modelContainer: ModelContainer) {
        let repository = SeasonRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: SeasonsViewModel(repository: repository))
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.seasons) { season in
                    NavigationLink {
                        SeasonDetailView(season: season, modelContainer: modelContext.container)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(season.name)
                                    .font(.headline)
                                if season.isActive {
                                    Text("Active")
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(Color.green.opacity(0.2))
                                        .foregroundColor(.green)
                                        .cornerRadius(4)
                                }
                            }
                            Text("Start: \(season.startDate.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            if let endDate = season.endDate {
                                Text("End: \(endDate.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete(perform: deleteSeasons)
            }
            .navigationTitle("Padel League")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSeason = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSeason) {
                SeasonFormView(modelContainer: modelContext.container) { name, startDate, endDate, isActive in
                    viewModel.createSeason(name: name, startDate: startDate, endDate: endDate, isActive: isActive)
                }
            }
            .onAppear {
                viewModel.loadSeasons()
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

    private func deleteSeasons(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteSeason(viewModel.seasons[index])
        }
    }
}
