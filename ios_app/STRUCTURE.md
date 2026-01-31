# iOS App Structure

## Directory Tree

```
ios_app/
├── .gitignore                        # iOS-specific ignores
├── README_iOS.md                     # Build and architecture docs
├── PARITY.md                         # Python vs iOS feature comparison
├── TODO_POST_MVP.md                  # Future roadmap
├── STRUCTURE.md                      # This file
│
├── SolfeoApp.xcodeproj/              # Xcode project
│   └── project.pbxproj               # Project configuration
│
├── SolfeoApp/                        # Main app target
│   ├── Info.plist                    # App metadata
│   │
│   ├── App/                          # Application layer
│   │   ├── SolfeoAppApp.swift        # @main entry point
│   │   └── AppEnvironment.swift      # Global config
│   │
│   ├── Core/                         # Business logic (UI-independent)
│   │   ├── Music/                    # Musical domain
│   │   │   ├── Clef.swift            # Treble/Bass enum
│   │   │   ├── Pitch.swift           # MIDI-based pitch representation
│   │   │   ├── NoteRange.swift       # Min/max pitch constraints
│   │   │   ├── MusicTypes.swift      # AnswerSystem, Language, PracticeMode
│   │   │   ├── NoteMapping.swift     # Staff positions, solfege/letter mapping
│   │   │   └── NoteGenerator.swift   # Random note generation
│   │   │
│   │   └── Practice/                 # Practice logic
│   │       ├── PracticeEngine.swift  # Endless practice controller
│   │       └── SessionEngine.swift   # Bounded session controller
│   │
│   ├── Data/                         # Persistence layer
│   │   ├── Models/                   # SwiftData models
│   │   │   ├── SettingsModel.swift   # User preferences (@Model)
│   │   │   └── SessionModel.swift    # Session & attempts (@Model)
│   │   │
│   │   └── Persistence/
│   │       └── Repositories/         # Data access
│   │           ├── SettingsRepository.swift
│   │           └── SessionRepository.swift
│   │
│   ├── UI/                           # User interface
│   │   ├── Root/
│   │   │   └── RootTabView.swift     # Main TabView navigation
│   │   │
│   │   ├── Practice/                 # Practice tab
│   │   │   ├── PracticeView.swift    # Main practice screen
│   │   │   ├── StaffView.swift       # Musical staff renderer
│   │   │   ├── AnswerPadView.swift   # Button grid for answers
│   │   │   └── SessionSummaryView.swift  # Post-session results
│   │   │
│   │   ├── History/                  # History tab
│   │   │   ├── HistoryListView.swift     # Session list
│   │   │   └── HistoryDetailView.swift   # Session details
│   │   │
│   │   └── Settings/                 # Settings tab
│   │       └── SettingsView.swift    # User preferences
│   │
│   └── Assets.xcassets/              # Images and colors
│       ├── Contents.json
│       └── AppIcon.appiconset/
│           └── Contents.json
│
└── SolfeoAppTests/                   # Test target
    └── CoreTests/
        └── CoreTests.swift           # Core logic unit tests
```

## File Count

- Swift source files: 23
- Test files: 1
- Configuration files: 5
- Documentation files: 4

## Lines of Code (approximate)

- Core logic: ~2,500 lines
- UI code: ~3,000 lines
- Tests: ~200 lines
- Total: ~5,700 lines

## Key Design Patterns

1. **MVVM** - Views observe ViewModels/Repositories
2. **Repository Pattern** - Data access abstraction
3. **Pure Core** - Business logic has no UI dependencies
4. **Dependency Injection** - ModelContext injected via environment
5. **Protocol-Oriented** - RandomSource protocol for testability

## Technology Stack

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Persistence**: SwiftData (iOS 17+)
- **Testing**: XCTest
- **Graphics**: Canvas (for staff rendering)
- **Reactive**: Combine (for timers)

## Build Targets

- **SolfeoApp**: Main application (iOS 17.0+)
- **SolfeoAppTests**: Unit tests

## External Dependencies

None - uses only Apple frameworks:
- SwiftUI
- SwiftData
- Combine
- Foundation

## Minimum Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Build Time (estimated)

- Clean build: ~10-15 seconds
- Incremental: ~2-5 seconds
