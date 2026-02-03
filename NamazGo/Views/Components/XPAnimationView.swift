import SwiftUI

struct XPAnimationView: View {
    let xpGained: Int
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var offset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "star.fill")
                .font(.system(size: 50))
                .foregroundColor(AppColors.accent)
                .scaleEffect(scale)
                .opacity(opacity)
            
            Text("+\(xpGained) XP")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.accent)
                .offset(y: offset)
                .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.2
                opacity = 1
            }
            
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                offset = -30
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.3)) {
                    opacity = 0
                    offset = -50
                }
            }
        }
    }
}

struct ConfettiView: View {
    @State private var confetti: [ConfettiPiece] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(confetti) { piece in
                    Circle()
                        .fill(piece.color)
                        .frame(width: 8, height: 8)
                        .position(piece.position)
                }
            }
            .onAppear {
                generateConfetti(in: geometry.size)
                animateConfetti()
            }
        }
    }
    
    private func generateConfetti(in size: CGSize) {
        let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, AppColors.primary, AppColors.secondary]
        var pieces: [ConfettiPiece] = []
        
        for _ in 0..<50 {
            pieces.append(ConfettiPiece(
                id: UUID(),
                position: CGPoint(x: size.width / 2, y: size.height / 2),
                color: colors.randomElement() ?? .red,
                velocity: CGPoint(x: CGFloat.random(in: -200...200), y: CGFloat.random(in: -300...300)),
                rotation: Double.random(in: 0...360)
            ))
        }
        
        confetti = pieces
    }
    
    private func animateConfetti() {
        withAnimation(.easeOut(duration: 2.0)) {
            for i in confetti.indices {
                confetti[i].position.x += confetti[i].velocity.x
                confetti[i].position.y += confetti[i].velocity.y
            }
        }
    }
}

struct ConfettiPiece: Identifiable {
    let id: UUID
    var position: CGPoint
    let color: Color
    let velocity: CGPoint
    let rotation: Double
}
