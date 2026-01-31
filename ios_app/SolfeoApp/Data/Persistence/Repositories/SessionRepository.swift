import Foundation
import SwiftData

/// Repository for managing session persistence
@MainActor
class SessionRepository {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Save a session
    func saveSession(_ summary: SessionSummary, settings: Settings, storeAttempts: Bool = true) throws {
        let sessionModel = SessionModel.from(summary: summary, settings: settings, storeAttempts: storeAttempts)
        modelContext.insert(sessionModel)
        try modelContext.save()
    }
    
    /// Fetch recent sessions
    func fetchRecentSessions(limit: Int = 10) throws -> [SessionModel] {
        var descriptor = FetchDescriptor<SessionModel>(
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }
    
    /// Fetch all sessions
    func fetchAllSessions() throws -> [SessionModel] {
        let descriptor = FetchDescriptor<SessionModel>(
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    /// Fetch a specific session by ID
    func fetchSession(id: UUID) throws -> SessionModel? {
        let descriptor = FetchDescriptor<SessionModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    /// Delete a session
    func deleteSession(_ session: SessionModel) throws {
        modelContext.delete(session)
        try modelContext.save()
    }
    
    /// Get session count
    func getSessionCount() throws -> Int {
        let descriptor = FetchDescriptor<SessionModel>()
        return try modelContext.fetch(descriptor).count
    }
}
