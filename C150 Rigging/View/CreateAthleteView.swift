//
//  CreateAthleteView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import SwiftUI//
//  CreateAthleteView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//

import SwiftUI

struct CreateAthleteView: View {
    /// Available Empacher shell models (keys from DefaultRigData.empacherDefaults)
    let availableBoatModels: [String]
    
    /// Called when the user successfully creates an athlete
    var onCreate: (Athlete) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    // Identity
    @State private var name: String = ""
    @State private var customID: String = ""
    
    // Boat model used for defaults
    @State private var selectedBoatModel: String = ""
    
    // Optional rig customisation toggle
    @State private var customiseRig: Bool = false
    
    // Rig fields as text for flexible editing
    @State private var spreadText: String = ""
    @State private var inboardText: String = ""
    @State private var oarLengthText: String = ""
    @State private var oarlockHeightText: String = ""
    @State private var pinPitchText: String = ""
    @State private var footHeightText: String = ""
    @State private var footAngleText: String = ""
    
    // Global angles
    private let idealReleaseAngle = 32.0
    private let idealCatchAngle = -58.0
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            Form {
                identitySection
                boatModelSection
                rigSection
            }
            .navigationTitle("New Athlete")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create", action: createAthlete)
                        .disabled(!canCreate)
                }
            }
            .onAppear {
                if selectedBoatModel.isEmpty {
                    selectedBoatModel = availableBoatModels.first ?? "CHULA 25 C"
                    // Pre-load rig fields so they're ready if user customises
                    applyDefaults(for: selectedBoatModel)
                }
            }
            .onChange(of: name) { newName in
                autoSuggestID(from: newName)
            }
        }
    }
    
    // MARK: - Sections
    
    private var identitySection: some View {
        Section(header: Text("Identity")) {
            TextField("Name", text: $name)
            
            TextField("UNI ID (e.g. at1234)", text: $customID)
                .textInputAutocapitalization(.none)
                .autocorrectionDisabled()
        }
    }
    
    private var boatModelSection: some View {
        Section(header: Text("Default Empacher shell")) {
            Picker("Boat model", selection: $selectedBoatModel) {
                ForEach(availableBoatModels, id: \.self) { model in
                    Text(model).tag(model)
                }
            }
            .onChange(of: selectedBoatModel) { newValue in
                // If user hasn't started customising yet, keep rig fields in sync
                if !customiseRig {
                    applyDefaults(for: newValue)
                }
            }
            
            if let setup = DefaultRigData.empacherDefaults[selectedBoatModel] {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Shell defaults")
                        .font(.subheadline.bold())
                    Text("Spread \(setup.spread, specifier: "%.1f") cm, inboard \(setup.inboard, specifier: "%.1f") cm, oar \(setup.oarLength, specifier: "%.1f") cm, height \(setup.oarlockHeight, specifier: "%.1f") cm")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private var rigSection: some View {
        Section(
            header: Text("Default rig setup"),
            footer: Text("Leave this off to use the shell defaults above. Turn on to give this athlete a personal baseline rig.")
                .font(.caption)
                .foregroundStyle(.secondary)
        ) {
            Toggle("Customise rig from shell defaults", isOn: $customiseRig)
                .onChange(of: customiseRig) { isOn in
                    if isOn {
                        // When user first toggles on, ensure fields are populated from defaults
                        applyDefaults(for: selectedBoatModel)
                    }
                }
            
            if customiseRig {
                rigFieldRow(title: "Spread (cm)", text: $spreadText)
                rigFieldRow(title: "Inboard (cm)", text: $inboardText)
                rigFieldRow(title: "Oar length (cm)", text: $oarLengthText)
                rigFieldRow(title: "Oarlock height (cm)", text: $oarlockHeightText)
                rigFieldRow(title: "Pin pitch (°)", text: $pinPitchText)
                rigFieldRow(title: "Footstretcher height (cm)", text: $footHeightText)
                rigFieldRow(title: "Footstretcher angle (°)", text: $footAngleText)
                
                Button("Reset rig to \(selectedBoatModel) defaults") {
                    applyDefaults(for: selectedBoatModel)
                }
                .font(.footnote)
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
    
    // MARK: - Helpers
    
    private var canCreate: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !customID.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    private func applyDefaults(for model: String) {
        guard let setup = DefaultRigData.empacherDefaults[model] else { return }
        
        spreadText = formatted(setup.spread)
        inboardText = formatted(setup.inboard)
        oarLengthText = formatted(setup.oarLength)
        oarlockHeightText = formatted(setup.oarlockHeight)
        pinPitchText = formatted(setup.pinPitch)
        footHeightText = formatted(setup.footHeight)
        footAngleText = formatted(setup.footAngle)
    }
    
    private func formatted(_ value: Double) -> String {
        let intVal = Int(value)
        return value == Double(intVal) ? "\(intVal)" : String(format: "%.2f", value)
    }
    
    private func doubleOrDefault(_ text: String, fallback: Double) -> Double {
        Double(text) ?? fallback
    }
    
    private func autoSuggestID(from name: String) {
        // Only suggest if user hasn't typed one yet
        guard customID.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        // Simple suggestion: lowercased, no spaces
        let suggestion = trimmed
            .components(separatedBy: .whitespaces)
            .joined()
            .lowercased()
        
        customID = suggestion
    }
    
    private func createAthlete() {
        guard canCreate else { return }
        
        // Base from shell defaults (or generic)
        let base = DefaultRigData.empacherDefaults[selectedBoatModel] ?? RigSetup(
            spread: 83.0,
            inboard: 113.0,
            oarLength: 372.0,
            oarlockHeight: 16.0,
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: idealReleaseAngle,
            targetCatchAngle: idealCatchAngle
        )
        
        var setup = base
        
        if customiseRig {
            setup.spread = doubleOrDefault(spreadText, fallback: base.spread)
            setup.inboard = doubleOrDefault(inboardText, fallback: base.inboard)
            setup.oarLength = doubleOrDefault(oarLengthText, fallback: base.oarLength)
            setup.oarlockHeight = doubleOrDefault(oarlockHeightText, fallback: base.oarlockHeight)
            setup.pinPitch = doubleOrDefault(pinPitchText, fallback: base.pinPitch)
            setup.footHeight = doubleOrDefault(footHeightText, fallback: base.footHeight)
            setup.footAngle = doubleOrDefault(footAngleText, fallback: base.footAngle)
        }
        
        // Ensure global angles set
        setup.releaseAngle = idealReleaseAngle
        setup.targetCatchAngle = idealCatchAngle
        
        var athlete = Athlete(
            name: name,
            id: customID,
            defaultBoatModel: selectedBoatModel
        )
        athlete.defaultSetup = setup
        
        onCreate(athlete)
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    let models = Array(DefaultRigData.empacherDefaults.keys).sorted()
    
    return CreateAthleteView(
        availableBoatModels: models,
        onCreate: { newAthlete in
            print("Created athlete: \(newAthlete.name) (\(newAthlete.id))")
        }
    )
}

