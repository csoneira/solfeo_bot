import Foundation

/// Result of a single attempt
struct AttemptResult {
    let note: GeneratedNote
    let givenAnswer: String
    let normalizedAnswer: String?
    let isCorrect: Bool
    let responseTime: TimeInterval
    let timestamp: Date
}

/// Engine for managing practice session logic
class PracticeEngine: ObservableObject {
    @Published private(set) var currentNote: GeneratedNote?
    @Published private(set) var attemptCount: Int = 0
    @Published private(set) var correctCount: Int = 0
    @Published private(set) var lastResult: AttemptResult?
    
    private var generator: NoteGenerator
    private var noteStartTime: Date?
    private var attempts: [AttemptResult] = []
    
    init(enabledClefs: Set<Clef>, noteRange: NoteRange, seed: Int? = nil) {
        self.generator = NoteGenerator(enabledClefs: enabledClefs, noteRange: noteRange, seed: seed)
    }
    
    /// Start a new note
    func startNote() {
        currentNote = generator.next()
        noteStartTime = Date()
    }
    
    /// Submit an answer for the current note
    func submitAnswer(_ answer: String) -> AttemptResult? {
        guard let note = currentNote, let startTime = noteStartTime else {
            return nil
        }
        
        let responseTime = Date().timeIntervalSince(startTime)
        let normalizedAnswer = NoteMapping.normalizeAnswer(answer)
        let isCorrect = normalizedAnswer == note.expectedLetter
        
        let result = AttemptResult(
            note: note,
            givenAnswer: answer,
            normalizedAnswer: normalizedAnswer,
            isCorrect: isCorrect,
            responseTime: responseTime,
            timestamp: Date()
        )
        
        attempts.append(result)
        attemptCount += 1
        if isCorrect {
            correctCount += 1
        }
        
        lastResult = result
        return result
    }
    
    /// Advance to next note
    func advance() {
        startNote()
    }
    
    /// Get all attempts
    func getAllAttempts() -> [AttemptResult] {
        attempts
    }
    
    /// Get accuracy percentage
    var accuracy: Double {
        guard attemptCount > 0 else { return 0 }
        return Double(correctCount) / Double(attemptCount) * 100.0
    }
    
    /// Get median response time (only correct answers)
    var medianResponseTime: Double {
        let correctTimes = attempts.filter { $0.isCorrect }.map { $0.responseTime }
        guard !correctTimes.isEmpty else { return 0 }
        let sorted = correctTimes.sorted()
        if sorted.count % 2 == 0 {
            return (sorted[sorted.count / 2 - 1] + sorted[sorted.count / 2]) / 2.0
        } else {
            return sorted[sorted.count / 2]
        }
    }
    
    /// Get mean response time (only correct answers)
    var meanResponseTime: Double {
        let correctTimes = attempts.filter { $0.isCorrect }.map { $0.responseTime }
        guard !correctTimes.isEmpty else { return 0 }
        return correctTimes.reduce(0, +) / Double(correctTimes.count)
    }
    
    /// Reset engine
    func reset() {
        attemptCount = 0
        correctCount = 0
        attempts = []
        lastResult = nil
        currentNote = nil
        noteStartTime = nil
    }
}
