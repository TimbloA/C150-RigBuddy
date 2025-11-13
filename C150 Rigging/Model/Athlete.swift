//
//  Athlete.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//
import Foundation

/// Full per-seat rig configuration for one athlete in one setup.
/// Units:
/// - spread, inboard, oarLength, footHeight: cm
/// - oarlockHeight: cm
/// - pinPitch, footAngle, releaseAngle, targetCatchAngle: degrees
struct RigSetup {
    var spread: Double               // cm
    var inboard: Double              // cm
    var oarLength: Double            // cm
    var oarlockHeight: Double        // cm
    var pinPitch: Double             // degrees
    var footHeight: Double           // cm
    var footAngle: Double            // degrees
    var releaseAngle: Double         // degrees (positive = at finish)
    var targetCatchAngle: Double     // degrees (negative = at catch)
}

/// Identifies a specific seat in a specific shell (e.g. Empacher 8+ "CHULA 25 C")
struct BoatSeatKey: Hashable {
    let boatID: String       // e.g. "2016"
    let seatIndex: Int       // 0 = bow, 7 = stroke in an eight
}

class Athlete {
    let name: String
    let id: String
    
    /// Default rig setup if no boat/seat-specific setup exists
    var defaultSetup: RigSetup
    
    /// Specific setups for particular Empacher shells / seats
    /// Keyed by BoatSeatKey so an athlete can have different numbers
    /// in different boats (e.g. "CHULA 25 C", seat 7 vs seat 3)
    var setupsByBoatSeat: [BoatSeatKey: RigSetup]
    
    /// `defaultBoatModel` should match a key in `DefaultRigData.empacherDefaults`,
    /// for example: "C150 2016", "C150 2018", "CHULA 25 C", etc.
    init(name: String, id: String, defaultBoatModel: String = "CHULA 25 C") {
        self.name = name
        self.id = id
        
        // Try to pull from the Empacher lookup. If it fails, fall back to a generic setup.
        if let fromDefaults = DefaultRigData.empacherDefaults[defaultBoatModel] {
            self.defaultSetup = fromDefaults
        } else if let chula = DefaultRigData.empacherDefaults["CHULA 25 C"] {
            self.defaultSetup = chula
        } else {
            // Last-ditch generic numbers so the app never crashes.
            self.defaultSetup = RigSetup(
                spread: 83.0,
                inboard: 113.0,
                oarLength: 372.0,
                oarlockHeight: 16.0,   // 16 cm as you specified
                pinPitch: 1.0,
                footHeight: 15.0,
                footAngle: 40.0,
                releaseAngle: 32.0,    // ideal release
                targetCatchAngle: -58.0 // ideal catch
            )
        }
        
        self.setupsByBoatSeat = [:]
    }
    
    /// Returns the preferred setup for a given Empacher shell + seat,
    /// falling back to the athlete's default rig if none is stored yet.
    func setup(for key: BoatSeatKey) -> RigSetup {
        setupsByBoatSeat[key] ?? defaultSetup
    }
    
    /// Store or update a specific setup for a given Empacher shell + seat.
    func setSetup(_ setup: RigSetup, for key: BoatSeatKey) {
        setupsByBoatSeat[key] = setup
    }
}

// MARK: - Protocol conformances for use in SwiftUI pickers

extension Athlete: Identifiable, Hashable {
    static func == (lhs: Athlete, rhs: Athlete) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
