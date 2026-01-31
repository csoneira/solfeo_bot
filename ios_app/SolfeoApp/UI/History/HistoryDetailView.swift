import SwiftUI
import SwiftData

struct HistoryDetailView: View {
    let session: SessionModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                // Header
                VStack(alignment: .leading, spacing: 10) {
                    Text("Session Details")
                        .font(.title)
                        .bold()
                    
                    HStack {
                        Label(session.startedAt.formatted(date: .long, time: .shortened), 
                              systemImage: "calendar")
                            .font(.subheadline)
                    }
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                Divider()
                
                // Stats section
                VStack(alignment: .leading, spacing: 15) {
                    Text("Statistics")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        DetailRow(label: "Total Attempts", value: "\(session.attemptCount)")
                        DetailRow(label: "Correct Answers", value: "\(session.correctCount)", color: .green)
                        DetailRow(label: "Accuracy", value: String(format: "%.1f%%", session.accuracy), color: .blue)
                        DetailRow(label: "Median Time", value: String(format: "%.2fs", session.medianTime))
                        DetailRow(label: "Mean Time", value: String(format: "%.2fs", session.meanTime))
                        
                        let duration = session.endedAt.timeIntervalSince(session.startedAt)
                        DetailRow(label: "Duration", value: String(format: "%.0fs", duration))
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                Divider()
                
                // Configuration section
                VStack(alignment: .leading, spacing: 15) {
                    Text("Configuration")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        DetailRow(label: "Clefs Used", value: session.clefsUsed.joined(separator: ", "))
                        DetailRow(label: "Answer System", value: session.answerSystem)
                        DetailRow(label: "Language", value: session.language.uppercased())
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                // Attempts section (if available)
                if let attempts = session.attempts, !attempts.isEmpty {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Attempts (\(attempts.count))")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ForEach(attempts.prefix(10)) { attempt in
                            AttemptRowView(attempt: attempt)
                                .padding(.horizontal)
                        }
                        
                        if attempts.count > 10 {
                            Text("... and \(attempts.count - 10) more")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var color: Color = .primary
    
    var body: some View {
        HStack {
            Text(label)
                .font(.body)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.body)
                .bold()
                .foregroundColor(color)
        }
    }
}

struct AttemptRowView: View {
    let attempt: AttemptModel
    
    var body: some View {
        HStack {
            Image(systemName: attempt.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(attempt.isCorrect ? .green : .red)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Expected: \(attempt.expectedAnswer)")
                    .font(.caption)
                if !attempt.isCorrect {
                    Text("Given: \(attempt.givenAnswer)")
                        .font(.caption2)
                        .foregroundColor(.red)
                }
            }
            
            Spacer()
            
            Text(String(format: "%.2fs", attempt.responseTimeSeconds))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: SessionModel.self, configurations: config)
    
    let session = SessionModel(
        startedAt: Date().addingTimeInterval(-3600),
        endedAt: Date().addingTimeInterval(-3480),
        mode: "session",
        clefsUsed: ["treble", "bass"],
        answerSystem: "letter",
        language: "en",
        attemptCount: 20,
        correctCount: 16,
        accuracy: 80.0,
        medianTime: 2.3,
        meanTime: 2.5
    )
    
    return NavigationStack {
        HistoryDetailView(session: session)
    }
}
