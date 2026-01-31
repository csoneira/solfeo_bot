import Foundation

/// Global app configuration and environment settings
class AppEnvironment: ObservableObject {
    static let shared = AppEnvironment()
    
    private init() {}
    
    // App version
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    // Build number
    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}
