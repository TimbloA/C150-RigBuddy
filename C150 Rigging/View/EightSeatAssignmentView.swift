//
//  EightSeatAssignmentView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//

//
//  EightSeatAssignmentView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//

import SwiftUI

/// Assign athletes to seats in a boat (up to 8) and edit per-seat rigging.
struct EightSeatAssignmentView: View {
    @Binding var athletes: [Athlete]
    @Binding var boat: Boat      // includes seatAssignments
    
    @State private var editingSeatIndex: Int? = nil
    @State private var showingEditSeat = false
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Boat")) {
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
                
                Section(header: Text("Seat assignments")) {
                    if athletes.isEmpty {
                        Text("No athletes available. Add athletes first.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach((0..<min(8, boat.seats)).reversed(), id: \.self) { index in
                            SeatAssignmentRow(
                                seatIndex: index,
                                athletes: $athletes,
                                boat: $boat,
                                onEditRig: {
                                    editingSeatIndex = index
                                    showingEditSeat = true
                                }
                            )
                        }
                    }
                }
            }
            .navigationTitle("Lineup – \(boat.name)")
            .sheet(isPresented: $showingEditSeat) {
                if let seat = editingSeatIndex,
                   let athleteID = boat.seatAssignments[seat],
                   let idx = athletes.firstIndex(where: { $0.id == athleteID }) {
                    
                    EditSeatRigView(
                        athlete: $athletes[idx],
                        boat: boat,
                        seatIndex: seat
                    )
                } else {
                    Text("Assign an athlete to this seat first.")
                        .padding()
                }
            }
        }
    }
}

// MARK: - Seat row

private struct SeatAssignmentRow: View {
    let seatIndex: Int
    @Binding var athletes: [Athlete]
    @Binding var boat: Boat
    var onEditRig: () -> Void
    
    private var selectedAthlete: Athlete? {
        if let id = boat.seatAssignments[seatIndex] {
            return athletes.first(where: { $0.id == id })
        }
        return nil
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(seatLabel(for: seatIndex))
                    .font(.headline)
                Spacer()
            }
            
            Picker("Athlete", selection: Binding<Athlete?>(
                get: { selectedAthlete },
                set: { newValue in
                    if let athlete = newValue {
                        boat.seatAssignments[seatIndex] = athlete.id
                    } else {
                        boat.seatAssignments.removeValue(forKey: seatIndex)
                    }
                }
            )) {
                Text("Select…").tag(Athlete?.none)
                ForEach(athletes) { athlete in
                    Text(athlete.name).tag(Athlete?.some(athlete))
                }
            }
            
            HStack {
                Spacer()
                Button("Edit rig for this seat") {
                    onEditRig()
                }
                .disabled(selectedAthlete == nil)
            }
            .font(.footnote)
        }
        .padding(.vertical, 6)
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

// MARK: - Edit rig for a specific boat + seat

private struct EditSeatRigView: View {
    @Binding var athlete: Athlete
    let boat: Boat
    let seatIndex: Int
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var spreadText: String = ""
    @State private var inboardText: String = ""
    @State private var oarLengthText: String = ""
    @State private var oarlockHeightText: String = ""
    @State private var pinPitchText: String = ""
    @State private var footHeightText: String = ""
    @State private var footAngleText: String = ""
    
    private var key: BoatSeatKey {
        // Use boat.name as the ID here, consistently with RiggingBuddyView
        BoatSeatKey(boatID: boat.name, seatIndex: seatIndex)
    }
    
    private var initialSetup: RigSetup {
        athlete.setup(for: key)
    }
    
