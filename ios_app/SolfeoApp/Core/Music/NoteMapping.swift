import Foundation

/// Maps pitches to staff positions and provides solfege/letter conversions
class NoteMapping {
    
    /// Letter to solfege mapping
    static let letterToSolfege: [String: String] = [
        "C": "Do",
        "D": "Re",
        "E": "Mi",
        "F": "Fa",
        "G": "Sol",
        "A": "La",
        "B": "Si"
    ]
    
    /// Solfege to letter mapping (case-insensitive)
    static let solfegeToLetter: [String: String] = [
        "do": "C",
        "re": "D",
        "mi": "E",
        "fa": "F",
        "sol": "G",
        "la": "A",
        "si": "B",
        "ti": "B"  // English variant
    ]
    
    /// Get solfege name for a letter
    static func solfegeName(for letter: String) -> String {
        letterToSolfege[letter.uppercased()] ?? letter
    }
    
    /// Get letter name for solfege
    static func letterName(for solfege: String) -> String? {
        solfegeToLetter[solfege.lowercased()]
    }
    
    /// Normalize answer to canonical letter (C, D, E, F, G, A, B)
    static func normalizeAnswer(_ text: String) -> String? {
        var normalized = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        // Remove accents
        normalized = normalized
            .replacingOccurrences(of: "ó", with: "o")
            .replacingOccurrences(of: "á", with: "a")
            .replacingOccurrences(of: "é", with: "e")
            .replacingOccurrences(of: "í", with: "i")
            .replacingOccurrences(of: "ú", with: "u")
        
        // Remove octave numbers
        normalized = normalized.replacingOccurrences(of: #"\d"#, with: "", options: .regularExpression)
        
        // Try solfege mapping
        if let letter = solfegeToLetter[normalized] {
            return letter
        }
        
        // Try direct letter
        if normalized.count > 0 {
            let first = String(normalized.prefix(1)).uppercased()
            if ["A", "B", "C", "D", "E", "F", "G"].contains(first) {
                return first
            }
        }
        
        return nil
    }
    
    /// Calculate staff position for a pitch in a given clef
    /// Returns the index where 0 = bottom line of staff, 8 = top line
    /// Negative and >8 values indicate ledger lines
    static func staffPosition(for pitch: Pitch, clef: Clef) -> Int {
        let pitches: [Pitch]
        switch clef {
        case .treble:
            pitches = Pitch.treblePitches
        case .bass:
            pitches = Pitch.bassPitches
        }
        
        // Find the pitch in the array
        guard let index = pitches.firstIndex(where: { $0.midiNumber == pitch.midiNumber }) else {
            // If not found, calculate based on distance from a reference pitch
            let referencePitch = pitches[2]  // Index 2 is the bottom staff line
            let semitoneDistance = pitch.midiNumber - referencePitch.midiNumber
            // Each staff position is roughly 1 whole step (2 semitones), but this varies
            // For simplicity, use the natural scale
            return staffPositionFromDistance(semitoneDistance)
        }
        
        // staff_index = 0 corresponds to pitches[2] (bottom line of staff)
        return index - 2
    }
    
    private static func staffPositionFromDistance(_ semitones: Int) -> Int {
        // Approximate conversion: each step is about 1 scale degree
        // This is a simplified calculation
        let steps = [0, 2, 4, 5, 7, 9, 11]  // C major scale semitones
        var position = 0
        var remaining = abs(semitones)
        let sign = semitones >= 0 ? 1 : -1
        
        while remaining > 0 {
            let nextStep = steps[position % 7]
            if remaining >= nextStep {
                remaining -= (position == 0 ? nextStep : 2)
                position += sign
            } else {
                break
            }
        }
        
        return position
    }
}
