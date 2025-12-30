import SwiftUI
import SwiftData

struct MasterScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: MasterScheduleViewModel

    @State private var showingSettings = false
    @State private var selectedCellForAssignment: ScheduleGridCell?
    @State private var selectedCellForEdit: ScheduleGridCell?

    let season: Season

    init(season: Season, modelContainer: ModelContainer) {
        self.season = season
        let seasonDefaultsRepo = SeasonScheduleDefaultsRepository(modelContainer: modelContainer)
        let overridesRepo = MatchdayScheduleOverridesRepository(modelContainer: modelContainer)
        let categoryRepo = CategoryRepository(modelContainer: modelContainer)

        _viewModel = State(initialValue: MasterScheduleViewModel(
            season: season,
            modelContext: modelContainer.mainContext,
            seasonDefaultsRepository: seasonDefaultsRepo,
            overridesRepository: overridesRepo,
            categoryRepository: categoryRepo
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top controls
            controlsSection

            Divider()

            // Main content - Mobile-friendly list layout
            List {
                // Time slot sections
                ForEach(viewModel.effectiveTimeSlots(), id: \.self) { timeSlot in
                    Section {
                        ForEach(1...viewModel.effectiveNumberOfCourts(), id: \.self) { courtIndex in
                            if let cell = viewModel.gridData[courtIndex]?[timeSlot] {
                                DayGroupCard(cell: cell)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                    .onTapGesture {
                                        selectedCellForEdit = cell
                                    }
                            } else {
                                EmptyCourtSlot(courtIndex: courtIndex)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            }
                        }
                    } header: {
                        HStack {
                            Image(systemName: "clock")
                            Text(viewModel.formatTime(timeSlot))
                                .font(.headline)
                        }
                    }
                }

                // Unassigned section
                if !viewModel.unassignedGroups.isEmpty {
                    Section {
                        ForEach(groupedUnassignedByCategory(), id: \.0.id) { category, cells in
                            DisclosureGroup {
                                ForEach(cells) { cell in
                                    DayGroupCard(cell: cell)
                                        .padding(.vertical, 4)
                                        .onTapGesture {
                                            selectedCellForAssignment = cell
                                        }
                                }
                            } label: {
                                HStack {
                                    Circle()
                                        .fill(category.color)
                                        .frame(width: 12, height: 12)
                                    Text(category.name)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text("\(cells.count) games")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    } header: {
                        HStack {
                            Image(systemName: "exclamationmark.triangle")
                            Text("Unassigned Games")
                                .font(.headline)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Master Schedule")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "gear")
                }
            }
        }
        .onAppear {
            viewModel.loadSchedule()
        }
        .sheet(isPresented: $showingSettings) {
            MatchdaySettingsView(viewModel: viewModel)
        }
        .sheet(item: $selectedCellForAssignment) { cell in
            AssignmentSheetView(
                cell: cell,
                viewModel: viewModel,
                onAssign: { court, time in
                    viewModel.assignDayGroup(cell.dayGroup, courtIndex: court, timeSlot: time)
                    selectedCellForAssignment = nil
                }
            )
        }
        .sheet(item: $selectedCellForEdit) { cell in
            EditAssignmentSheetView(
                cell: cell,
                viewModel: viewModel,
                modelContainer: modelContext.container,
                onSave: { court, time in
                    viewModel.updateAssignment(cell.dayGroup, courtIndex: court, timeSlot: time)
                },
                onClear: {
                    viewModel.clearAssignment(cell.dayGroup)
                }
            )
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

    // MARK: - Controls Section

    private var controlsSection: some View {
        VStack(spacing: 12) {
            // Matchday selector
            Picker("Matchday", selection: $viewModel.selectedMatchdayNumber) {
                ForEach(1...5, id: \.self) { number in
                    Text("Matchday \(number)").tag(number)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .onChange(of: viewModel.selectedMatchdayNumber) { _, _ in
                viewModel.loadSchedule()
            }

            // Date display
            if let overrides = viewModel.matchdayOverrides {
                Text("Date: \(viewModel.formatDate(overrides.matchDate))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            // Category filter chips
            if !viewModel.allCategories.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.allCategories) { category in
                            CategoryFilterChip(
                                category: category,
                                isSelected: viewModel.selectedCategories.contains(category.id),
                                onTap: {
                                    viewModel.toggleCategoryFilter(category)
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.vertical, 12)
    }

    private func groupedUnassignedByCategory() -> [(Category, [ScheduleGridCell])] {
        var grouped: [UUID: (Category, [ScheduleGridCell])] = [:]

        for cell in viewModel.unassignedGroups {
            let categoryID = cell.category.id
            if grouped[categoryID] == nil {
                grouped[categoryID] = (cell.category, [])
            }
            grouped[categoryID]?.1.append(cell)
        }

        return Array(grouped.values).sorted { $0.0.name < $1.0.name }
    }
}

// MARK: - Day Group Card (Mobile-optimized)

struct DayGroupCard: View {
    let cell: ScheduleGridCell

    var body: some View {
        HStack(spacing: 12) {
            // Left indicator with category color
            RoundedRectangle(cornerRadius: 4)
                .fill(cell.category.color)
                .frame(width: 6)

            VStack(alignment: .leading, spacing: 8) {
                // Header row
                HStack {
                    // Category badge
                    Text(cell.category.name)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(cell.category.color.opacity(0.2))
                        .foregroundColor(cell.category.color)
                        .cornerRadius(4)

                    Text("Group \(cell.dayGroup.groupNumber)")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    Spacer()

                    // Completion badge
                    HStack(spacing: 4) {
                        Image(systemName: cell.isComplete ? "checkmark.circle.fill" : "circle.dashed")
                            .font(.caption2)
                        Text(cell.completionBadge)
                            .font(.caption2)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(cell.isComplete ? .green : .orange)
                }

                // Players (2 columns on mobile)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 4) {
                    ForEach(Array(cell.players.enumerated()), id: \.offset) { index, player in
                        HStack(spacing: 4) {
                            Text("\(index + 1).")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .frame(width: 16, alignment: .leading)

                            Text(player.name)
                                .font(.caption)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .padding(.leading, 4)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(8)
    }
}

// MARK: - Empty Court Slot

struct EmptyCourtSlot: View {
    let courtIndex: Int

    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 6)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "sportscourt")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Court \(courtIndex)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Spacer()

                    Text("Empty")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 12)
        }
        .padding(.leading, 4)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .cornerRadius(8)
    }
}

// MARK: - Category Filter Chip

struct CategoryFilterChip: View {
    let category: Category
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Circle()
                    .fill(category.color)
                    .frame(width: 8, height: 8)

                Text(category.name)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? category.color.opacity(0.2) : Color(uiColor: .systemGray5))
            .foregroundColor(isSelected ? category.color : .primary)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? category.color : Color.clear, lineWidth: 1)
            )
        }
    }
}
