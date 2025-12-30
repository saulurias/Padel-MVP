import SwiftUI
import SwiftData

struct EditAssignmentSheetView: View {
    @Environment(\.dismiss) private var dismiss
    let cell: ScheduleGridCell
    let viewModel: MasterScheduleViewModel
    let modelContainer: ModelContainer
    let onSave: (Int, Date) -> Void
    let onClear: () -> Void

    @State private var selectedCourtIndex: Int
    @State private var selectedTimeSlot: Date?
    @State private var showingClearConfirmation = false
    @State private var showingMatchDetails = false

    init(
        cell: ScheduleGridCell,
        viewModel: MasterScheduleViewModel,
        modelContainer: ModelContainer,
        onSave: @escaping (Int, Date) -> Void,
        onClear: @escaping () -> Void
    ) {
        self.cell = cell
        self.viewModel = viewModel
        self.modelContainer = modelContainer
        self.onSave = onSave
        self.onClear = onClear

        // Initialize with current assignment
        _selectedCourtIndex = State(initialValue: cell.dayGroup.courtIndex ?? 1)
        _selectedTimeSlot = State(initialValue: cell.dayGroup.timeSlot)
    }

    var body: some View {
        NavigationStack {
            Form {
                // Current assignment
                Section("Current Assignment") {
                    if let courtIndex = cell.dayGroup.courtIndex,
                       let timeSlot = cell.dayGroup.timeSlot {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Court \(courtIndex) — \(viewModel.formatTime(timeSlot))")
                                .font(.headline)
                        }
                    }
                }

                // Game details
                Section("Game Details") {
                    HStack {
                        Text("Category")
                        Spacer()
                        Text(cell.category.name)
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Group")
                        Spacer()
                        Text("Group \(cell.dayGroup.groupNumber)")
                            .foregroundColor(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Players")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        ForEach(Array(cell.players.enumerated()), id: \.offset) { index, player in
                            Text("\(index + 1). \(player.name)")
                                .font(.caption)
                        }
                    }
                }

                // Edit assignment
                Section("Change Assignment") {
                    Picker("Court", selection: $selectedCourtIndex) {
                        ForEach(1...viewModel.effectiveNumberOfCourts(), id: \.self) { courtIndex in
                            Text("Court \(courtIndex)").tag(courtIndex)
                        }
                    }

                    Picker("Time Slot", selection: $selectedTimeSlot) {
                        Text("Select time").tag(nil as Date?)
                        ForEach(viewModel.effectiveTimeSlots(), id: \.self) { timeSlot in
                            Text(viewModel.formatTime(timeSlot)).tag(timeSlot as Date?)
                        }
                    }

                    if let timeSlot = selectedTimeSlot {
                        // Check for conflict (unless it's the same slot)
                        let isSameSlot = selectedCourtIndex == cell.dayGroup.courtIndex &&
                                       viewModel.timeMatches(timeSlot, cell.dayGroup.timeSlot ?? Date())

                        if !isSameSlot, let conflict = viewModel.gridData[selectedCourtIndex]?[timeSlot] {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.orange)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Conflict")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.orange)

                                    Text("\(conflict.category.name) Group \(conflict.dayGroup.groupNumber) is already assigned")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        } else {
                            HStack(spacing: 8) {
                                Image(systemName: isSameSlot ? "info.circle.fill" : "checkmark.circle.fill")
                                    .foregroundColor(isSameSlot ? .blue : .green)

                                Text(isSameSlot ? "Current slot" : "Available")
                                    .font(.caption)
                                    .foregroundColor(isSameSlot ? .blue : .green)
                            }
                        }
                    }
                }

                // Actions
                Section {
                    Button(role: .destructive) {
                        showingClearConfirmation = true
                    } label: {
                        HStack {
                            Spacer()
                            Image(systemName: "trash")
                            Text("Clear Assignment")
                            Spacer()
                        }
                    }

                    NavigationLink {
                        DayGroupDetailView(dayGroup: cell.dayGroup, modelContainer: modelContainer)
                    } label: {
                        HStack {
                            Spacer()
                            Image(systemName: "list.bullet.clipboard")
                            Text("Open Match Details")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Edit Assignment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!canSave)
                }
            }
            .confirmationDialog(
                "Clear Assignment?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Clear", role: .destructive) {
                    onClear()
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will unassign the game from Court \(cell.dayGroup.courtIndex ?? 0). It will appear in the Unassigned section.")
            }
        }
    }

    private var canSave: Bool {
        guard let timeSlot = selectedTimeSlot else {
            return false
        }

        // Allow saving if it's the same slot
        let isSameSlot = selectedCourtIndex == cell.dayGroup.courtIndex &&
                       viewModel.timeMatches(timeSlot, cell.dayGroup.timeSlot ?? Date())
        if isSameSlot {
            return true
        }

        // Check for conflict
        return viewModel.gridData[selectedCourtIndex]?[timeSlot] == nil
    }

    private func saveChanges() {
        guard let timeSlot = selectedTimeSlot else {
            return
        }
        onSave(selectedCourtIndex, timeSlot)
        dismiss()
    }
}
