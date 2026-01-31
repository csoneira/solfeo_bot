import SwiftUI
import SwiftData

@main
struct SolfeoAppApp: App {
    let modelContainer: ModelContainer
    
    init() {
        do {
            modelContainer = try ModelContainer(for: SessionModel.self, SettingsModel.self)
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .modelContainer(modelContainer)
        }
    }
}
