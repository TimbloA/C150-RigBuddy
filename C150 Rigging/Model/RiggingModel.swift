//
//  RiggingModel.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 20/11/2025.
//

import Foundation

// MARK: - Core rigging model

struct RigSetup: Codable, Hashable {
    var spread: Double
    var inboard: Double
    var oarLength: Double
    var oarlockHeight: Double
    var pinPitch: Double
    var footHeight: Double
    var footAngle: Double
    var releaseAngle: Double
    var targetCatchAngle: Double
}

// Used to identify "this athlete in this boat & seat"
struct BoatSeatKey: Hashable, Codable {
    var boatID: String   // we’ve been using boat.name as ID in the UI
    var seatIndex: Int
}

// MARK: - Athlete

/// One athlete with a default rig and optional seat-specific overrides.
struct Athlete: Identifiable, Hashable, Codable {
    let id: String              // your custom ID (e.g. "josh")
    var name: String
    var defaultBoatModel: String
    
    /// Global default setup for this athlete (starting point).
    var defaultSetup: RigSetup
    
    /// Overrides for specific boat + seat.
    var setupsByBoatSeat: [BoatSeatKey: RigSetup] = [:]
    
    init(
        name: String,
        id: String,
        defaultBoatModel: String
    ) {
        self.id = id
        self.name = name
        self.defaultBoatModel = defaultBoatModel
        
        // Pull defaults from your Empacher table if available,
        // otherwise fall back to something sane.
        if let base = DefaultRigData.empacherDefaults[defaultBoatModel] {
            self.defaultSetup = base
        } else {
            self.defaultSetup = RigSetup(
                spread: 83.0,
                inboard: 113.0,
                oarLength: 372.0,
                oarlockHeight: 16.0,
                pinPitch: 1.0,
                footHeight: 15.0,
                footAngle: 40.0,
                releaseAngle: 32.0,
                targetCatchAngle: -58.0
            )
        }
    }
    
    // MARK: rig helpers
    
    mutating func setSetup(_ setup: RigSetup, for key: BoatSeatKey) {
        setupsByBoatSeat[key] = setup
    }
    
    func setup(for key: BoatSeatKey) -> RigSetup {
        if let custom = setupsByBoatSeat[key] {
            return custom
        }
        return defaultSetup
    }
    
    // MARK: Codable (custom for setupsByBoatSeat)
    
    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case defaultBoatModel
        case defaultSetup
        case seatSetups
    }
    
    private struct SeatSetupRecord: Codable {
        let boatID: String
        let seatIndex: Int
        let setup: RigSetup
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        defaultBoatModel = try container.decode(String.self, forKey: .defaultBoatModel)
        defaultSetup = try container.decode(RigSetup.self, forKey: .defaultSetup)
        
        let records = try container.decodeIfPresent([SeatSetupRecord].self, forKey: .seatSetups) ?? []
        var dict: [BoatSeatKey: RigSetup] = [:]
        for record in records {
            let key = BoatSeatKey(boatID: record.boatID, seatIndex: record.seatIndex)
            dict[key] = record.setup
        }
        setupsByBoatSeat = dict
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(defaultBoatModel, forKey: .defaultBoatModel)
        try container.encode(defaultSetup, forKey: .defaultSetup)
        
        let records: [SeatSetupRecord] = setupsByBoatSeat.map { (key, setup) in
            SeatSetupRecord(boatID: key.boatID, seatIndex: key.seatIndex, setup: setup)
        }
        try container.encode(records, forKey: .seatSetups)
    }
}

// MARK: - Lineups

/// Boat-specific saved lineup
struct Lineup: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var seatAssignments: [Int: String]  // seatIndex -> athlete.id
    
    init(
        name: String,
        seatAssignments: [Int: String],
        id: UUID = UUID()
    ) {
        self.id = id
        self.name = name
        self.seatAssignments = seatAssignments
    }
}

/// Global lineup template not tied to a specific boat
struct GlobalLineup: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String           // "Varsity 8", "2V"
    var seats: Int             // 1,2,4,8 etc.
    var seatAssignments: [Int: String]
    
    init(
        name: String,
        seats: Int,
        seatAssignments: [Int: String] = [:],
        id: UUID = UUID()
    ) {
        self.id = id
        self.name = name
        self.seats = seats
        self.seatAssignments = seatAssignments
    }
}

// MARK: - Boat

/// A physical shell in your fleet.
struct Boat: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String          // e.g. "C150-1", "Chula C"
    var modelKey: String      // must match a DefaultRigData key
    var seats: Int            // 1,2,4,8 etc.
    
    /// Current working seat assignments: seatIndex -> athlete.id
    var seatAssignments: [Int: String]
    
    /// Saved lineups for this boat.
    var lineups: [Lineup]
    
    /// Which lineup is currently active (if any).
    var activeLineupID: UUID?
    
    init(
        name: String,
        modelKey: String,
        seats: Int = 8,
        seatAssignments: [Int: String] = [:],
        lineups: [Lineup] = [],
        activeLineupID: UUID? = nil,
        id: UUID = UUID()
    ) {
        self.id = id
        self.name = name
        self.modelKey = modelKey
        self.seats = seats
        self.seatAssignments = seatAssignments
        self.lineups = lineups
        self.activeLineupID = activeLineupID
    }
    
    /// Default rig for this model (not stored in JSON – derived)
    var defaultRig: RigSetup? {
        DefaultRigData.empacherDefaults[modelKey]
    }
}
