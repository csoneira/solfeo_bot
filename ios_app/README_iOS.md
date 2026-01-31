# Solfeo iOS App

A native iOS application for practicing musical sight-reading with solfège and letter notation.

## Requirements

- **iOS 17.0+** (required for SwiftData)
- **Xcode 15.0+**
- **Swift 5.9+**

## Architecture Overview

The iOS app follows a clean architecture pattern with clear separation of concerns:

### Directory Structure

```
SolfeoApp/
├── App/                          # Application entry point
│   ├── SolfeoAppApp.swift       # Main app struct
│   └── AppEnvironment.swift      # Global app configuration
├── Core/                         # Business logic (UI-independent)
│   ├── Music/                    # Musical domain types
│   │   ├── Clef.swift
│   │   ├── Pitch.swift
│   │   ├── NoteRange.swift
│   │   ├── MusicTypes.swift
│   │   ├── NoteMapping.swift
│   │   └── NoteGenerator.swift
│   └── Practice/                 # Practice and session logic
│       ├── PracticeEngine.swift
│       └── SessionEngine.swift
├── Data/                         # Persistence layer
│   ├── Models/                   # SwiftData models
│   │   ├── SettingsModel.swift
│   │   └── SessionModel.swift
│   └── Persistence/
│       └── Repositories/
│           ├── SettingsRepository.swift
│           └── SessionRepository.swift
└── UI/                           # User interface
    ├── Root/
    │   └── RootTabView.swift
    ├── Practice/
    │   ├── PracticeView.swift
    │   ├── StaffView.swift
    │   ├── AnswerPadView.swift
    │   └── SessionSummaryView.swift
    ├── History/
    │   ├── HistoryListView.swift
    │   └── HistoryDetailView.swift
    └── Settings/
        └── SettingsView.swift
```

### Core Design Principles

1. **Pure Core**: All music logic, note generation, and scoring is UI-independent and testable
2. **Repository Pattern**: UI never writes to storage directly; all persistence goes through repositories
3. **SwiftData**: Uses iOS 17+ SwiftData framework for local persistence
4. **Deterministic Testing**: NoteGenerator supports seed injection for reproducible tests

## Features

### 1. Practice Modes

**Practice (Endless)**
- Continuous random note generation
- Immediate feedback on answers
- Real-time statistics tracking
- No session persistence (stats tracked in-memory only)

**Session (Bounded)**
- Time-based sessions (configurable: 30s, 60s, 120s, 180s, 300s)
- Question-based sessions (configurable: 5-100 questions)
- Full session history with detailed metrics
- Per-attempt detail storage for analytics

### 2. Musical Notation

**Staff Rendering**
- Treble (G) and Bass (F) clefs
- 5-line staff with proper spacing
- Note heads with stems (direction based on position)
- Ledger lines for notes outside the staff
- Clean, readable notation

**Note Generation**
- Random pitch selection within configured range
- Clef-aware positioning
- Configurable enabled clefs (Treble, Bass, or both)

### 3. Answer Systems

**Letter Names**
- A, B, C, D, E, F, G
- Standard English notation

**Solfège**
- Do, Re, Mi, Fa, Sol, La, Si (Spanish)
- Do, Re, Mi, Fa, Sol, La, Ti (English)

### 4. Settings

- **Language**: English or Spanish
- **Answer System**: Letter or Solfège
- **Enabled Clefs**: Choose Treble, Bass, or both
- **Session Defaults**:
  - End condition (time-based or question-based)
  - Duration or question count

### 5. History & Analytics

- Session list with filtering (last 5, 10, 20, 50, or all)
- Detailed session view with:
  - Total attempts and correct answers
  - Accuracy percentage
  - Median and mean response times
  - Session duration
  - Per-attempt breakdown (when available)
- Swipe-to-delete functionality

## Python to iOS Feature Mapping

