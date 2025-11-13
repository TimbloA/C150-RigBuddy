//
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
    
    // Rig fields as text so they’re easy to edit
    @State private var spreadText: String = ""
    @State private var inboardText: String = ""
    @State private var oarLengthText: String = ""
    @State private var oarlockHeightText: String = ""
    @State private var pinPitchText: String = ""
    @State private var footHeightText: String = ""
    @State private var footAngleText: String = ""
    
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
                    applyDefaults(for: selectedBoatModel)
                }
            }
        }
    }
    
    // MARK: - Sections
    
    private var identitySection: some View {
        Section(header: Text("Identity")) {
            TextField("Name", text: $name)
            TextField("UNI ID", text: $customID)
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
                applyDefaults(for: newValue)
            }
            
            Button("Reset to \(selectedBoatModel) defaults") {
                applyDefaults(for: selectedBoatModel)
            }
        }
    }
    
    private var rigSection: some View {
        Section(header: Text("Default rig setup")) {
            rigFieldRow(title: "Spread (cm)", text: $spreadText)
            rigFieldRow(title: "Inboard (cm)", text: $inboardText)
            rigFieldRow(title: "Oar length (cm)", text: $oarLengthText)
            rigFieldRow(title: "Oarlock height (cm)", text: $oarlockHeightText)
            rigFieldRow(title: "Pin pitch (°)", text: $pinPitchText)
            rigFieldRow(title: "Footstretcher height (cm)", text: $footHeightText)
            rigFieldRow(title: "Footstretcher angle (°)", text: $footAngleText)
            
//            HStack {
//                Text("Release angle (global)")
//                Spacer()
//                Text("\(idealReleaseAngle, specifier: "%.0f")°")
//                    .foregroundStyle(.secondary)
//            }
//            
//            HStack {
//                Text("Catch angle (global)")
//                Spacer()
//                Text("\(idealCatchAngle, specifier: "%.0f")°")
//                    .foregroundStyle(.secondary)
//            }
        }
    }
    
    private func rigFieldRow(title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("",
                      text: text)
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
        if value == floor(value) {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.2f", value)
        }
    }
    
    private func createAthlete() {
        guard canCreate else { return }
        
        // Get the boat defaults as a fallback
        let base = DefaultRigData.empacherDefaults[selectedBoatModel]
        
        let setup = RigSetup(
            spread: Double(spreadText) ?? base?.spread ?? 83.0,
            inboard: Double(inboardText) ?? base?.inboard ?? 113.0,
            oarLength: Double(oarLengthText) ?? base?.oarLength ?? 372.0,
            oarlockHeight: Double(oarlockHeightText) ?? base?.oarlockHeight ?? 16.0,
            pinPitch: Double(pinPitchText) ?? base?.pinPitch ?? 1.0,
            footHeight: Double(footHeightText) ?? base?.footHeight ?? 15.0,
            footAngle: Double(footAngleText) ?? base?.footAngle ?? 40.0,
            releaseAngle: idealReleaseAngle,
            targetCatchAngle: idealCatchAngle
        )
        
        let athlete = Athlete(name: name, id: customID, defaultBoatModel: selectedBoatModel)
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
