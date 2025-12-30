import SwiftUI

struct AssignmentSheetView: View {
    @Environment(\.dismiss) private var dismiss
    let cell: ScheduleGridCell
    let viewModel: MasterScheduleViewModel
    let onAssign: (Int, Date) -> Void

    @State private var selectedCourtIndex: Int = 1
    @State private var selectedTimeSlot: Date?

    var body: some View {
        NavigationStack {
            Form {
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

                Section("Assign to") {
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
                        // Check for conflict
                        if let conflict = viewModel.gridData[selectedCourtIndex]?[timeSlot] {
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
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)

                                Text("Available")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Assign Game")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Assign") {
                        if let timeSlot = selectedTimeSlot {
                            onAssign(selectedCourtIndex, timeSlot)
                        }
                    }
                    .disabled(!canAssign)
                }
            }
        }
    }

    private var canAssign: Bool {
        guard let timeSlot = selectedTimeSlot else {
            return false
        }

        // Check for conflict
        return viewModel.gridData[selectedCourtIndex]?[timeSlot] == nil
    }
}
