import Foundation

/// Represents a generated note with clef and pitch
struct GeneratedNote: Equatable {
    let clef: Clef
    let pitch: Pitch
    let staffPosition: Int
    
    init(clef: Clef, pitch: Pitch) {
        self.clef = clef
        self.pitch = pitch
        self.staffPosition = NoteMapping.staffPosition(for: pitch, clef: clef)
    }
    
    var expectedLetter: String {
        pitch.naturalNoteName
    }
    
    var expectedSolfege: String {
        NoteMapping.solfegeName(for: expectedLetter)
    }
}

/// Generates random notes constrained by enabled clefs and note range
class NoteGenerator {
    private let enabledClefs: Set<Clef>
    private let noteRange: NoteRange
    private var randomSource: RandomSource
    
    init(enabledClefs: Set<Clef>, noteRange: NoteRange, seed: Int? = nil) {
        precondition(!enabledClefs.isEmpty, "At least one clef must be enabled")
        self.enabledClefs = enabledClefs
        self.noteRange = noteRange
        self.randomSource = seed != nil ? SeededRandom(seed: seed!) : SystemRandom()
    }
    
    /// Generate next random note
    func next() -> GeneratedNote {
        // Choose random clef from enabled set
        let clef = enabledClefs.randomElement(using: &randomSource)!
        
        // Get pitches for this clef within range
        let availablePitches: [Pitch]
        switch clef {
        case .treble:
            availablePitches = Pitch.treblePitches.filter { noteRange.contains($0) }
        case .bass:
            availablePitches = Pitch.bassPitches.filter { noteRange.contains($0) }
        }
        
        guard !availablePitches.isEmpty else {
            fatalError("No available pitches for clef \(clef) in range \(noteRange)")
        }
        
        // Choose random pitch
        let pitch = availablePitches.randomElement(using: &randomSource)!
        
        return GeneratedNote(clef: clef, pitch: pitch)
    }
}

// MARK: - Random Source Protocol

protocol RandomSource {
    mutating func next() -> Int
}

extension RandomSource {
    mutating func next(upperBound: Int) -> Int {
        abs(next()) % upperBound
    }
}

struct SystemRandom: RandomSource {
    mutating func next() -> Int {
        Int.random(in: Int.min...Int.max)
    }
}

struct SeededRandom: RandomSource {
    private var state: UInt64
    
    init(seed: Int) {
        self.state = UInt64(bitPattern: Int64(seed))
    }
    
    mutating func next() -> Int {
        // Linear congruential generator
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int(truncatingIfNeeded: state >> 32)
    }
}

extension Set {
    func randomElement<T: RandomSource>(using generator: inout T) -> Element? where T: RandomSource {
        guard !isEmpty else { return nil }
        let index = generator.next(upperBound: count)
        return self[self.index(startIndex, offsetBy: index)]
    }
}

extension Array {
    func randomElement<T: RandomSource>(using generator: inout T) -> Element? where T: RandomSource {
        guard !isEmpty else { return nil }
        let index = generator.next(upperBound: count)
        return self[index]
    }
}
