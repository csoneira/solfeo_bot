import Foundation
import SwiftData

/// Repository for managing settings persistence
@MainActor
class SettingsRepository: ObservableObject {
    private let modelContext: ModelContext
    @Published var settings: Settings = .default
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Load settings from storage
    func load() {
        let descriptor = FetchDescriptor<SettingsModel>()
        
        do {
            let results = try modelContext.fetch(descriptor)
            if let settingsModel = results.first {
                settings = settingsModel.toSettings()
            } else {
                // Create default settings
                let settingsModel = SettingsModel()
                modelContext.insert(settingsModel)
                try modelContext.save()
                settings = settingsModel.toSettings()
            }
        } catch {
            print("Failed to load settings: \(error)")
            settings = .default
        }
    }
    
    /// Save settings to storage
    func save(_ newSettings: Settings) {
        let descriptor = FetchDescriptor<SettingsModel>()
        
        do {
            let results = try modelContext.fetch(descriptor)
            let settingsModel: SettingsModel
            
            if let existing = results.first {
                settingsModel = existing
            } else {
                settingsModel = SettingsModel()
                modelContext.insert(settingsModel)
            }
            
            settingsModel.update(from: newSettings)
            try modelContext.save()
            settings = newSettings
        } catch {
            print("Failed to save settings: \(error)")
        }
    }
}
