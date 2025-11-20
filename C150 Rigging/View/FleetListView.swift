//
//  FleetListView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import SwiftUI

struct FleetListView: View {
    @Binding var boats: [Boat]
    @Binding var athletes: [Athlete]
    @State private var showingCreate = false
    
    var body: some View {
        NavigationStack {
            Group {
                if boats.isEmpty {
                    ContentUnavailableView(
                        "No boats yet",
                        systemImage: "ferry.fill",
                        description: Text("Tap the + button to add shells to your fleet.")
                    )
                } else {
                    List {
                        ForEach(boats.indices, id: \.self) { index in
                            let boat = boats[index]
                            NavigationLink {
                                BoatDetailView(boat: $boats[index], athletes: $athletes)
                            } label: {
                                BoatRowView(boat: boat)
                            }
                        }
                        .onDelete { offsets in
                            boats.remove(atOffsets: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Fleet")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCreate = true
                    } label: {
                        Label("New boat", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreate) {
                CreateBoatView(
                    availableModels: Array(DefaultRigData.empacherDefaults.keys).sorted(),
                    onCreate: { newBoat in
                        boats.append(newBoat)
                    }
                )
            }
        }
    }
}

// MARK: - Row

struct BoatRowView: View {
    let boat: Boat
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(boat.name)
                    .font(.headline)
                Spacer()
                Text("\(boat.seats)-seat")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            HStack(spacing: 12) {
                Text(boat.modelKey)
                    .font(.subheadline)
                
                if let rig = boat.defaultRig {
                    Text("Spread \(rig.spread, specifier: "%.1f") cm")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Detail (with lineup button)

struct BoatDetailView: View {
    @Binding var boat: Boat
    @Binding var athletes: [Athlete]
    
    var body: some View {
        Form {
            Section(header: Text("Identity")) {
                HStack {
                    Text("Name")
                    Spacer()
                    Text(boat.name)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Model")
                    Spacer()
                    Text(boat.modelKey)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Seats")
                    Spacer()
                    Text("\(boat.seats)")
                        .foregroundStyle(.secondary)
                }
            }
            
            Section(header: Text("Default rig (from model)")) {
                if let rig = boat.defaultRig {
                    rigRow("Spread", value: rig.spread, unit: "cm")
                    rigRow("Inboard", value: rig.inboard, unit: "cm")
                    rigRow("Oar length", value: rig.oarLength, unit: "cm")
                    rigRow("Oarlock height", value: rig.oarlockHeight, unit: "cm")
                    rigRow("Pin pitch", value: rig.pinPitch, unit: "°")
                    rigRow("Footstretcher height", value: rig.footHeight, unit: "cm")
                    rigRow("Footstretcher angle", value: rig.footAngle, unit: "°")
                } else {
                    Text("No defaults found for this model key.")
                        .foregroundStyle(.secondary)
                }
            }
            
            Section(header: Text("Lineup")) {
                NavigationLink {
                    EightSeatAssignmentView(
                        athletes: $athletes,
                        boat: $boat
                    )
                } label: {
                    Text("Open lineup editor")
                }
            }
        }
        .navigationTitle(boat.name)
    }
    
    private func rigRow(_ title: String, value: Double, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text("\(value, specifier: "%.2f") \(unit)")
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Create boat (unchanged from before)

struct CreateBoatView: View {
    let availableModels: [String]
    var onCreate: (Boat) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var selectedModel: String = ""
    @State private var seats: Int = 8
    
    private var canCreate: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !selectedModel.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Identity")) {
                    TextField("Boat name (e.g. C150-1)", text: $name)
                }
                
                Section(header: Text("Model")) {
                    Picker("Empacher model", selection: $selectedModel) {
                        ForEach(availableModels, id: \.self) { model in
                            Text(model).tag(model)
                        }
                    }
                }
                
                Section(header: Text("Seats")) {
                    Stepper("\(seats) seats", value: $seats, in: 1...8)
                }
            }
            .navigationTitle("New boat")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create", action: createBoat)
                        .disabled(!canCreate)
                }
            }
            .onAppear {
                if selectedModel.isEmpty {
                    selectedModel = availableModels.first ?? "CHULA 25 C"
                }
            }
        }
    }
    
    private func createBoat() {
        guard canCreate else { return }
        let boat = Boat(name: name, modelKey: selectedModel, seats: seats)
        onCreate(boat)
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    let b1 = Boat(name: "C150-1", modelKey: "C150 2016", seats: 8)
    let b2 = Boat(name: "Chula C", modelKey: "CHULA 25 C", seats: 8)
    
    FleetListView(
        boats: .constant([b1, b2]),
        athletes: .constant([])
    )
}