    @State private var didLoad = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Seat & athlete")) {
                    HStack {
                        Text("Boat")
                        Spacer()
                        Text(boat.name)
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Seat")
                        Spacer()
                        Text(seatLabel(for: seatIndex))
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Athlete")
                        Spacer()
                        Text(athlete.name)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Section(header: Text("Rig for this seat")) {
                    rigFieldRow(title: "Spread (cm)", text: $spreadText)
                    rigFieldRow(title: "Inboard (cm)", text: $inboardText)
                    rigFieldRow(title: "Oar length (cm)", text: $oarLengthText)
                    rigFieldRow(title: "Oarlock height (cm)", text: $oarlockHeightText)
                    rigFieldRow(title: "Pin pitch (°)", text: $pinPitchText)
                    rigFieldRow(title: "Footstretcher height (cm)", text: $footHeightText)
                    rigFieldRow(title: "Footstretcher angle (°)", text: $footAngleText)
                }
            }
            .navigationTitle("Edit seat rig")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveChanges)
                }
            }
            .onAppear {
                if !didLoad {
                    loadFromSetup()
                    didLoad = true
                }
            }
        }
    }
    
    private func rigFieldRow(title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("", text: text)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .frame(maxWidth: 120)
        }
    }
    
    private func loadFromSetup() {
        let s = initialSetup
        spreadText = formatted(s.spread)
        inboardText = formatted(s.inboard)
        oarLengthText = formatted(s.oarLength)
        oarlockHeightText = formatted(s.oarlockHeight)
        pinPitchText = formatted(s.pinPitch)
        footHeightText = formatted(s.footHeight)
        footAngleText = formatted(s.footAngle)
    }
    
    private func formatted(_ value: Double) -> String {
        if value == floor(value) {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.2f", value)
        }
    }
    
    private func saveChanges() {
        var setup = initialSetup
        
        if let v = Double(spreadText) { setup.spread = v }
        if let v = Double(inboardText) { setup.inboard = v }
        if let v = Double(oarLengthText) { setup.oarLength = v }
//        if let v = Double(oarlockHeightText) { setup.oarlockHeightText = v } // <- will fix next line
        if let v = Double(oarlockHeightText) { setup.oarlockHeight = v }
        if let v = Double(pinPitchText) { setup.pinPitch = v }
        if let v = Double(footHeightText) { setup.footHeight = v }
        if let v = Double(footAngleText) { setup.footAngle = v }
        
        // Keep global release / catch
        setup.releaseAngle = initialSetup.releaseAngle
        setup.targetCatchAngle = initialSetup.targetCatchAngle
        
        athlete.setSetup(setup, for: key)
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
// MARK: - Preview

private let demoAthletesForEightSeatPreview: [Athlete] = {
    var a1 = Athlete(name: "Josh",   id: "josh",   defaultBoatModel: "CHULA 25 C")
    var a2 = Athlete(name: "Barn",   id: "barn",   defaultBoatModel: "C150 2018")
    var a3 = Athlete(name: "Geiger", id: "geiger", defaultBoatModel: "C150 2016")
    var a4 = Athlete(name: "Anawalt",id: "anawalt",defaultBoatModel: "C150 2016")
    
    // Tiny tweaks so you can see different rigs if you open the edit sheet
    var s2 = a2.defaultSetup
    s2.spread += 1.0
    a2.defaultSetup = s2
    
    var s3 = a3.defaultSetup
    s3.oarlockHeight += 0.5
    a3.defaultSetup = s3
    
    return [a1, a2, a3, a4]
}()

private let demoBoatForEightSeatPreview: Boat = {
    var boat = Boat(name: "C150-1", modelKey: "C150 2016", seats: 8)
    // Simple lineup: Josh stroke, Barn 7, Geiger 6, Anawalt 5
    boat.seatAssignments[7] = "josh"
    boat.seatAssignments[6] = "barn"
    boat.seatAssignments[5] = "geiger"
    boat.seatAssignments[4] = "anawalt"
    return boat
}()

struct EightSeatAssignmentPreviewWrapper: View {
    @State var athletes: [Athlete] = demoAthletesForEightSeatPreview
    @State var boat: Boat = demoBoatForEightSeatPreview
    
    var body: some View {
        NavigationStack {
            EightSeatAssignmentView(
                athletes: $athletes,
                boat: $boat
            )
        }
    }
}

#Preview {
    EightSeatAssignmentPreviewWrapper()
}
