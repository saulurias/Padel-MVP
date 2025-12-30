import SwiftUI
import SwiftData

struct SeasonDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SeasonDetailViewModel
    @State private var showingAddCategory = false

    init(season: Season, modelContainer: ModelContainer) {
        let categoryRepository = CategoryRepository(modelContainer: modelContainer)
        let seasonRepository = SeasonRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: SeasonDetailViewModel(
            season: season,
            categoryRepository: categoryRepository,
            seasonRepository: seasonRepository
        ))
    }

    var body: some View {
        List {
            Section("Season Info") {
                HStack {
                    Text("Name")
                    Spacer()
                    Text(viewModel.season.name)
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Status")
                    Spacer()
                    Text(viewModel.season.isActive ? "Active" : "Inactive")
                        .foregroundColor(viewModel.season.isActive ? .green : .secondary)
                }
                HStack {
                    Text("Start Date")
                    Spacer()
                    Text(viewModel.season.startDate.formatted(date: .abbreviated, time: .omitted))
                        .foregroundColor(.secondary)
                }
                if let endDate = viewModel.season.endDate {
                    HStack {
                        Text("End Date")
                        Spacer()
                        Text(endDate.formatted(date: .abbreviated, time: .omitted))
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section("Schedule") {
                NavigationLink {
                    MasterScheduleView(season: viewModel.season, modelContainer: modelContext.container)
                } label: {
                    HStack {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundColor(.blue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Master Schedule")
                                .font(.headline)
                            Text("View and manage all matchday assignments")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Section("Categories") {
                ForEach(viewModel.categories) { category in
                    NavigationLink {
                        CategoryDetailView(category: category, modelContainer: modelContext.container)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(category.name)
                                .font(.headline)
                            Text("Level: \(category.level)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(category.players.count) players")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete(perform: deleteCategories)
            }
        }
        .navigationTitle(viewModel.season.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddCategory = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddCategory) {
            CategoryFormView(modelContainer: modelContext.container) { name, level, color in
                viewModel.createCategory(name: name, level: level, color: color)
            }
        }
        .onAppear {
            viewModel.loadCategories()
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

    private func deleteCategories(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteCategory(viewModel.categories[index])
        }
    }
}
