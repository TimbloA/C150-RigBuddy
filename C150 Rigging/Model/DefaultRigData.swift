//
//  DefaultRigData.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import Foundation

/// Default Empacher geometry per shell, based on your rigging chart.
/// You can tweak or add rows here directly as your fleet changes.
struct DefaultRigData {
    
    // All units in cm / degrees as per RigSetup.
    static let empacherDefaults: [String: RigSetup] = [
        // ---- C150 shells ----
        "C150 2016": RigSetup(
            spread: 83.25,
            inboard: 114.0,
            oarLength: 374.0,
            oarlockHeight: 16.0,    // 16 cm
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: 32.0,
            targetCatchAngle: -58.0
        ),
        
        "C150 2018": RigSetup(
            spread: 83.25,
            inboard: 113.5,
            oarLength: 374.0,
            oarlockHeight: 16.0,
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: 32.0,
            targetCatchAngle: -58.0
        ),
        
        "C150 2022": RigSetup(
            spread: 83.5,
            inboard: 114.0,
            oarLength: 375.0,
            oarlockHeight: 16.0,
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: 32.0,
            targetCatchAngle: -58.0
        ),
        
        // ---- CHULA shells ----
        "CHULA 25 A": RigSetup(
            spread: 84.0,
            inboard: 114.0,
            oarLength: 376.0,
            oarlockHeight: 16.0,
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: 32.0,
            targetCatchAngle: -58.0
        ),
        
        "CHULA 25 B": RigSetup(
            spread: 83.5,
            inboard: 113.5,
            oarLength: 374.5,
            oarlockHeight: 16.0,
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: 32.0,
            targetCatchAngle: -58.0
        ),
        
        // Highlighted in your screenshot
        "CHULA 25 C": RigSetup(
            spread: 83.0,
            inboard: 113.0,
            oarLength: 372.0,
            oarlockHeight: 16.0,
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: 32.0,
            targetCatchAngle: -58.0
        ),
        
        // ---- 1V SB25 ----
        "1V SB25": RigSetup(
            spread: 83.5,
            inboard: 113.5,
            oarLength: 374.0,
            oarlockHeight: 16.0,
            pinPitch: 1.0,
            footHeight: 15.0,
            footAngle: 40.0,
            releaseAngle: 32.0,
            targetCatchAngle: -58.0
        )
    ]
}
