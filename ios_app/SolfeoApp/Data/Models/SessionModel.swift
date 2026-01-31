import Foundation
import SwiftData

/// Persistent session model
@Model
final class SessionModel {
    var id: UUID
    var startedAt: Date
    var endedAt: Date
    var mode: String  // "practice" or "session"
    var clefsUsed: [String]
    var answerSystem: String
    var language: String
    var attemptCount: Int
    var correctCount: Int
    var accuracy: Double
    var medianTime: Double
    var meanTime: Double
    
    @Relationship(deleteRule: .cascade) var attempts: [AttemptModel]?
    
    init(id: UUID = UUID(),
         startedAt: Date,
         endedAt: Date,
         mode: String,
         clefsUsed: [String],
         answerSystem: String,
         language: String,
         attemptCount: Int,
         correctCount: Int,
         accuracy: Double,
         medianTime: Double,
         meanTime: Double,
         attempts: [AttemptModel]? = nil) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.mode = mode
        self.clefsUsed = clefsUsed
        self.answerSystem = answerSystem
        self.language = language
        self.attemptCount = attemptCount
        self.correctCount = correctCount
        self.accuracy = accuracy
        self.medianTime = medianTime
        self.meanTime = meanTime
        self.attempts = attempts
    }
    
    /// Create from session summary
    static func from(summary: SessionSummary, settings: Settings, storeAttempts: Bool = true) -> SessionModel {
        let clefsUsed = Set(summary.attempts.map { $0.note.clef.rawValue })
        
        let attemptModels: [AttemptModel]? = storeAttempts ? summary.attempts.map { attempt in
            AttemptModel(
                timestamp: attempt.timestamp,
                clef: attempt.note.clef.rawValue,
                pitchMidiNumber: attempt.note.pitch.midiNumber,
                expectedAnswer: attempt.note.expectedLetter,
                givenAnswer: attempt.givenAnswer,
                isCorrect: attempt.isCorrect,
                responseTimeSeconds: attempt.responseTime
            )
        } : nil
        
        return SessionModel(
            startedAt: summary.startedAt,
            endedAt: summary.endedAt,
            mode: "session",
            clefsUsed: Array(clefsUsed),
            answerSystem: settings.answerSystem.rawValue,
            language: settings.language.rawValue,
            attemptCount: summary.attemptCount,
            correctCount: summary.correctCount,
            accuracy: summary.accuracy,
            medianTime: summary.medianTime,
            meanTime: summary.meanTime,
            attempts: attemptModels
        )
    }
}

/// Persistent attempt model
@Model
final class AttemptModel {
    var id: UUID
    var timestamp: Date
    var clef: String
    var pitchMidiNumber: Int
    var expectedAnswer: String
    var givenAnswer: String
    var isCorrect: Bool
    var responseTimeSeconds: Double
    
    init(id: UUID = UUID(),
         timestamp: Date,
         clef: String,
         pitchMidiNumber: Int,
         expectedAnswer: String,
         givenAnswer: String,
         isCorrect: Bool,
         responseTimeSeconds: Double) {
        self.id = id
        self.timestamp = timestamp
        self.clef = clef
        self.pitchMidiNumber = pitchMidiNumber
        self.expectedAnswer = expectedAnswer
        self.givenAnswer = givenAnswer
        self.isCorrect = isCorrect
        self.responseTimeSeconds = responseTimeSeconds
    }
}
