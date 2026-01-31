import Foundation
import SwiftData

/// Settings data model for persistence
@Model
final class SettingsModel {
    var id: UUID
    var language: String  // "en" or "es"
    var answerSystem: String  // "solfege" or "letter"
    var enabledClefs: [String]  // Array of clef rawValues
    var sessionDefaultMode: String  // "practice" or "session"
    var sessionEndCondition: String  // "duration" or "questions"
    var sessionDurationSeconds: Int
    var sessionQuestionCount: Int
    
    init(language: String = "en",
         answerSystem: String = "letter",
         enabledClefs: [String] = ["treble"],
         sessionDefaultMode: String = "practice",
         sessionEndCondition: String = "duration",
         sessionDurationSeconds: Int = 60,
         sessionQuestionCount: Int = 20) {
        self.id = UUID()
        self.language = language
        self.answerSystem = answerSystem
        self.enabledClefs = enabledClefs
        self.sessionDefaultMode = sessionDefaultMode
        self.sessionEndCondition = sessionEndCondition
        self.sessionDurationSeconds = sessionDurationSeconds
        self.sessionQuestionCount = sessionQuestionCount
    }
    
    /// Convert to settings struct
    func toSettings() -> Settings {
        Settings(
            language: Language(rawValue: language) ?? .english,
            answerSystem: AnswerSystem(rawValue: answerSystem) ?? .letter,
            enabledClefs: Set(enabledClefs.compactMap { Clef(rawValue: $0) }),
            noteRange: NoteRange.defaultTreble,
            sessionDefaultMode: PracticeMode(rawValue: sessionDefaultMode) ?? .practice,
            sessionEndCondition: EndCondition(rawValue: sessionEndCondition) ?? .duration,
            sessionDurationSeconds: sessionDurationSeconds,
            sessionQuestionCount: sessionQuestionCount
        )
    }
    
    /// Update from settings struct
    func update(from settings: Settings) {
        self.language = settings.language.rawValue
        self.answerSystem = settings.answerSystem.rawValue
        self.enabledClefs = settings.enabledClefs.map { $0.rawValue }
        self.sessionDefaultMode = settings.sessionDefaultMode.rawValue
        self.sessionEndCondition = settings.sessionEndCondition.rawValue
        self.sessionDurationSeconds = settings.sessionDurationSeconds
        self.sessionQuestionCount = settings.sessionQuestionCount
    }
}

/// In-memory settings struct
struct Settings {
    var language: Language
    var answerSystem: AnswerSystem
    var enabledClefs: Set<Clef>
    var noteRange: NoteRange
    var sessionDefaultMode: PracticeMode
    var sessionEndCondition: EndCondition
    var sessionDurationSeconds: Int
    var sessionQuestionCount: Int
    
    static let `default` = Settings(
        language: .english,
        answerSystem: .letter,
        enabledClefs: [.treble],
        noteRange: .defaultTreble,
        sessionDefaultMode: .practice,
        sessionEndCondition: .duration,
        sessionDurationSeconds: 60,
        sessionQuestionCount: 20
    )
}
