import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var settingsRepo: SettingsRepository
    @State private var settings: Settings
    
    init() {
        let tempContext = ModelContext(try! ModelContainer(for: SessionModel.self, SettingsModel.self))
        let tempRepo = SettingsRepository(modelContext: tempContext)
        _settingsRepo = StateObject(wrappedValue: tempRepo)
        _settings = State(initialValue: .default)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Language Section
                Section("Language") {
                    Picker("Language", selection: $settings.language) {
                        ForEach(Language.allCases) { language in
                            Text(language.displayName).tag(language)
                        }
                    }
                }
                
                // Answer System Section
                Section("Answer System") {
                    Picker("System", selection: $settings.answerSystem) {
                        ForEach(AnswerSystem.allCases) { system in
                            Text(system.displayName).tag(system)
                        }
                    }
                }
                
                // Clefs Section
                Section("Enabled Clefs") {
                    ForEach(Clef.allCases) { clef in
                        Toggle(clef.displayName, isOn: Binding(
                            get: { settings.enabledClefs.contains(clef) },
                            set: { isEnabled in
                                if isEnabled {
                                    settings.enabledClefs.insert(clef)
                                } else {
                                    // Don't allow disabling all clefs
                                    if settings.enabledClefs.count > 1 {
                                        settings.enabledClefs.remove(clef)
                                    }
                                }
                            }
                        ))
                    }
                }
                
                // Session Settings Section
                Section("Session Defaults") {
                    Picker("End Condition", selection: $settings.sessionEndCondition) {
                        ForEach(EndCondition.allCases, id: \.rawValue) { condition in
                            Text(condition.displayName).tag(condition)
                        }
                    }
                    
                    if settings.sessionEndCondition == .duration {
                        HStack {
                            Text("Duration")
                            Spacer()
                            Picker("", selection: $settings.sessionDurationSeconds) {
                                Text("30s").tag(30)
                                Text("60s").tag(60)
                                Text("90s").tag(90)
                                Text("120s").tag(120)
                                Text("180s").tag(180)
                                Text("300s").tag(300)
                            }
                            .pickerStyle(.menu)
                        }
                    } else {
                        Stepper("Questions: \(settings.sessionQuestionCount)", 
                               value: $settings.sessionQuestionCount,
                               in: 5...100,
                               step: 5)
                    }
                }
                
                // About Section
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(AppEnvironment.shared.appVersion)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text(AppEnvironment.shared.buildNumber)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                settingsRepo.load()
                settings = settingsRepo.settings
            }
            .onChange(of: settings) { _, newSettings in
                settingsRepo.save(newSettings)
            }
        }
    }
}

#Preview {
    SettingsView()
}
