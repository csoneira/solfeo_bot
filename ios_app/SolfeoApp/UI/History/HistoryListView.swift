import SwiftUI
import SwiftData

struct HistoryListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var sessions: [SessionModel] = []
    @State private var filterLimit: Int = 10
    
    var body: some View {
        NavigationStack {
            VStack {
                // Filter picker
                Picker("Show", selection: $filterLimit) {
                    Text("Last 5").tag(5)
                    Text("Last 10").tag(10)
                    Text("Last 20").tag(20)
                    Text("Last 50").tag(50)
                    Text("All").tag(Int.max)
                }
                .pickerStyle(.segmented)
                .padding()
                
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "No Sessions Yet",
                        systemImage: "chart.line.uptrend.xyaxis.circle",
                        description: Text("Complete a timed session to see your history here.")
                    )
                } else {
                    List {
                        ForEach(sessions) { session in
                            NavigationLink(destination: HistoryDetailView(session: session)) {
                                SessionRowView(session: session)
                            }
                        }
                        .onDelete(perform: deleteSessions)
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                if !sessions.isEmpty {
                    EditButton()
                }
            }
            .onAppear(perform: loadSessions)
            .onChange(of: filterLimit) { _, _ in
                loadSessions()
            }
        }
    }
    
    private func loadSessions() {
        let repo = SessionRepository(modelContext: modelContext)
        do {
            if filterLimit == Int.max {
                sessions = try repo.fetchAllSessions()
            } else {
                sessions = try repo.fetchRecentSessions(limit: filterLimit)
            }
        } catch {
            print("Failed to load sessions: \(error)")
        }
    }
    
    private func deleteSessions(at offsets: IndexSet) {
        let repo = SessionRepository(modelContext: modelContext)
        for index in offsets {
            let session = sessions[index]
            try? repo.deleteSession(session)
        }
        loadSessions()
    }
}

struct SessionRowView: View {
    let session: SessionModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.startedAt, style: .date)
                    .font(.headline)
                Spacer()
                Text(session.startedAt, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 15) {
                Label("\(session.attemptCount)", systemImage: "number")
                    .font(.caption)
                
                Label(String(format: "%.1f%%", session.accuracy), systemImage: "checkmark.circle")
                    .font(.caption)
                    .foregroundColor(.green)
                
                Label(String(format: "%.1fs", session.medianTime), systemImage: "clock")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
            
            Text(session.clefsUsed.joined(separator: ", "))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: SessionModel.self, configurations: config)
    
    let session = SessionModel(
        startedAt: Date(),
        endedAt: Date().addingTimeInterval(120),
        mode: "session",
        clefsUsed: ["treble"],
        answerSystem: "letter",
        language: "en",
        attemptCount: 20,
        correctCount: 16,
        accuracy: 80.0,
        medianTime: 2.3,
        meanTime: 2.5
    )
    container.mainContext.insert(session)
    
    return HistoryListView()
        .modelContainer(container)
}
