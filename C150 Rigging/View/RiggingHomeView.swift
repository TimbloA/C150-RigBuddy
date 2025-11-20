//
//  RiggingHomeView.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 13/11/2025.
//
import SwiftUI

struct RiggingHomeView: View {
    @State private var athletes: [Athlete] = []
    @State private var boats: [Boat] = []
    
    var body: some View {
        TabView {
            AthletesListView(athletes: $athletes)
                .tabItem {
                    Label("Athletes", systemImage: "person.3")
                }
            
            FleetListView(boats: $boats, athletes: $athletes)
                .tabItem {
                    Label("Fleet", systemImage: "ferry.fill")
                }
            
            RiggingBuddyView(athletes: athletes, boats: boats)
                .tabItem {
                    Label("Rigging", systemImage: "wrench.and.screwdriver")
                }
        }
    }
}

//
// MARK: - Preview Support
//

private let demoAthletesForPreview: [Athlete] = {
    let josh = Athlete(name: "Josh", id: "josh", defaultBoatModel: "CHULA 25 C")
    var barn = Athlete(name: "Barn", id: "barn", defaultBoatModel: "C150 2018")
    
    var barnSetup = barn.defaultSetup
    barnSetup.spread += 1.0
    barn.defaultSetup = barnSetup
    
    return [josh, barn]
}()

private let demoBoatsForPreview: [Boat] = {
    var b1 = Boat(name: "C150-1", modelKey: "C150 2016", seats: 8)
    b1.seatAssignments[7] = "josh"
    var b2 = Boat(name: "Chula C", modelKey: "CHULA 25 C", seats: 8)
    b2.seatAssignments[0] = "barn"
    return [b1, b2]
}()

struct RiggingHomePreviewWrapper: View {
    @State var athletes: [Athlete] = demoAthletesForPreview
    @State var boats: [Boat] = demoBoatsForPreview
    
    var body: some View {
        TabView {
            AthletesListView(athletes: $athletes)
                .tabItem {
                    Label("Athletes", systemImage: "person.3")
                }
            
            FleetListView(boats: $boats, athletes: $athletes)
                .tabItem {
                    Label("Fleet", systemImage: "ferry.fill")
                }
            
            RiggingBuddyView(athletes: athletes, boats: boats)
                .tabItem {
                    Label("Rigging", systemImage: "wrench.and.screwdriver")
                }
        }
    }
}

#Preview {
    RiggingHomePreviewWrapper()
}
