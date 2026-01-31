import Foundation
import Combine

/// Engine for managing timed/counted sessions
class SessionEngine: ObservableObject {
    @Published private(set) var isActive: Bool = false
    @Published private(set) var timeRemaining: TimeInterval = 0
    @Published private(set) var questionsRemaining: Int = 0
    @Published private(set) var sessionStartTime: Date?
    
    let practiceEngine: PracticeEngine
    let endCondition: EndCondition
    let durationSeconds: TimeInterval?
    let questionCount: Int?
    
    private var timer: AnyCancellable?
    private var sessionCompleteHandler: ((SessionSummary) -> Void)?
    
    init(practiceEngine: PracticeEngine, 
         endCondition: EndCondition,
         durationSeconds: TimeInterval? = nil,
         questionCount: Int? = nil) {
        self.practiceEngine = practiceEngine
        self.endCondition = endCondition
        self.durationSeconds = durationSeconds
        self.questionCount = questionCount
    }
    
    /// Start the session
    func start(onComplete: @escaping (SessionSummary) -> Void) {
        guard !isActive else { return }
        
        isActive = true
        sessionStartTime = Date()
        sessionCompleteHandler = onComplete
        practiceEngine.reset()
        practiceEngine.startNote()
        
        switch endCondition {
        case .duration:
            guard let duration = durationSeconds else { return }
            timeRemaining = duration
            startTimer()
            
        case .questionCount:
            guard let count = questionCount else { return }
            questionsRemaining = count
        }
    }
    
    /// Submit answer and check if session should end
    func submitAnswer(_ answer: String) {
        guard isActive else { return }
        
        let _ = practiceEngine.submitAnswer(answer)
        
        // Check end condition
        switch endCondition {
        case .questionCount:
            questionsRemaining -= 1
            if questionsRemaining <= 0 {
                endSession()
                return
            }
        case .duration:
            // Timer will handle this
            break
        }
        
        // Advance to next note
        practiceEngine.advance()
    }
    
    private func startTimer() {
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.timeRemaining -= 0.1
                if self.timeRemaining <= 0 {
                    self.endSession()
                }
            }
    }
    
    private func endSession() {
        guard isActive else { return }
        
        isActive = false
        timer?.cancel()
        timer = nil
        
        let summary = createSummary()
        sessionCompleteHandler?(summary)
    }
    
    private func createSummary() -> SessionSummary {
        let attempts = practiceEngine.getAllAttempts()
        let endTime = Date()
        
        return SessionSummary(
            startedAt: sessionStartTime ?? Date(),
            endedAt: endTime,
            attemptCount: practiceEngine.attemptCount,
            correctCount: practiceEngine.correctCount,
            accuracy: practiceEngine.accuracy,
            medianTime: practiceEngine.medianResponseTime,
            meanTime: practiceEngine.meanResponseTime,
            attempts: attempts
        )
    }
    
    /// Stop session manually
    func stop() {
        endSession()
    }
}

/// Summary of a completed session
struct SessionSummary {
    let startedAt: Date
    let endedAt: Date
    let attemptCount: Int
    let correctCount: Int
    let accuracy: Double
    let medianTime: Double
    let meanTime: Double
    let attempts: [AttemptResult]
}
