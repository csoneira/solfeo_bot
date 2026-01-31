import Foundation

/// Musical clef types supported by the app
enum Clef: String, Codable, CaseIterable, Identifiable {
    case treble = "treble"
    case bass = "bass"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .treble:
            return "Treble (Sol)"
        case .bass:
            return "Bass (Fa)"
        }
    }
    
    var shortName: String {
        switch self {
        case .treble:
            return "Sol"
        case .bass:
            return "Fa"
        }
    }
}
