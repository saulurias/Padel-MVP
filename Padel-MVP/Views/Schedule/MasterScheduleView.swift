import SwiftUI
import SwiftData

struct MasterScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: MasterScheduleViewModel

    @State private var showingSettings = false
    @State private var showingAssignmentSheet = false
    @State private var showingEditAssignmentSheet = false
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

            // Main content
            ScrollView([.horizontal, .vertical]) {
                VStack(alignment: .leading, spacing: 0) {
                    // Grid
                    scheduleGrid

                    // Unassigned section
                    if !viewModel.unassignedGroups.isEmpty {
                        unassignedSection
                            .padding(.top, 24)
                    }
                }
                .padding()
            }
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
        .sheet(isPresented: $showingAssignmentSheet) {
            if let cell = selectedCellForAssignment {
                AssignmentSheetView(
                    cell: cell,
                    viewModel: viewModel,
                    onAssign: { court, time in
                        viewModel.assignDayGroup(cell.dayGroup, courtIndex: court, timeSlot: time)
                        showingAssignmentSheet = false
                    }
                )
            }
        }
        .sheet(isPresented: $showingEditAssignmentSheet) {
            if let cell = selectedCellForEdit {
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

    // MARK: - Schedule Grid

    private var scheduleGrid: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header row
            headerRow

            // Time slot rows
            ForEach(viewModel.effectiveTimeSlots(), id: \.self) { timeSlot in
                timeSlotRow(timeSlot: timeSlot)
            }
        }
        .background(Color(uiColor: .systemBackground))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.1), radius: 4)
    }

    private var headerRow: some View {
        HStack(spacing: 0) {
            // Time column header
            Text("Time")
                .font(.caption)
                .fontWeight(.bold)
                .frame(width: 80, alignment: .center)
                .padding(.vertical, 12)
                .background(Color(uiColor: .systemGray5))

            // Court column headers
            ForEach(1...viewModel.effectiveNumberOfCourts(), id: \.self) { courtIndex in
                Text("Court \(courtIndex)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .frame(width: 200, alignment: .center)
                    .padding(.vertical, 12)
                    .background(Color(uiColor: .systemGray5))

                if courtIndex < viewModel.effectiveNumberOfCourts() {
                    Divider()
                }
            }
        }
    }

    private func timeSlotRow(timeSlot: Date) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // Time label
                Text(viewModel.formatTime(timeSlot))
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(width: 80, alignment: .center)
                    .padding(.vertical, 8)
                    .background(Color(uiColor: .systemGray6))

                // Court cells
                ForEach(1...viewModel.effectiveNumberOfCourts(), id: \.self) { courtIndex in
                    if let cell = viewModel.gridData[courtIndex]?[timeSlot] {
                        DayGroupCell(cell: cell)
                            .frame(width: 200)
                            .onTapGesture {
                                selectedCellForEdit = cell
                                showingEditAssignmentSheet = true
                            }
                    } else {
                        emptyCell
                            .frame(width: 200)
                    }

                    if courtIndex < viewModel.effectiveNumberOfCourts() {
                        Divider()
                    }
                }
            }

            Divider()
        }
    }

    private var emptyCell: some View {
        Rectangle()
            .fill(Color(uiColor: .systemGray6).opacity(0.3))
            .frame(height: 130)
            .overlay(
                Text("Empty")
                    .font(.caption)
                    .foregroundColor(.secondary)
            )
    }

    // MARK: - Unassigned Section

    private var unassignedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Unassigned Games")
                .font(.title2)
                .fontWeight(.bold)

            // Group by category
            ForEach(groupedUnassignedByCategory(), id: \.0.id) { category, cells in
                VStack(alignment: .leading, spacing: 8) {
                    Text(category.name)
                        .font(.headline)
                        .foregroundColor(categoryColor(for: category))

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 200))], spacing: 12) {
                        ForEach(cells) { cell in
                            DayGroupCell(cell: cell)
                                .onTapGesture {
                                    selectedCellForAssignment = cell
                                    showingAssignmentSheet = true
                                }
                        }
                    }
                }
                .padding()
                .background(Color(uiColor: .systemGray6).opacity(0.3))
                .cornerRadius(8)
            }
        }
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

    private func categoryColor(for category: Category) -> Color {
        return category.color
    }
}

// MARK: - Day Group Cell

struct DayGroupCell: View {
    let cell: ScheduleGridCell

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header: Category + Completion badge
            HStack {
                Text(cell.category.name)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(categoryColor)
                    .foregroundColor(.white)
                    .cornerRadius(4)

                Spacer()

                // Completion badge
                Text(cell.completionBadge)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(cell.isComplete ? Color.green : Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(4)
            }

            // Group number
            Text("Group \(cell.dayGroup.groupNumber)")
                .font(.caption2)
                .foregroundColor(.secondary)

            // Players
            VStack(alignment: .leading, spacing: 3) {
                ForEach(Array(cell.players.enumerated()), id: \.offset) { index, player in
                    HStack(spacing: 4) {
                        Text("\(index + 1).")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .frame(width: 20, alignment: .leading)

                        Text(player.name)
                            .font(.caption)
                            .lineLimit(1)
                    }
                }
            }
            .padding(.bottom, 2)
        }
        .padding(10)
        .frame(minHeight: 130, alignment: .top)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color(uiColor: .systemBackground))
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(categoryColor, lineWidth: 1)
        )
    }

    private var categoryColor: Color {
        return cell.category.color
    }
}

// MARK: - Category Filter Chip

struct CategoryFilterChip: View {
    let category: Category
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(category.name)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? categoryColor : Color(uiColor: .systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }

    private var categoryColor: Color {
        return category.color
    }
}
