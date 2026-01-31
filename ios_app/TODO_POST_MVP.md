# Post-MVP Backlog

Features and enhancements planned for future releases of the Solfeo iOS app.

## v1.1 - Analytics & Visualization

### Charts and Graphs
- [ ] Accuracy chart over time (line graph)
  - Show accuracy percentage for last N sessions
  - Filter by clef, date range
  - Match Python `/aciertos` functionality

- [ ] Response time chart (line graph)
  - Show median response time over sessions
  - Overlay mean and p90 percentiles
  - Match Python `/tiempos` functionality

- [ ] Per-note accuracy breakdown
  - Bar chart showing accuracy for each note (C, D, E, etc.)
  - Identify weak spots in learning

- [ ] Session comparison view
  - Compare two sessions side-by-side
  - Show improvement metrics

### Advanced Statistics
- [ ] P90 response time calculation
- [ ] Success rate standard error (binomial distribution)
- [ ] Streak tracking (consecutive correct answers)
- [ ] Personal best records

## v1.2 - Data Import/Export

### CSV Export
- [ ] Export session to CSV format
  - Match Python CSV schema for compatibility
  - Share via Files app or AirDrop
  - Bulk export all sessions

- [ ] Export settings configuration
  - JSON format
  - Easy backup/restore

### Legacy Import
- [ ] Import Python bot CSV sessions
  - Parse `session_YYYYMMDD_HHMMSS.csv` files
  - Convert to SwiftData models
  - File picker integration
  - Validation and error handling

- [ ] Import settings from Python `.lang`/`.system` files
  - One-time migration helper

## v1.3 - Enhanced Note Features

### Accidentals Support
- [ ] Implement sharps (♯) and flats (♭)
- [ ] Update note generator to include chromatic notes
- [ ] Update staff rendering for accidentals
- [ ] Enharmonic equivalence handling (C♯ = D♭)

### Extended Range
- [ ] Configurable note range in settings
  - Min/max pitch selection
  - Per-clef ranges
- [ ] Support for extreme ledger lines
- [ ] Grand staff view (both clefs simultaneously)

### Additional Clefs
- [ ] Alto clef (C clef)
- [ ] Tenor clef
- [ ] Configurable clef positioning

## v1.4 - Adaptive Training

### Smart Practice
- [ ] Difficulty adjustment based on performance
  - Start with middle register
  - Expand range as accuracy improves
- [ ] Focus mode: practice only difficult notes
  - Track per-note accuracy
  - Weighted random selection favoring weak notes

### Learning Paths
- [ ] Predefined lesson plans
  - Beginner (middle C region)
  - Intermediate (full staff)
  - Advanced (extended range + ledger lines)
- [ ] Progress tracking per lesson
- [ ] Achievement badges

### Spaced Repetition
- [ ] Implement spaced repetition algorithm
- [ ] Review scheduler for difficult notes
- [ ] Long-term retention tracking

## v1.5 - Multi-User Support

### User Profiles
- [ ] Multiple user profiles
  - Separate settings per user
  - Individual session history
  - Profile selection at launch

### Family/Classroom Mode
- [ ] Teacher dashboard
  - View all student progress
  - Assign custom practice sessions
  - Export class analytics

### Cloud Sync
- [ ] iCloud integration via SwiftData
  - Automatic sync across devices
  - Settings and history backup
  - Conflict resolution

## v1.6 - User Experience

### Interface Enhancements
- [ ] Dark mode optimization
  - Ensure staff is visible in all themes
  - Custom color schemes

- [ ] iPad layout optimization
  - Larger staff rendering
  - Side-by-side practice and history
  - Landscape orientation support

- [ ] Accessibility improvements
  - VoiceOver support for staff notation
  - Larger touch targets option
  - High contrast mode

### Audio Integration
- [ ] Play note sound when displayed
  - MIDI playback
  - Piano, guitar, or voice instrument selection
- [ ] Audio feedback for correct/incorrect
- [ ] Ear training mode (no visual staff)

### Gamification
- [ ] Daily practice streak
- [ ] Achievement system
- [ ] Leaderboards (optional, with privacy)
- [ ] Practice goals and reminders

## v1.7 - Advanced Features

### Rhythm Training
- [ ] Add rhythm notation to staff
- [ ] Time signature support
- [ ] Metronome integration
- [ ] Rhythm-based sessions

### Interval Training
- [ ] Show two notes simultaneously
- [ ] Ask for interval identification
- [ ] Ascending/descending intervals

### Chord Recognition
- [ ] Display multiple notes (chords)
- [ ] Identify chord type (major, minor, etc.)
- [ ] Arpeggio practice

### Sight Reading Practice
- [ ] Multi-measure exercises
- [ ] Scrolling staff view
- [ ] Real-time evaluation

## v2.0 - Platform Expansion

### watchOS App
- [ ] Quick practice sessions on Apple Watch
- [ ] Daily streak tracker
- [ ] Complication showing accuracy

### macOS App
- [ ] Catalyst port or native SwiftUI
- [ ] Keyboard shortcuts for answers
- [ ] Larger display for complex notation

### Web Version
- [ ] Progressive Web App
- [ ] Cross-platform access
- [ ] Shared session data

## Technical Debt

### Code Quality
- [ ] Increase unit test coverage to 80%+
- [ ] Add UI integration tests
- [ ] Performance profiling and optimization
- [ ] Memory leak detection and fixes

### Architecture
- [ ] Core Data fallback for iOS 16 support
- [ ] Offline-first architecture review
- [ ] Better error handling and recovery
- [ ] Logging and crash reporting

### Documentation
- [ ] API documentation for all public interfaces
- [ ] Architecture decision records (ADRs)
- [ ] Contribution guide
- [ ] Localization guide

## Localization

### Additional Languages
- [ ] French (Do, Ré, Mi...)
- [ ] German (C, D, E, F, G, A, H)
- [ ] Italian (Do, Re, Mi...)
- [ ] Portuguese

### Regional Variants
- [ ] Configurable note naming conventions
- [ ] Cultural preferences for solfège

## Community Features

### Social
- [ ] Share session results
  - Twitter/X, Instagram story format
  - Custom achievement graphics
- [ ] Practice challenges
  - Weekly community challenges
  - Compare with friends

### Open Source
- [ ] Public GitHub repository
- [ ] Contribution guidelines
- [ ] Issue tracker
- [ ] Feature voting system

---

## Priority Matrix

| Priority | Milestone | Target |
|----------|-----------|--------|
| High | v1.1 (Analytics) | Q2 2024 |
| High | v1.2 (Import/Export) | Q2 2024 |
| Medium | v1.3 (Accidentals) | Q3 2024 |
| Medium | v1.4 (Adaptive) | Q3 2024 |
| Low | v1.5 (Multi-user) | Q4 2024 |
| Low | v1.6+ (Advanced) | 2025+ |

## Feature Requests

Users can submit feature requests via:
- GitHub Issues
- App Store reviews
- In-app feedback form (future)

This document is a living roadmap and will be updated as priorities shift.
