import Foundation

/// Defines a range of pitches for note generation
struct NoteRange: Codable, Equatable {
    let minPitch: Pitch
    let maxPitch: Pitch
    
    init(minPitch: Pitch, maxPitch: Pitch) {
        precondition(minPitch.midiNumber <= maxPitch.midiNumber, "minPitch must be <= maxPitch")
        self.minPitch = minPitch
        self.maxPitch = maxPitch
    }
    
    /// Check if a pitch is within this range
    func contains(_ pitch: Pitch) -> Bool {
        pitch.midiNumber >= minPitch.midiNumber && pitch.midiNumber <= maxPitch.midiNumber
    }
    
    /// Default range for treble clef
    static let defaultTreble = NoteRange(
        minPitch: Pitch(pitchString: "C4")!,
        maxPitch: Pitch(pitchString: "C6")!
    )
    
    /// Default range for bass clef
    static let defaultBass = NoteRange(
        minPitch: Pitch(pitchString: "E2")!,
        maxPitch: Pitch(pitchString: "F4")!
    )
}
