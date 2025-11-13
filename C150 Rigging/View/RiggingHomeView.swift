//
//  RiggingHomeView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//


import SwiftUI

struct RiggingHomeView: View {
    @State private var athletes: [Athlete] = []
    
    var body: some View {
        TabView {
            AthletesListView(athletes: $athletes)
                .tabItem {
                    Label("Athletes", systemImage: "person.3")
                }
            
            RiggingBuddyView(athletes: athletes)
                .tabItem {
                    Label("Rigging", systemImage: "wrench.and.screwdriver")
                }
        }
    }
}

//
// MARK: - Preview Support
//

/// Demo data for preview only
private let demoAthletesForPreview: [Athlete] = {
    let josh = Athlete(name: "Josh", id: "josh", defaultBoatModel: "CHULA 25 C")
    let barn = Athlete(name: "Barn", id: "barn", defaultBoatModel: "C150 2018")
    
    // Modify Barn so preview shows differences
    var barnSetup = barn.defaultSetup
    barnSetup.spread += 1.0
    barn.defaultSetup = barnSetup
    
    return [josh, barn]
}()

/// Wrapper for preview — provides @State to RiggingHomeView
struct RiggingHomePreviewWrapper: View {
    @State var athletes: [Athlete] = demoAthletesForPreview
    
    var body: some View {
        TabView {
            AthletesListView(athletes: $athletes)
                .tabItem {
                    Label("Athletes", systemImage: "person.3")
                }
            
            RiggingBuddyView(athletes: athletes)
                .tabItem {
                    Label("Rigging", systemImage: "wrench.and.screwdriver")
                }
        }
    }
}

#Preview {
    RiggingHomePreviewWrapper()
}
