//
//  RiggingBuddyView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import SwiftUI

struct RiggingBuddyView: View {
    /// All athletes in the squad (same array used by AthletesListView)
    let athletes: [Athlete]
    
    /// All available Empacher shells
    private let boatModels = Array(DefaultRigData.empacherDefaults.keys).sorted()
    
    @State private var selectedBoatModel: String = ""
    @State private var seatIndex: Int = 7      // default stroke
    
    @State private var fromAthlete: Athlete?
    @State private var toAthlete: Athlete?
    
    private var boatSeatKey: BoatSeatKey {
        BoatSeatKey(boatID: selectedBoatModel, seatIndex: seatIndex)
    }
    
    private var changes: [RigChange] {
        guard let fromAthlete, let toAthlete, !selectedBoatModel.isEmpty else { return [] }
        return suggestedChanges(
            boatSeatKey: boatSeatKey,
            from: fromAthlete,
            to: toAthlete
        )
    }
    
    var body: some View {
        NavigationStack {
            Form {
                boatAndSeatSection
                swapSection
                suggestionsSection
            }
            .navigationTitle("Rigging Buddy")
            .onAppear {
                if selectedBoatModel.isEmpty {
                    selectedBoatModel = boatModels.first ?? "CHULA 25 C"
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private var boatAndSeatSection: some View {
        Section(header: Text("Empacher shell & seat")) {
            Picker("Boat", selection: $selectedBoatModel) {
                ForEach(boatModels, id: \.self) { model in
                    Text(model).tag(model)
                }
            }
            
            Picker("Seat", selection: $seatIndex) {
                ForEach(0..<8, id: \.self) { index in
                    Text(seatLabel(for: index)).tag(index)
                }
            }
        }
    }
    
    private var swapSection: some View {
        Section(header: Text("Swap athletes")) {
            if athletes.isEmpty {
                Text("No athletes available. Add athletes first on the Athletes tab.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("Current athlete", selection: $fromAthlete) {
                    Text("Select…").tag(Athlete?.none)
                    ForEach(athletes) { athlete in
                        Text(athlete.name).tag(Athlete?.some(athlete))
                    }
                }
                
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
            if athletes.isEmpty {
                Text("Create athletes to see rigging suggestions.")
                    .foregroundStyle(.secondary)
            } else if selectedBoatModel.isEmpty {
                Text("Pick a boat to compare setups.")
                    .foregroundStyle(.secondary)
            } else if fromAthlete == nil || toAthlete == nil {
                Text("Select both athletes to see suggested changes.")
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
    
    // Tweak barn so changes show
    var barnSetup = barn.defaultSetup
    barnSetup.spread += 1.0
    barnSetup.oarlockHeight += 0.5
    barn.defaultSetup = barnSetup
    
    return RiggingBuddyView(athletes: [josh, barn])
}
