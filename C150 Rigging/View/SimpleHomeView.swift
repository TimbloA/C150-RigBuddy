//
//  SimpleHomeView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 20/11/2025.
//


import SwiftUI

// MARK: - MAIN HOME VIEW
struct SimpleHomeView: View {
    @State private var athletes: [Athlete] = []
    @State private var boats: [Boat] = []
    @State private var globalLineups: [GlobalLineup] = []
    
    @State private var showingAthletes = false
    @State private var showingCreateBoat = false
    @State private var showingLineups = false
    @State private var didLoad = false
    
    var body: some View {
        NavigationStack {
            Group {
                if boats.isEmpty {
                    ContentUnavailableView(
                        "No boats yet",
                        systemImage: "ferry.fill",
                        description: Text("Tap the + button to add your first shell.")
                    )
                } else {
                    List {
                        ForEach(boats.indices, id: \.self) { index in
                            let boat = boats[index]
                            NavigationLink {
                                BoatRiggingView(
                                    boat: $boats[index],
                                    athletes: $athletes,
                                    globalLineups: $globalLineups
                                )
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(boat.name)
                                            .font(.headline)
                                        Text(boat.modelKey)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(boat.seats)-seat")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { offsets in
                            boats.remove(atOffsets: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Rigging Buddy")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack {
                        Button {
                            showingAthletes = true
                        } label: {
                            Label("Athletes", systemImage: "person.3")
                        }
                        
                        Button {
                            showingLineups = true
                        } label: {
                            Label("Lineups", systemImage: "list.bullet.rectangle")
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCreateBoat = true
                    } label: {
                        Label("New boat", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAthletes) {
                AthletesListView(athletes: $athletes)
            }
            .sheet(isPresented: $showingCreateBoat) {
                SimpleCreateBoatView { newBoat in
                    boats.append(newBoat)
                }
            }
            .sheet(isPresented: $showingLineups) {
                GlobalLineupLibraryView(
                    athletes: $athletes,
                    globalLineups: $globalLineups
                )
            }
        }
        .onAppear {
            loadIfNeeded()
        }
        .onChange(of: athletes) { _ in saveAppData() }
        .onChange(of: boats) { _ in saveAppData() }
        .onChange(of: globalLineups) { _ in saveAppData() }
    }
    
    // MARK: - Persistence
    
    private func loadIfNeeded() {
        guard !didLoad else { return }
        didLoad = true
        
        let data = AppDataStore.shared.load()
        athletes = data.athletes
        boats = data.boats
        globalLineups = data.globalLineups
    }
    
    private func saveAppData() {
        let data = AppData(
            athletes: athletes,
            boats: boats,
            globalLineups: globalLineups
        )
        AppDataStore.shared.save(data)
    }
}

// MARK: - Preview

#Preview {
    SimpleHomeView()
}
// MARK: - SIMPLE CREATE BOAT SHEET

struct SimpleCreateBoatView: View {
    var onCreate: (Boat) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var selectedModel: String = ""
    @State private var seats: Int = 8
    
    private var availableModels: [String] {
        Array(DefaultRigData.empacherDefaults.keys).sorted()
    }
    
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
                
                Section(header: Text("Empacher model")) {
                    Picker("Model", selection: $selectedModel) {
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


struct BoatRiggingView: View {
    @Binding var boat: Boat
    @Binding var athletes: [Athlete]
    @Binding var globalLineups: [GlobalLineup]
    
    @State private var newLineupName: String = ""
    @State private var showingApplyGlobal = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                boatHeaderCard
                lineupCard
                
                if athletes.isEmpty {
                    Text("No athletes yet. Tap 'Athletes' on the previous screen to add them.")
                        .foregroundStyle(.secondary)
                        .padding(.top, 16)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach((0..<boat.seats).reversed(), id: \.self) { seatIndex in
                            SeatCardView(
                                seatIndex: seatIndex,
                                boat: $boat,
                                athletes: $athletes,
                                onSeatAssignmentsChange: seatAssignmentsDidChange
                            )
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(boat.name)
        .sheet(isPresented: $showingApplyGlobal) {
            ApplyGlobalLineupSheet(
                boat: $boat,
                athletes: athletes,
                globalLineups: globalLineups.filter { $0.seats == boat.seats }
            )
        }
    }
    
    // MARK: - Boat card
    
    private var boatHeaderCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(boat.name)
                .font(.title2.bold())
            Text(boat.modelKey)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 16) {
                Label("\(boat.seats)-seat", systemImage: "person.3.sequence")
                if let rig = boat.defaultRig {
                    Label("Spread \(rig.spread, specifier: "%.1f") cm", systemImage: "arrow.left.and.right")
                }
                Spacer()
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 1)
        
    }
    
    // MARK: - Lineup card
    
    private var lineupCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Lineups")
                    .font(.headline)
                Spacer()
                if boat.lineups.isEmpty {
                    Text("No saved lineups yet.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Picker("Active lineup", selection: Binding<UUID?>(
                        get: { boat.activeLineupID },
                        set: { newID in
                            boat.activeLineupID = newID
                            if let id = newID,
                               let lineup = boat.lineups.first(where: { $0.id == id }) {
                                boat.seatAssignments = lineup.seatAssignments
                            }
                        }
                    )) {
                        Text("None").tag(UUID?.none)
                        ForEach(boat.lineups) { lineup in
                            Text(lineup.name).tag(UUID?.some(lineup.id))
                        }
                    }
                }
                Spacer()
                Button("Apply from library") {
                    showingApplyGlobal = true
                }
            }
            
            
            
//            HStack {
//                TextField("Lineup name (e.g. Varsity 8)", text: $newLineupName)
//                    .textFieldStyle(.roundedBorder)
//                
//                Button("Save") {
//                    saveCurrentLineup()
//                }
//                .disabled(newLineupName.trimmingCharacters(in: .whitespaces).isEmpty)
//            }
//            .font(.footnote)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 1)
    }
    
    // MARK: - Actions
    
    private func saveCurrentLineup() {
        let trimmed = newLineupName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        // Save as local boat lineup
        let lineup = Lineup(
            name: trimmed,
            seatAssignments: boat.seatAssignments
        )
        boat.lineups.append(lineup)
        boat.activeLineupID = lineup.id
        
        // Also save/update in global library so it can be used on other boats
        if let idx = globalLineups.firstIndex(where: { $0.name == trimmed && $0.seats == boat.seats }) {
            globalLineups[idx].seatAssignments = boat.seatAssignments
        } else {
            let global = GlobalLineup(
                name: trimmed,
                seats: boat.seats,
                seatAssignments: boat.seatAssignments
            )
            globalLineups.append(global)
        }
        
        newLineupName = ""
    }
    
    /// Whenever seatAssignments change (because you swapped someone),
    /// keep the active lineup's stored seats in sync.
    private func seatAssignmentsDidChange() {
        // 1) Update the active lineup on this boat
        if let activeID = boat.activeLineupID,
           let idx = boat.lineups.firstIndex(where: { $0.id == activeID }) {
            
            boat.lineups[idx].seatAssignments = boat.seatAssignments
            
            // 2) Also sync to the global lineup library (same name + seats)
            let lineupName = boat.lineups[idx].name
            if let gIdx = globalLineups.firstIndex(
                where: { $0.name == lineupName && $0.seats == boat.seats }
            ) {
                globalLineups[gIdx].seatAssignments = boat.seatAssignments
            }
        }
    }
}

// MARK: - RIG VIEW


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
        BoatSeatKey(boatID: boat.name, seatIndex: seatIndex)
    }
    
    private var initialSetup: RigSetup {
        athlete.setup(for: key)
    }
    
    @State private var didLoad = false
    
    var body: some View {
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
        if let v = Double(oarlockHeightText) { setup.oarlockHeight = v }
        if let v = Double(pinPitchText) { setup.pinPitch = v }
        if let v = Double(footHeightText) { setup.footHeight = v }
        if let v = Double(footAngleText) { setup.footAngle = v }
        
        // Keep global release / catch from defaults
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

// MARK: - Seat card (same logic as before, now only calls onSeatAssignmentsChange)

private struct SeatCardView: View {
    let seatIndex: Int
    @Binding var boat: Boat
    @Binding var athletes: [Athlete]
    var onSeatAssignmentsChange: () -> Void
    
    @State private var swapToAthlete: Athlete?
    @State private var showingEditRig = false
    
    private var currentAthlete: Athlete? {
        if let id = boat.seatAssignments[seatIndex] {
            return athletes.first(where: { $0.id == id })
        }
        return nil
    }
    
    private var key: BoatSeatKey {
        BoatSeatKey(boatID: boat.name, seatIndex: seatIndex)
    }
    
    private var changes: [RigChange] {
        guard let from = currentAthlete, let to = swapToAthlete else { return [] }
        return suggestedChanges(boatSeatKey: key, from: from, to: to)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text(seatLabel(for: seatIndex))
                    .font(.headline)
                Spacer()
            }
            
            // Current athlete
            Picker("Current", selection: Binding<Athlete?>(
                get: { currentAthlete },
                set: { newValue in
                    if let athlete = newValue {
                        boat.seatAssignments[seatIndex] = athlete.id
                    } else {
                        boat.seatAssignments.removeValue(forKey: seatIndex)
                    }
                    onSeatAssignmentsChange()
                }
            )) {
                Text("Empty").tag(Athlete?.none)
                ForEach(athletes) { athlete in
                    Text(athlete.name).tag(Athlete?.some(athlete))
                }
            }
            
            // Swap to athlete
            Picker("Swap to", selection: $swapToAthlete) {
                Text("Select…").tag(Athlete?.none)
                ForEach(athletes) { athlete in
                    Text(athlete.name).tag(Athlete?.some(athlete))
                }
            }
            
            // Rigging suggestions
            if currentAthlete == nil {
                Text("Assign a current athlete to see rigging suggestions.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if swapToAthlete == nil {
                Text("Select a 'Swap to' athlete to see rigging changes.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if changes.isEmpty {
                Text("No changes needed — rigs match for this seat.")
                    .font(.caption)
                    .foregroundStyle(.green)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(changes) { change in
                        Text("• \(change.description)")
                            .font(.caption)
                    }
                }
            }
            
            // Buttons row
            HStack {
                Button("Apply swap & confirm") {
                    applySwapAndConfirm()
                }
                .disabled(swapToAthlete == nil)
                
                Spacer()
                
                Button("Edit rig") {
                    showingEditRig = true
                }
                .disabled(currentAthlete == nil)
            }
            .font(.footnote)
        }
        .padding()
        .background(.thickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 1)
        .sheet(isPresented: $showingEditRig) {
            if let id = boat.seatAssignments[seatIndex],
               let idx = athletes.firstIndex(where: { $0.id == id }) {
                EditSeatRigView(
                    athlete: $athletes[idx],   // ✅ Binding<Athlete>
                    boat: boat,
                    seatIndex: seatIndex
                )
            } else {
                Text("Assign an athlete first.")
                    .padding()
            }
        }
    }
    
    private func applySwapAndConfirm() {
        guard let swap = swapToAthlete else { return }
        boat.seatAssignments[seatIndex] = swap.id
        onSeatAssignmentsChange()
        swapToAthlete = nil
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
// MARK: - Apply global lineup sheet

private struct ApplyGlobalLineupSheet: View {
    @Binding var boat: Boat
    let athletes: [Athlete]
    let globalLineups: [GlobalLineup] // already filtered by seats
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                if globalLineups.isEmpty {
                    Text("No global lineups with \(boat.seats) seats yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(globalLineups) { lineup in
                        Button {
                            apply(lineup)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(lineup.name)
                                    .font(.headline)
                                Text("\(lineup.seats)-seat lineup")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Apply lineup")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
    
    private func apply(_ lineup: GlobalLineup) {
        // 1) Apply to current boat's working seats
        boat.seatAssignments = lineup.seatAssignments
        
        // 2) Create/update a local lineup with the same name on this boat
        if let idx = boat.lineups.firstIndex(where: { $0.name == lineup.name }) {
            boat.lineups[idx].seatAssignments = lineup.seatAssignments
            boat.activeLineupID = boat.lineups[idx].id
        } else {
            let local = Lineup(
                name: lineup.name,
                seatAssignments: lineup.seatAssignments
            )
            boat.lineups.append(local)
            boat.activeLineupID = local.id
        }
        
        dismiss()
    }
}
// MARK: - PREVIEW

#Preview {
    // demo athletes
    let josh = Athlete(name: "Josh", id: "josh", defaultBoatModel: "CHULA 25 C")
    let barn = Athlete(name: "Barn", id: "barn", defaultBoatModel: "C150 2018")
    
    var boat = Boat(name: "C150-1", modelKey: "C150 2016", seats: 8)
    boat.seatAssignments[7] = "josh"
    
    return SimpleHomePreviewWrapper(
        initialAthletes: [josh, barn],
        initialBoats: [boat]
    )
}

// Simple preview wrapper to feed @State
struct SimpleHomePreviewWrapper: View {
    @State var athletes: [Athlete]
    @State var boats: [Boat]
    
    init(initialAthletes: [Athlete], initialBoats: [Boat]) {
        _athletes = State(initialValue: initialAthletes)
        _boats = State(initialValue: initialBoats)
    }
    
    var body: some View {
        SimpleHomeView()
    }
}