| Python Feature | iOS Equivalent | Status |
|----------------|----------------|--------|
| `/free` command | Practice mode | ✅ Implemented |
| `/time` command | Session mode | ✅ Implemented |
| Clef selection | Settings > Enabled Clefs | ✅ Implemented |
| Language (ES/EN) | Settings > Language | ✅ Implemented |
| Answer system | Settings > Answer System | ✅ Implemented |
| Session CSV storage | SwiftData models | ✅ Implemented (no CSV) |
| `/old_games` | History list | ✅ Implemented |
| `/aciertos` | History charts | 🚧 Post-MVP |
| `/tiempos` | History charts | 🚧 Post-MVP |
| Staff image generation | SwiftUI Canvas rendering | ✅ Implemented |
| Answer normalization | NoteMapping.normalizeAnswer() | ✅ Implemented |

## Build Instructions

### Option 1: Xcode (Recommended)

1. Open `ios_app/SolfeoApp.xcodeproj` in Xcode
2. Select a simulator or device
3. Press Cmd+R to build and run

### Option 2: Command Line

```bash
cd ios_app
xcodebuild -project SolfeoApp.xcodeproj -scheme SolfeoApp -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 15' build
```

### Running on Device

1. Open project in Xcode
2. Select your development team in Signing & Capabilities
3. Connect your iOS device (iOS 17.0+)
4. Select device and run

## Testing

### Unit Tests

Located in `SolfeoAppTests/CoreTests/`:
- Note generation tests
- Staff position mapping tests
- Answer normalization tests
- Metrics calculation tests

Run tests:
```bash
xcodebuild test -project SolfeoApp.xcodeproj -scheme SolfeoApp -destination 'platform=iOS Simulator,name=iPhone 15'
```

Or in Xcode: Cmd+U

## Technical Decisions

### 1. Persistence: SwiftData

**Why SwiftData?**
- Native iOS 17+ framework
- Type-safe Swift API
- Automatic CloudKit sync support
- Simpler than Core Data
- No CSV files needed

**Fallback**: If targeting iOS 16 or earlier, use Core Data or Codable JSON files

### 2. Pitch Representation: MIDI Numbers

Using MIDI numbers (0-127) for pitch encoding:
- Simple and robust
- Easy octave calculations
- Standard music representation
- Middle C (C4) = MIDI 60

### 3. Note Range

**Treble Clef**: C4 (MIDI 60) to C6 (MIDI 84)
**Bass Clef**: E2 (MIDI 40) to F4 (MIDI 65)

Matches Python implementation exactly.

### 4. Answer Normalization

Matches Python bot behavior:
- Case-insensitive
- Accent removal (ó→o, á→a, etc.)
- Octave number removal
- Solfège to letter mapping
- English "Ti" variant support

### 5. Random Number Generation

- System random by default
- Seeded random available for tests
- Ensures reproducible test scenarios

## Known Limitations

1. **No accidentals**: Only natural notes (no sharps/flats)
2. **No CSV export**: Sessions stored in SwiftData only
3. **No legacy import**: Cannot import Python CSV sessions
4. **iOS 17+ only**: Due to SwiftData requirement
5. **No charts yet**: Analytics charts are post-MVP

## Post-MVP Roadmap

See `TODO_POST_MVP.md` for planned enhancements:
- CSV export functionality
- Legacy CSV import from Python bot
- Advanced analytics with charts
- Adaptive difficulty training
- Support for accidentals
- Multiple user profiles
- iPad-optimized layouts

## Troubleshooting

### Build Errors

**"Could not find module 'SwiftData'"**
- Ensure deployment target is iOS 17.0+
- Check Xcode version is 15.0+

**"No such module 'SwiftUI'"**
- Clean build folder (Cmd+Shift+K)
- Restart Xcode

### Runtime Issues

**"Failed to load settings"**
- First launch creates default settings automatically
- Check console for detailed error messages

**App crashes on launch**
- Ensure running on iOS 17.0+ device/simulator
- Check SwiftData model initialization

## Contributing

This iOS app is part of the Solfeo Bot project. See main repository README for contribution guidelines.

## License

MIT License - See main repository LICENSE file.
