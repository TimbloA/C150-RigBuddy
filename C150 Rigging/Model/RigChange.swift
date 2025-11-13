//
//  RigChange.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import Foundation

/// One specific change between two rig setups.
struct RigChange: Identifiable {
    let id = UUID()
    let fieldName: String      // e.g. "Spread"
    let delta: Double          // new - old (in the units of that field)
    let description: String    // e.g. "Narrow spread by 1.5 cm"
}

/// Computes the differences between two athletes' setups
/// for the same Empacher shell + seat.
func suggestedChanges(
    boatSeatKey: BoatSeatKey,
    from previousAthlete: Athlete,
    to newAthlete: Athlete
) -> [RigChange] {
    let oldSetup = previousAthlete.setup(for: boatSeatKey)
    let newSetup = newAthlete.setup(for: boatSeatKey)
    
    var changes: [RigChange] = []
    
    func makeChange(
        label: String,
        unit: String,
        old: Double,
        new: Double,
        raiseWord: String? = nil,       // for “Raise/Lower” cases
        widenWord: String? = nil        // for “Widen/Narrow” cases
    ) -> RigChange? {
        let delta = new - old
        guard abs(delta) > 0.01 else { return nil }   // ignore tiny noise
        
        let magnitude = abs(delta)
        let direction: String
        
        if let raiseWord {
            // height-style field
            direction = delta > 0 ? raiseWord : "Lower"
        } else if let widenWord {
            // width-style field
            direction = delta > 0 ? widenWord : "Narrow"
        } else {
            direction = delta > 0 ? "Increase" : "Decrease"
        }
        
        let description = "\(direction) \(label.lowercased()) by \(String(format: "%.2f", magnitude)) \(unit)"
        
        return RigChange(
            fieldName: label,
            delta: delta,
            description: description
        )
    }
    
    // Spread (cm)
    if let change = makeChange(
        label: "Spread",
        unit: "cm",
        old: oldSetup.spread,
        new: newSetup.spread,
        widenWord: "Widen"
    ) {
        changes.append(change)
    }
    
    // Inboard (cm)
    if let change = makeChange(
        label: "Inboard",
        unit: "cm",
        old: oldSetup.inboard,
        new: newSetup.inboard
    ) {
        changes.append(change)
    }
    
    // Oar length (cm)
    if let change = makeChange(
        label: "Oar length",
        unit: "cm",
        old: oldSetup.oarLength,
        new: newSetup.oarLength
    ) {
        changes.append(change)
    }
    
    // Oarlock height (cm)
    if let change = makeChange(
        label: "Oarlock height",
        unit: "cm",
        old: oldSetup.oarlockHeight,
        new: newSetup.oarlockHeight,
        raiseWord: "Raise"
    ) {
        changes.append(change)
    }
    
    // Pin pitch (degrees)
    if let change = makeChange(
        label: "Pin pitch",
        unit: "°",
        old: oldSetup.pinPitch,
        new: newSetup.pinPitch
    ) {
        changes.append(change)
    }
    
    // Footstretcher height (cm)
    if let change = makeChange(
        label: "Footstretcher height",
        unit: "cm",
        old: oldSetup.footHeight,
        new: newSetup.footHeight,
        raiseWord: "Raise"
    ) {
        changes.append(change)
    }
    
    // Footstretcher angle (degrees)
    if let change = makeChange(
        label: "Footstretcher angle",
        unit: "°",
        old: oldSetup.footAngle,
        new: newSetup.footAngle
    ) {
        changes.append(change)
    }
    
    // Release angle (degrees)
    if let change = makeChange(
        label: "Release angle",
        unit: "°",
        old: oldSetup.releaseAngle,
        new: newSetup.releaseAngle
    ) {
        changes.append(change)
    }
    
    // Target catch angle (degrees)
    if let change = makeChange(
        label: "Target catch angle",
        unit: "°",
        old: oldSetup.targetCatchAngle,
        new: newSetup.targetCatchAngle
    ) {
        changes.append(change)
    }
    
    return changes
}
