//
//  RiggingBuddyView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import SwiftUI

struct RiggingBuddyView: View {
    /// All athletes & boats from the home view
    let athletes: [Athlete]
    let boats: [Boat]
    
    @State private var selectedBoatID: UUID?
    @State private var seatIndex: Int = 7      // default stroke
    @State private var toAthlete: Athlete?
    
    private var selectedBoat: Boat? {
        guard let id = selectedBoatID else { return nil }
        return boats.first(where: { $0.id == id })
    }
    
    private var currentAthlete: Athlete? {
        guard let boat = selectedBoat,
              let athleteID = boat.seatAssignments[seatIndex] else { return nil }
        return athletes.first(where: { $0.id == athleteID })
    }
    
    private var boatSeatKey: BoatSeatKey? {
        guard let boat = selectedBoat else { return nil }
        // Use boat.name consistently with EditSeatRigView
        return BoatSeatKey(boatID: boat.name, seatIndex: seatIndex)
    }
    
    private var changes: [RigChange] {
        guard
            let key = boatSeatKey,
            let fromAthlete = currentAthlete,
            let toAthlete = toAthlete
        else { return [] }
        
        return suggestedChanges(
            boatSeatKey: key,
            from: fromAthlete,
            to: toAthlete
        )
    }
    
    var body: some View {
        NavigationStack {
            Form {
                boatAndSeatSection
                currentSeatSection
                swapSection
                suggestionsSection
            }
            .navigationTitle("Rigging Buddy")
            .onAppear {
                if selectedBoatID == nil {
                    selectedBoatID = boats.first?.id
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private var boatAndSeatSection: some View {
        Section(header: Text("Boat & seat")) {
            if boats.isEmpty {
                Text("No boats in fleet. Add boats first.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("Boat", selection: $selectedBoatID) {
                    ForEach(boats) { boat in
                        Text(boat.name).tag(Optional(boat.id))
                    }
                }
                
                Picker("Seat", selection: $seatIndex) {
                    if let boat = selectedBoat {
                        ForEach(0..<min(8, boat.seats), id: \.self) { index in
                            Text(seatLabel(for: index)).tag(index)
                        }
                    } else {
                        ForEach(0..<8, id: \.self) { index in
                            Text(seatLabel(for: index)).tag(index)
                        }
                    }
                }
            }
        }
    }
    
    private var currentSeatSection: some View {
        Section(header: Text("Current assignment")) {
            if selectedBoat == nil {
                Text("Select a boat to see who is in each seat.")
                    .foregroundStyle(.secondary)
            } else if let athlete = currentAthlete {
                HStack {
                    Text("Current athlete")
                    Spacer()
                    Text(athlete.name)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("No athlete assigned to this seat in the lineup.")
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private var swapSection: some View {
        Section(header: Text("Swap to")) {
            if athletes.isEmpty {
                Text("No athletes available. Add athletes first.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("New athlete", selection: $toAthlete) {
                    Text("Select…").tag(Athlete?.none)
                    ForEach(athletes) { athlete in
                        Text(athlete.name).tag(Athlete?.some(athlete))
                    }
                }
            }
        }
    }
    
    private var suggestionsSection: some View {
        Section(header: Text("Suggested rigging changes")) {
            if selectedBoat == nil {
                Text("Select a boat and seat.")
                    .foregroundStyle(.secondary)
            } else if currentAthlete == nil {
                Text("Assign an athlete to this seat in the lineup to compare swaps.")
                    .foregroundStyle(.secondary)
            } else if toAthlete == nil {
                Text("Select the new athlete to see suggested changes.")
                    .foregroundStyle(.secondary)
            } else if changes.isEmpty {
                Text("No changes needed — their setups match for this shell & seat.")
                    .foregroundStyle(.green)
            } else {
                ForEach(changes) { change in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(change.fieldName)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text(change.description)
                            .font(.callout)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
    
    // MARK: - Helpers
    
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

// MARK: - Preview

#Preview {
    // Demo athletes
    let josh = Athlete(name: "Josh", id: "josh", defaultBoatModel: "CHULA 25 C")
    let barn = Athlete(name: "Barn", id: "barn", defaultBoatModel: "C150 2018")
    
    // Demo boats with simple seat assignments
    var boat1 = Boat(name: "C150-1", modelKey: "C150 2016", seats: 8)
    boat1.seatAssignments[7] = "josh" // stroke
    
    var boat2 = Boat(name: "Chula C", modelKey: "CHULA 25 C", seats: 8)
    boat2.seatAssignments[0] = "barn" // bow
    
    return RiggingBuddyView(
        athletes: [josh, barn],
        boats: [boat1, boat2]
    )
}
