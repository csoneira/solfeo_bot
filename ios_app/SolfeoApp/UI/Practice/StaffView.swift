import SwiftUI

struct StaffView: View {
    let note: GeneratedNote
    
    private let staffLineCount = 5
    private let lineSpacing: CGFloat = 20
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let startX: CGFloat = 60
            let endX = width - 20
            let centerY = height / 2
            
            Canvas { context, size in
                // Draw staff lines
                for i in 0..<staffLineCount {
                    let y = centerY - CGFloat(2 - i) * lineSpacing
                    var path = Path()
                    path.move(to: CGPoint(x: startX, y: y))
                    path.addLine(to: CGPoint(x: endX, y: y))
                    context.stroke(path, with: .color(.black), lineWidth: 1.5)
                }
                
                // Draw clef label
                let clefY = centerY - CGFloat(note.clef == .treble ? 1 : -1) * lineSpacing
                context.draw(Text(note.clef.shortName)
                    .font(.system(size: 24, weight: .bold)),
                             at: CGPoint(x: 35, y: clefY))
                
                // Draw note
                let noteX = endX - 100
                let noteY = centerY - CGFloat(note.staffPosition - 4) * (lineSpacing / 2)
                
                // Draw ledger lines if needed
                if note.staffPosition > 8 {
                    // Above staff
                    for linePos in stride(from: 10, through: note.staffPosition, by: 2) {
                        let y = centerY - CGFloat(linePos - 4) * (lineSpacing / 2)
                        var path = Path()
                        path.move(to: CGPoint(x: noteX - 15, y: y))
                        path.addLine(to: CGPoint(x: noteX + 15, y: y))
                        context.stroke(path, with: .color(.black), lineWidth: 1.5)
                    }
                } else if note.staffPosition < 0 {
                    // Below staff
                    for linePos in stride(from: -2, through: note.staffPosition, by: -2) {
                        let y = centerY - CGFloat(linePos - 4) * (lineSpacing / 2)
                        var path = Path()
                        path.move(to: CGPoint(x: noteX - 15, y: y))
                        path.addLine(to: CGPoint(x: noteX + 15, y: y))
                        context.stroke(path, with: .color(.black), lineWidth: 1.5)
                    }
                }
                
                // Draw note head (filled ellipse)
                var noteHead = Path(ellipseIn: CGRect(
                    x: noteX - 10,
                    y: noteY - 7,
                    width: 20,
                    height: 14
                ))
                context.fill(noteHead, with: .color(.black))
                
                // Draw stem
                let stemX = noteY < centerY ? noteX + 10 : noteX - 10
                let stemHeight: CGFloat = 70
                let stemY1 = noteY
                let stemY2 = noteY < centerY ? noteY + stemHeight : noteY - stemHeight
                var stemPath = Path()
                stemPath.move(to: CGPoint(x: stemX, y: stemY1))
                stemPath.addLine(to: CGPoint(x: stemX, y: stemY2))
                context.stroke(stemPath, with: .color(.black), lineWidth: 2)
            }
        }
    }
}

#Preview {
    VStack {
        StaffView(note: GeneratedNote(
            clef: .treble,
            pitch: Pitch(pitchString: "G4")!
        ))
        .frame(height: 250)
        .background(Color.gray.opacity(0.1))
    }
}
