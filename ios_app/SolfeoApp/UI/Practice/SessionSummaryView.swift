import SwiftUI

struct SessionSummaryView: View {
    let summary: SessionSummary
    let onDismiss: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {
                Text("Session Complete!")
                    .font(.largeTitle)
                    .bold()
                    .padding(.top, 30)
                
                // Stats grid
                VStack(spacing: 20) {
                    StatRow(label: "Total Attempts", value: "\(summary.attemptCount)")
                    StatRow(label: "Correct Answers", value: "\(summary.correctCount)", color: .green)
                    StatRow(label: "Accuracy", value: String(format: "%.1f%%", summary.accuracy), color: .blue)
                    StatRow(label: "Median Time", value: String(format: "%.2fs", summary.medianTime))
                    StatRow(label: "Mean Time", value: String(format: "%.2fs", summary.meanTime))
                    
                    let duration = summary.endedAt.timeIntervalSince(summary.startedAt)
                    StatRow(label: "Duration", value: String(format: "%.0fs", duration))
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(15)
                .padding(.horizontal)
                
                Spacer()
                
                Button("Done") {
                    onDismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.bottom, 30)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct StatRow: View {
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
                .font(.title3)
                .bold()
                .foregroundColor(color)
        }
    }
}

#Preview {
    SessionSummaryView(
        summary: SessionSummary(
            startedAt: Date().addingTimeInterval(-120),
            endedAt: Date(),
            attemptCount: 25,
            correctCount: 20,
            accuracy: 80.0,
            medianTime: 2.3,
            meanTime: 2.5,
            attempts: []
        ),
        onDismiss: {}
    )
}
