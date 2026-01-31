import SwiftUI

struct AnswerPadView: View {
    let answerSystem: AnswerSystem
    let language: Language
    let onAnswer: (String) -> Void
    
    var body: some View {
        VStack(spacing: 15) {
            Text("Tap your answer:")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(answerSystem.options(language: language), id: \.self) { option in
                    Button(action: {
                        onAnswer(option)
                    }) {
                        Text(option)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
            }
        }
    }
}

#Preview {
    VStack {
        AnswerPadView(answerSystem: .letter, language: .english) { answer in
            print("Answer: \(answer)")
        }
        .padding()
        
        Divider()
        
        AnswerPadView(answerSystem: .solfege, language: .spanish) { answer in
            print("Answer: \(answer)")
        }
        .padding()
    }
}
