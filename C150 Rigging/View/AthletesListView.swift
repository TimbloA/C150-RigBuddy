//
//  AthletesListView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import SwiftUI

struct AthletesListView: View {
    @Binding var athletes: [Athlete]
    
    @State private var showingCreate = false
    
    var body: some View {
        NavigationStack {
            Group {
                if athletes.isEmpty {
                    ContentUnavailableView(
                        "No athletes yet",
                        systemImage: "person.2.badge.plus",
                        description: Text("Tap the + button to add your first athlete.")
                    )
                } else {
                    List {
                        ForEach(athletes.indices, id: \.self) { index in
                            NavigationLink {
                                AthleteDetailView(athlete: $athletes[index])
                            } label: {
                                AthleteRowView(athlete: athletes[index])
                            }
                        }
                        .onDelete { offsets in
                            athletes.remove(atOffsets: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Athletes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCreate = true
                    } label: {
                        Label("New athlete", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreate) {
                CreateAthleteView(
                    availableBoatModels: Array(DefaultRigData.empacherDefaults.keys).sorted(),
                    onCreate: { newAthlete in
                        athletes.append(newAthlete)
                    }
                )
            }
        }
    }
    
    // MARK: - Helpers
    
    private func deleteAthletes(at offsets: IndexSet) {
        athletes.remove(atOffsets: offsets)
    }
}

// MARK: - Row view

struct AthleteRowView: View {
    let athlete: Athlete
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(athlete.name)
                    .font(.headline)
                Spacer()
                Text(athlete.id)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            let s = athlete.defaultSetup
            HStack(spacing: 16) {
                Label("\(s.spread, specifier: "%.1f") cm", systemImage: "arrow.left.and.right")
                Label("\(s.inboard, specifier: "%.1f") cm", systemImage: "line.horizontal.3.decrease.circle")
                Label("\(s.oarLength, specifier: "%.0f") cm", systemImage: "ruler")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Detail view (now editable)

struct AthleteDetailView: View {
    @Binding var athlete: Athlete
    @State private var showingEdit = false
    
    var body: some View {
        Form {
            Section(header: Text("Identity")) {
                HStack {
                    Text("Name")
                    Spacer()
                    Text(athlete.name)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("ID")
                    Spacer()
                    Text(athlete.id)
                        .foregroundStyle(.secondary)
                }
            }
            
            Section(header: Text("Default rig setup")) {
                let s = athlete.defaultSetup
                
                rigRow("Spread", value: s.spread, unit: "cm")
                rigRow("Inboard", value: s.inboard, unit: "cm")
                rigRow("Oar length", value: s.oarLength, unit: "cm")
                rigRow("Oarlock height", value: s.oarlockHeight, unit: "cm")
                rigRow("Pin pitch", value: s.pinPitch, unit: "°")
                rigRow("Footstretcher height", value: s.footHeight, unit: "cm")
                rigRow("Footstretcher angle", value: s.footAngle, unit: "°")
//                rigRow("Release angle (global)", value: s.releaseAngle, unit: "°")
//                rigRow("Catch angle (global)", value: s.targetCatchAngle, unit: "°")
            }
        }
        .navigationTitle(athlete.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showingEdit = true
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EditAthleteView(athlete: $athlete)
        }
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

// MARK: - Edit view (edit rig only)

struct EditAthleteView: View {
    @Binding var athlete: Athlete
    @Environment(\.dismiss) private var dismiss
    
    @State private var spreadText: String = ""
    @State private var inboardText: String = ""
    @State private var oarLengthText: String = ""
    @State private var oarlockHeightText: String = ""
    @State private var pinPitchText: String = ""
    @State private var footHeightText: String = ""
    @State private var footAngleText: String = ""
    
    private var idealReleaseAngle: Double { athlete.defaultSetup.releaseAngle }
    private var idealCatchAngle: Double { athlete.defaultSetup.targetCatchAngle }
    
    @State private var didLoadInitialValues = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Athlete")) {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(athlete.name)
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("ID")
                        Spacer()
                        Text(athlete.id)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Section(header: Text("Edit default rig setup")) {
                    rigFieldRow(title: "Spread (cm)", text: $spreadText)
                    rigFieldRow(title: "Inboard (cm)", text: $inboardText)
                    rigFieldRow(title: "Oar length (cm)", text: $oarLengthText)
                    rigFieldRow(title: "Oarlock height (cm)", text: $oarlockHeightText)
                    rigFieldRow(title: "Pin pitch (°)", text: $pinPitchText)
                    rigFieldRow(title: "Footstretcher height (cm)", text: $footHeightText)
                    rigFieldRow(title: "Footstretcher angle (°)", text: $footAngleText)
                    
                    HStack {
                        Text("Release angle (global)")
                        Spacer()
                        Text("\(idealReleaseAngle, specifier: "%.0f")°")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Catch angle (global)")
                        Spacer()
                        Text("\(idealCatchAngle, specifier: "%.0f")°")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Edit rig")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveChanges)
                }
            }
            .onAppear {
                if !didLoadInitialValues {
                    loadFromAthlete()
                    didLoadInitialValues = true
                }
            }
        }
    }
    
    // MARK: - Helpers
    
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
    
    private func loadFromAthlete() {
        let s = athlete.defaultSetup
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
        var s = athlete.defaultSetup
        
        if let v = Double(spreadText) { s.spread = v }
        if let v = Double(inboardText) { s.inboard = v }
        if let v = Double(oarLengthText) { s.oarLength = v }
        if let v = Double(oarlockHeightText) { s.oarlockHeight = v }
        if let v = Double(pinPitchText) { s.pinPitch = v }
        if let v = Double(footHeightText) { s.footHeight = v }
        if let v = Double(footAngleText) { s.footAngle = v }
        
        // Keep the global angles as they are
        s.releaseAngle = idealReleaseAngle
        s.targetCatchAngle = idealCatchAngle
        
        athlete.defaultSetup = s
        dismiss()
    }
}

// MARK: - Preview

#Preview {
//    // Demo data
//    let josh = Athlete(name: "Josh", id: "josh", defaultBoatModel: "CHULA 25 C")
//    let barn = Athlete(name: "Barn", id: "barn", defaultBoatModel: "C150 2018")
//    
//    var barnSetup = barn.defaultSetup
//    barnSetup.spread += 1.0
//    barn.defaultSetup = barnSetup
//    
//    // Local array for the preview
//    let demoAthletes: [Athlete] = [josh, barn]
//    
//    // Use .constant(...) to create a Binding<[Athlete]> for previews
//    return AthletesListView(athletes: .constant(demoAthletes))
}
