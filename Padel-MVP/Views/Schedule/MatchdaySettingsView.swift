import SwiftUI
import SwiftData

struct MatchdaySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: MasterScheduleViewModel

    @State private var matchDate: Date = Date()
    @State private var numberOfCourts: Int = 4
    @State private var useCustomCourts: Bool = false
    @State private var useCustomTimeSlots: Bool = false
    @State private var customTimeSlots: [Date] = []
    @State private var showingAddTimeSlot: Bool = false
    @State private var newTimeSlotHour: Int = 18
    @State private var newTimeSlotMinute: Int = 30

    var body: some View {
        NavigationStack {
            Form {
                Section("Match Date") {
                    DatePicker("Date", selection: $matchDate, displayedComponents: .date)
                }

                Section {
                    Toggle("Override Season Default", isOn: $useCustomCourts)

                    if useCustomCourts {
                        Stepper("Number of Courts: \(numberOfCourts)", value: $numberOfCourts, in: 1...10)
                    } else {
                        if let defaults = viewModel.seasonDefaults {
                            Text("Using season default: \(defaults.defaultNumberOfCourts) courts")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Number of Courts")
                }

                Section {
                    Toggle("Override Season Default", isOn: $useCustomTimeSlots)

                    if useCustomTimeSlots {
                        ForEach(Array(customTimeSlots.enumerated()), id: \.offset) { index, timeSlot in
                            HStack {
                                Text(formatTime(timeSlot))
                                    .font(.body)

                                Spacer()

                                Button {
                                    customTimeSlots.remove(at: index)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }

                        Button {
                            showingAddTimeSlot = true
                        } label: {
                            Label("Add Time Slot", systemImage: "plus.circle.fill")
                        }
                    } else {
                        if let defaults = viewModel.seasonDefaults {
                            ForEach(defaults.defaultTimeSlots, id: \.self) { timeSlot in
                                Text(formatTime(timeSlot))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("Time Slots")
                }

                Section {
                    Button("Reset to Season Defaults") {
                        resetToDefaults()
                    }
                    .foregroundColor(.orange)
                }
            }
            .navigationTitle("Matchday Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSettings()
                    }
                }
            }
            .onAppear {
                loadCurrentSettings()
            }
            .sheet(isPresented: $showingAddTimeSlot) {
                addTimeSlotSheet
            }
        }
    }

    private var addTimeSlotSheet: some View {
        NavigationStack {
            Form {
                Section("New Time Slot") {
                    Picker("Hour", selection: $newTimeSlotHour) {
                        ForEach(0...23, id: \.self) { hour in
                            Text(String(format: "%02d", hour)).tag(hour)
                        }
                    }

                    Picker("Minute", selection: $newTimeSlotMinute) {
                        ForEach([0, 15, 30, 45], id: \.self) { minute in
                            Text(String(format: "%02d", minute)).tag(minute)
                        }
                    }

                    Text("Time: \(String(format: "%02d:%02d", newTimeSlotHour, newTimeSlotMinute))")
                        .font(.headline)
                }
            }
            .navigationTitle("Add Time Slot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingAddTimeSlot = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addTimeSlot()
                    }
                }
            }
        }
    }

    private func loadCurrentSettings() {
        guard let overrides = viewModel.matchdayOverrides,
              let defaults = viewModel.seasonDefaults else {
            return
        }

        matchDate = overrides.matchDate

        if let courtsOverride = overrides.numberOfCourtsOverride {
            useCustomCourts = true
            numberOfCourts = courtsOverride
        } else {
            useCustomCourts = false
            numberOfCourts = defaults.defaultNumberOfCourts
        }

        if let timeSlotsOverride = overrides.timeSlotsOverride {
            useCustomTimeSlots = true
            customTimeSlots = timeSlotsOverride.sorted { time1, time2 in
                let calendar = Calendar.current
                let hour1 = calendar.component(.hour, from: time1)
                let minute1 = calendar.component(.minute, from: time1)
                let hour2 = calendar.component(.hour, from: time2)
                let minute2 = calendar.component(.minute, from: time2)
                return hour1 < hour2 || (hour1 == hour2 && minute1 < minute2)
            }
        } else {
            useCustomTimeSlots = false
            customTimeSlots = defaults.defaultTimeSlots
        }
    }

    private func saveSettings() {
        guard let overrides = viewModel.matchdayOverrides else { return }

        overrides.matchDate = matchDate

        if useCustomCourts {
            overrides.numberOfCourtsOverride = numberOfCourts
        } else {
            overrides.numberOfCourtsOverride = nil
        }

        if useCustomTimeSlots {
            overrides.timeSlotsOverride = customTimeSlots
        } else {
            overrides.timeSlotsOverride = nil
        }

        viewModel.loadSchedule()
        dismiss()
    }

    private func resetToDefaults() {
        guard let overrides = viewModel.matchdayOverrides else { return }
        overrides.resetToDefaults()
        loadCurrentSettings()
    }

    private func addTimeSlot() {
        let calendar = Calendar.current
        let baseDate = Date()
        if let newTime = calendar.date(bySettingHour: newTimeSlotHour, minute: newTimeSlotMinute, second: 0, of: baseDate) {
            customTimeSlots.append(newTime)
            customTimeSlots.sort { time1, time2 in
                let hour1 = calendar.component(.hour, from: time1)
                let minute1 = calendar.component(.minute, from: time1)
                let hour2 = calendar.component(.hour, from: time2)
                let minute2 = calendar.component(.minute, from: time2)
                return hour1 < hour2 || (hour1 == hour2 && minute1 < minute2)
            }
        }
        showingAddTimeSlot = false
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}
