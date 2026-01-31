import Foundation

/// Answer system preference
enum AnswerSystem: String, Codable, CaseIterable, Identifiable {
    case solfege = "solfege"
    case letter = "letter"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .solfege:
            return "Solfege (Do, Re, Mi...)"
        case .letter:
            return "Letter (C, D, E...)"
        }
    }
    
    /// Get available answer options
    func options(language: Language) -> [String] {
        switch self {
        case .solfege:
            return language == .spanish ? 
                ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si"] :
                ["Do", "Re", "Mi", "Fa", "Sol", "La", "Ti"]
        case .letter:
            return ["C", "D", "E", "F", "G", "A", "B"]
        }
    }
}

/// Language preference
enum Language: String, Codable, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .english:
            return "English"
        case .spanish:
            return "Español"
        }
    }
}

/// Practice mode
enum PracticeMode: String, Codable, CaseIterable {
    case practice = "practice"
    case session = "session"
    
    var displayName: String {
        switch self {
        case .practice:
            return "Practice (Endless)"
        case .session:
            return "Session (Timed/Counted)"
        }
    }
}

/// Session end condition
enum EndCondition: String, Codable, CaseIterable {
    case duration = "duration"
    case questionCount = "questions"
    
    var displayName: String {
        switch self {
        case .duration:
            return "Time-based"
        case .questionCount:
            return "Question-based"
        }
    }
}
