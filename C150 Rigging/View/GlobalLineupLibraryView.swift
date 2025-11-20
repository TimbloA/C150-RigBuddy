//
//  GlobalLineupLibraryView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 20/11/2025.
//


import SwiftUI

struct GlobalLineupLibraryView: View {
    @Binding var athletes: [Athlete]
    @Binding var globalLineups: [GlobalLineup]
    
    @State private var showingCreate = false
    
    var body: some View {
        NavigationStack {
            Group {
                if globalLineups.isEmpty {
                    ContentUnavailableView(
                        "No lineups yet",
                        systemImage: "list.bullet.rectangle",
                        description: Text("Create Varsity / 2V / spare lineups that you can apply to any boat.")
                    )
                } else {
                    List {
                        ForEach(globalLineups.indices, id: \.self) { index in
                            NavigationLink {
                                GlobalLineupEditorView(
                                    lineup: $globalLineups[index],
                                    athletes: $athletes
                                )
                            } label: {
                                let lineup = globalLineups[index]
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lineup.name)
                                        .font(.headline)
                                    Text("\(lineup.seats)-seat lineup")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete { offsets in
                            globalLineups.remove(atOffsets: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Lineup library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCreate = true
                    } label: {
                        Label("New lineup", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreate) {
                CreateGlobalLineupView(
                    athletes: $athletes,
                    onCreate: { newLineup in
                        globalLineups.append(newLineup)
                    }
                )
            }
        }
    }
}

// MARK: - Editor for an existing lineup

struct GlobalLineupEditorView: View {
    @Binding var lineup: GlobalLineup
    @Binding var athletes: [Athlete]
    
    var body: some View {
        Form {
            Section(header: Text("Lineup")) {
                TextField("Name", text: $lineup.name)
                Stepper("\(lineup.seats) seats", value: $lineup.seats, in: 1...8)
                    .onChange(of: lineup.seats) { newSeats in
                        // Trim out-of-range seat assignments if seats reduced
                        lineup.seatAssignments = lineup.seatAssignments.filter { $0.key < newSeats }
                    }
            }
            
            Section(header: Text("Seats")) {
                if athletes.isEmpty {
                    Text("No athletes yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach((0..<lineup.seats).reversed(), id: \.self) { index in
                        HStack {
                            Text(seatLabel(for: index))
                            Spacer()
                            Picker("",
                                   selection: Binding<String?>(
                                    get: { lineup.seatAssignments[index] },
                                    set: { newID in
                                        if let id = newID {
                                            lineup.seatAssignments[index] = id
                                        } else {
                                            lineup.seatAssignments.removeValue(forKey: index)
                                        }
                                    }
                                   )
                            ) {
                                Text("Empty").tag(String?.none)
                                ForEach(athletes) { athlete in
                                    Text(athlete.name).tag(String?.some(athlete.id))
                                }
                            }
                            .labelsHidden()
                        }
                    }
                }
            }
        }
        .navigationTitle(lineup.name)
    }
    
    private func seatLabel(for index: Int) -> String {
        switch index {
        case 0: return "Bow (1)"
        case 1: return "2"
        case 2: return "3"
        case 3: return "4"
        case 4: return "5"
        case 5: return "6"
        case 6: return "7"
        case 7: return "Stroke (8)"
        default: return "Seat \(index + 1)"
        }
    }
}

// MARK: - Create a new global lineup (no rigging info)

struct CreateGlobalLineupView: View {
    @Binding var athletes: [Athlete]
    var onCreate: (GlobalLineup) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var seats: Int = 8
    @State private var assignments: [Int: String] = [:]
    
    private var canCreate: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Lineup")) {
                    TextField("Name (e.g. Varsity 8)", text: $name)
                    Stepper("\(seats) seats", value: $seats, in: 1...8)
                        .onChange(of: seats) { newSeats in
                            assignments = assignments.filter { $0.key < newSeats }
                        }
                }
                
                Section(header: Text("Seats")) {
                    if athletes.isEmpty {
                        Text("No athletes yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach((0..<seats).reversed(), id: \.self) { index in
                            HStack {
                                Text(seatLabel(for: index))
                                Spacer()
                                Picker("",
                                       selection: Binding<String?>(
                                        get: { assignments[index] },
                                        set: { newID in
                                            if let id = newID {
                                                assignments[index] = id
                                            } else {
                                                assignments.removeValue(forKey: index)
                                            }
                                        }
                                       )
                                ) {
                                    Text("Empty").tag(String?.none)
                                    ForEach(athletes) { athlete in
                                        Text(athlete.name).tag(String?.some(athlete.id))
                                    }
                                }
                                .labelsHidden()
                            }
                        }
                    }
                }
            }
            .navigationTitle("New lineup")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create", action: create)
                        .disabled(!canCreate)
                }
            }
        }
    }
    
    private func create() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let lineup = GlobalLineup(
            name: trimmed,
            seats: seats,
            seatAssignments: assignments
        )
        onCreate(lineup)
        dismiss()
    }
    
    private func seatLabel(for index: Int) -> String {
        switch index {
        case 0: return "Bow (1)"
        case 1: return "2"
        case 2: return "3"
        case 3: return "4"
        case 4: return "5"
        case 5: return "6"
        case 6: return "7"
        case 7: return "Stroke (8)"
        default: return "Seat \(index + 1)"
        }
    }
}