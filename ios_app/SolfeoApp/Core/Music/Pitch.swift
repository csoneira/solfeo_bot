import Foundation

/// Represents a musical pitch using MIDI number encoding
/// Middle C (C4) = MIDI 60
struct Pitch: Codable, Equatable, Hashable {
    let midiNumber: Int
    
    init(midiNumber: Int) {
        self.midiNumber = midiNumber
    }
    
    /// Create pitch from note name and octave (e.g., "C", 4)
    init(noteName: String, octave: Int) {
        let noteValues: [String: Int] = [
            "C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11
        ]
        let noteValue = noteValues[noteName.uppercased()] ?? 0
        self.midiNumber = (octave + 1) * 12 + noteValue
    }
    
    /// Create pitch from Python-style notation (e.g., "C4", "D5")
    init?(pitchString: String) {
        let pattern = #"^([A-G])(\d+)$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: pitchString, range: NSRange(pitchString.startIndex..., in: pitchString)) else {
            return nil
        }
        
        guard let noteRange = Range(match.range(at: 1), in: pitchString),
              let octaveRange = Range(match.range(at: 2), in: pitchString),
              let octave = Int(pitchString[octaveRange]) else {
            return nil
        }
        
        let noteName = String(pitchString[noteRange])
        self.init(noteName: noteName, octave: octave)
    }
    
    /// Note name (C, D, E, F, G, A, B)
    var noteName: String {
        let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        return noteNames[midiNumber % 12]
    }
    
    /// Octave number
    var octave: Int {
        (midiNumber / 12) - 1
    }
    
    /// Python-style pitch string (e.g., "C4")
    var pitchString: String {
        "\(noteName)\(octave)"
    }
    
    /// Natural note name (no sharps/flats)
    var naturalNoteName: String {
        noteName.replacingOccurrences(of: "#", with: "")
    }
}

// Predefined pitch arrays matching Python implementation
extension Pitch {
    /// Treble clef pitches (C4 to C6)
    static let treblePitches: [Pitch] = [
        "C4", "D4", "E4", "F4", "G4", "A4", "B4",
        "C5", "D5", "E5", "F5", "G5", "A5", "B5", "C6"
    ].compactMap { Pitch(pitchString: $0) }
    
    /// Bass clef pitches (E2 to F4)
    static let bassPitches: [Pitch] = [
        "E2", "F2", "G2", "A2", "B2", "C3", "D3", "E3",
        "F3", "G3", "A3", "B3", "C4", "D4", "E4", "F4"
    ].compactMap { Pitch(pitchString: $0) }
}
