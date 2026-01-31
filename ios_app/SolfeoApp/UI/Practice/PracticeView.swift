import SwiftUI
import SwiftData

struct PracticeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var settingsRepo: SettingsRepository
    @StateObject private var practiceEngine: PracticeEngine
    @StateObject private var sessionEngine: SessionEngine
    
    @State private var showFeedback = false
    @State private var feedbackColor: Color = .green
    @State private var showSessionSummary = false
    @State private var sessionSummary: SessionSummary?
    @State private var isSessionMode = false
    
    init() {
        // Temporary initialization - will be properly initialized in onAppear
        let tempContext = ModelContext(try! ModelContainer(for: SessionModel.self, SettingsModel.self))
        let tempSettings = SettingsRepository(modelContext: tempContext)
        let tempEngine = PracticeEngine(
            enabledClefs: [.treble],
            noteRange: .defaultTreble
        )
        
        _settingsRepo = StateObject(wrappedValue: tempSettings)
        _practiceEngine = StateObject(wrappedValue: tempEngine)
        _sessionEngine = StateObject(wrappedValue: SessionEngine(
            practiceEngine: tempEngine,
            endCondition: .duration,
            durationSeconds: 60
        ))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Mode toggle
                Picker("Mode", selection: $isSessionMode) {
                    Text("Practice").tag(false)
                    Text("Session").tag(true)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                if isSessionMode {
                    sessionModeView
                } else {
                    practiceModeView
                }
            }
            .navigationTitle("Solfeo Practice")
            .onAppear {
                settingsRepo.load()
                if practiceEngine.currentNote == nil {
                    practiceEngine.startNote()
                }
            }
            .sheet(isPresented: $showSessionSummary) {
                if let summary = sessionSummary {
                    SessionSummaryView(summary: summary, onDismiss: {
                        showSessionSummary = false
                        sessionSummary = nil
                    })
                }
            }
        }
    }
    
    private var practiceModeView: some View {
        VStack(spacing: 20) {
            // Stats
            HStack(spacing: 30) {
                VStack {
                    Text("\(practiceEngine.attemptCount)")
                        .font(.title)
                        .bold()
                    Text("Attempts")
                        .font(.caption)
                }
                
                VStack {
                    Text("\(practiceEngine.correctCount)")
                        .font(.title)
                        .bold()
                        .foregroundColor(.green)
                    Text("Correct")
                        .font(.caption)
                }
                
                VStack {
                    Text(String(format: "%.1f%%", practiceEngine.accuracy))
                        .font(.title)
                        .bold()
                        .foregroundColor(.blue)
                    Text("Accuracy")
                        .font(.caption)
                }
            }
            .padding()
            
            // Staff view
            if let note = practiceEngine.currentNote {
                StaffView(note: note)
                    .frame(height: 250)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .shadow(radius: 2)
                    .padding(.horizontal)
            }
            
            // Answer pad
            AnswerPadView(answerSystem: settingsRepo.settings.answerSystem, 
                         language: settingsRepo.settings.language) { answer in
                handleAnswer(answer)
            }
            .padding()
            
            Spacer()
        }
    }
    
    private var sessionModeView: some View {
        VStack(spacing: 20) {
            if sessionEngine.isActive {
                // Active session
                VStack(spacing: 15) {
                    // Timer or question counter
                    if sessionEngine.endCondition == .duration {
                        Text("Time: \(Int(sessionEngine.timeRemaining))s")
                            .font(.title2)
                            .bold()
                    } else {
                        Text("Questions: \(sessionEngine.questionsRemaining)")
                            .font(.title2)
                            .bold()
                    }
                    
                    // Stats
                    HStack(spacing: 20) {
                        Text("Correct: \(sessionEngine.practiceEngine.correctCount)/\(sessionEngine.practiceEngine.attemptCount)")
                        Text(String(format: "%.1f%%", sessionEngine.practiceEngine.accuracy))
                            .foregroundColor(.blue)
                    }
                    
                    // Staff view
                    if let note = sessionEngine.practiceEngine.currentNote {
                        StaffView(note: note)
                            .frame(height: 250)
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(radius: 2)
                            .padding(.horizontal)
                    }
                    
                    // Answer pad
                    AnswerPadView(answerSystem: settingsRepo.settings.answerSystem,
                                 language: settingsRepo.settings.language) { answer in
                        sessionEngine.submitAnswer(answer)
                    }
                    .padding()
                    
                    Button("Stop Session") {
                        sessionEngine.stop()
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                // Start session
                VStack(spacing: 20) {
                    Text("Start a Timed Session")
                        .font(.title2)
                        .bold()
                    
                    Button("Start Session") {
                        startSession()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding()
            }
            
            Spacer()
        }
    }
    
    private func handleAnswer(_ answer: String) {
        if let result = practiceEngine.submitAnswer(answer) {
            // Show feedback
            feedbackColor = result.isCorrect ? .green : .red
            withAnimation {
                showFeedback = true
            }
            
            // Auto-advance after brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation {
                    showFeedback = false
                }
                practiceEngine.advance()
            }
        }
    }
    
    private func startSession() {
        let engine = PracticeEngine(
            enabledClefs: settingsRepo.settings.enabledClefs,
            noteRange: settingsRepo.settings.noteRange
        )
        
        let newSessionEngine = SessionEngine(
            practiceEngine: engine,
            endCondition: settingsRepo.settings.sessionEndCondition,
            durationSeconds: settingsRepo.settings.sessionEndCondition == .duration ? 
                TimeInterval(settingsRepo.settings.sessionDurationSeconds) : nil,
            questionCount: settingsRepo.settings.sessionEndCondition == .questionCount ?
                settingsRepo.settings.sessionQuestionCount : nil
        )
        
        newSessionEngine.start { summary in
            // Save session
            let repo = SessionRepository(modelContext: modelContext)
            try? repo.saveSession(summary, settings: settingsRepo.settings)
            
            // Show summary
            sessionSummary = summary
            showSessionSummary = true
        }
    }
}
