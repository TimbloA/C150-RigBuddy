//
//  AppData.swift
//  C150 Rigging
//
//  Created by Adi Timblo on 20/11/2025.
//


//
//  AppDataStore.swift
//  C150 Rigging
//
//  Created by ChatGPT.
//

import Foundation

/// Top-level JSON structure we persist to disk.
struct AppData: Codable {
    var athletes: [Athlete]
    var boats: [Boat]
    var globalLineups: [GlobalLineup]
}

/// Handles saving/loading JSON to the app's Documents folder.
final class AppDataStore {
    static let shared = AppDataStore()
    
    private let fileName = "RiggingBuddyData.json"
    
    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent(fileName)
    }
    
    func load() -> AppData {
        let url = fileURL
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(AppData.self, from: data)
            return decoded
        } catch {
            #if DEBUG
            print("⚠️ No save file found, starting fresh.")
            #endif
            return AppData(athletes: [], boats: [], globalLineups: [])
        }
    }
    
    func save(_ data: AppData) {
        let url = fileURL
        do {
            let encoded = try JSONEncoder().encode(data)
            try encoded.write(to: url, options: [.atomic])
        } catch {
            #if DEBUG
            print("⚠️ Failed to save AppData: \(error)")
            #endif
        }
    }
}