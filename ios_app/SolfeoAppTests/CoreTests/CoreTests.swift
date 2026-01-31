import XCTest
@testable import SolfeoApp

final class CoreTests: XCTestCase {
    
    // MARK: - Pitch Tests
    
    func testPitchCreation() {
        let pitch1 = Pitch(noteName: "C", octave: 4)
        XCTAssertEqual(pitch1.midiNumber, 60, "Middle C should be MIDI 60")
        
        let pitch2 = Pitch(pitchString: "G4")
        XCTAssertNotNil(pitch2)
        XCTAssertEqual(pitch2?.noteName, "G")
        XCTAssertEqual(pitch2?.octave, 4)
    }
    
    func testPitchStringConversion() {
        let pitch = Pitch(pitchString: "E5")
        XCTAssertNotNil(pitch)
        XCTAssertEqual(pitch?.pitchString, "E5")
    }
    
    // MARK: - NoteRange Tests
    
    func testNoteRangeContains() {
        let range = NoteRange(
            minPitch: Pitch(pitchString: "C4")!,
            maxPitch: Pitch(pitchString: "C5")!
        )
        
        let c4 = Pitch(pitchString: "C4")!
        let g4 = Pitch(pitchString: "G4")!
        let c5 = Pitch(pitchString: "C5")!
        let d5 = Pitch(pitchString: "D5")!
        
        XCTAssertTrue(range.contains(c4))
        XCTAssertTrue(range.contains(g4))
        XCTAssertTrue(range.contains(c5))
        XCTAssertFalse(range.contains(d5))
    }
    
    // MARK: - NoteMapping Tests
    
    func testNormalizeAnswer() {
        XCTAssertEqual(NoteMapping.normalizeAnswer("c"), "C")
        XCTAssertEqual(NoteMapping.normalizeAnswer("C"), "C")
        XCTAssertEqual(NoteMapping.normalizeAnswer("do"), "C")
        XCTAssertEqual(NoteMapping.normalizeAnswer("Do"), "C")
        XCTAssertEqual(NoteMapping.normalizeAnswer("DO"), "C")
        XCTAssertEqual(NoteMapping.normalizeAnswer("sol"), "G")
        XCTAssertEqual(NoteMapping.normalizeAnswer("Sol"), "G")
        XCTAssertEqual(NoteMapping.normalizeAnswer("ti"), "B")  // English variant
        XCTAssertEqual(NoteMapping.normalizeAnswer("si"), "B")  // Spanish
        
        // With octave numbers
        XCTAssertEqual(NoteMapping.normalizeAnswer("c4"), "C")
        XCTAssertEqual(NoteMapping.normalizeAnswer("do4"), "C")
        
        // With accents
        XCTAssertEqual(NoteMapping.normalizeAnswer("dó"), "C")
    }
    
    func testLetterToSolfege() {
        XCTAssertEqual(NoteMapping.solfegeName(for: "C"), "Do")
        XCTAssertEqual(NoteMapping.solfegeName(for: "D"), "Re")
        XCTAssertEqual(NoteMapping.solfegeName(for: "E"), "Mi")
        XCTAssertEqual(NoteMapping.solfegeName(for: "F"), "Fa")
        XCTAssertEqual(NoteMapping.solfegeName(for: "G"), "Sol")
        XCTAssertEqual(NoteMapping.solfegeName(for: "A"), "La")
        XCTAssertEqual(NoteMapping.solfegeName(for: "B"), "Si")
    }
    
    // MARK: - NoteGenerator Tests
    
    func testNoteGeneratorConstraints() {
        let generator = NoteGenerator(
            enabledClefs: [.treble],
            noteRange: NoteRange.defaultTreble,
            seed: 12345
        )
        
        for _ in 0..<100 {
            let note = generator.next()
            XCTAssertEqual(note.clef, .treble, "Should only generate treble clef notes")
            XCTAssertTrue(NoteRange.defaultTreble.contains(note.pitch), "Note should be in range")
        }
    }
    
    func testNoteGeneratorDeterminism() {
        let gen1 = NoteGenerator(
            enabledClefs: [.treble, .bass],
            noteRange: NoteRange.defaultTreble,
            seed: 42
        )
        
        let gen2 = NoteGenerator(
            enabledClefs: [.treble, .bass],
            noteRange: NoteRange.defaultTreble,
            seed: 42
        )
        
        for _ in 0..<10 {
            let note1 = gen1.next()
            let note2 = gen2.next()
            XCTAssertEqual(note1.pitch.midiNumber, note2.pitch.midiNumber, "Same seed should produce same sequence")
            XCTAssertEqual(note1.clef, note2.clef, "Same seed should produce same clef sequence")
        }
    }
    
    // MARK: - PracticeEngine Tests
    
    func testPracticeEngineBasics() {
        let engine = PracticeEngine(
            enabledClefs: [.treble],
            noteRange: NoteRange.defaultTreble,
            seed: 123
        )
        
        engine.startNote()
        XCTAssertNotNil(engine.currentNote)
        
        let note = engine.currentNote!
        let result = engine.submitAnswer(note.expectedLetter)
        
        XCTAssertNotNil(result)
        XCTAssertTrue(result!.isCorrect)
        XCTAssertEqual(engine.attemptCount, 1)
        XCTAssertEqual(engine.correctCount, 1)
        XCTAssertEqual(engine.accuracy, 100.0)
    }
    
    func testPracticeEngineIncorrectAnswer() {
        let engine = PracticeEngine(
            enabledClefs: [.treble],
            noteRange: NoteRange.defaultTreble,
            seed: 456
        )
        
        engine.startNote()
        let note = engine.currentNote!
        
        // Submit wrong answer
        let wrongAnswer = note.expectedLetter == "C" ? "D" : "C"
        let result = engine.submitAnswer(wrongAnswer)
        
        XCTAssertNotNil(result)
        XCTAssertFalse(result!.isCorrect)
        XCTAssertEqual(engine.attemptCount, 1)
        XCTAssertEqual(engine.correctCount, 0)
        XCTAssertEqual(engine.accuracy, 0.0)
    }
    
    func testPracticeEngineAccuracy() {
        let engine = PracticeEngine(
            enabledClefs: [.treble],
            noteRange: NoteRange.defaultTreble,
            seed: 789
        )
        
        // Answer 3 correct, 2 incorrect
        for i in 0..<5 {
            engine.startNote()
            let note = engine.currentNote!
            
            if i < 3 {
                // Correct answer
                _ = engine.submitAnswer(note.expectedLetter)
            } else {
                // Wrong answer
                let wrongAnswer = note.expectedLetter == "C" ? "D" : "C"
                _ = engine.submitAnswer(wrongAnswer)
            }
        }
        
        XCTAssertEqual(engine.attemptCount, 5)
        XCTAssertEqual(engine.correctCount, 3)
        XCTAssertEqual(engine.accuracy, 60.0, accuracy: 0.1)
    }
}
