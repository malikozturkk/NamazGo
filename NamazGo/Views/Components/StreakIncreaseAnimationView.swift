import SwiftUI

struct StreakIncreaseAnimationView: View {
    let newStreak: Int
    @State private var flameScale: CGFloat = 0.5
    @State private var numberScale: CGFloat = 0.3
    @State private var opacity: Double = 0
    @State private var glowOpacity: Double = 0.3
    @State private var confettiScale: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                ZStack {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.orange.opacity(glowOpacity - Double(index) * 0.1),
                                        Color.red.opacity(glowOpacity - Double(index) * 0.15),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 30,
                                    endRadius: 120
                                )
                            )
                            .frame(width: 250 + CGFloat(index * 30), height: 250 + CGFloat(index * 30))
                            .blur(radius: 15 + CGFloat(index * 5))
                    }
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.orange, Color.red, Color.pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 160, height: 160)
                        .shadow(color: Color.orange.opacity(0.8), radius: 25, x: 0, y: 10)
                    
                    Image(systemName: "flame.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                }
                .scaleEffect(flameScale)
                
                VStack(spacing: 8) {
                    Text("\(newStreak)")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.orange, Color.red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .scaleEffect(numberScale)
                    
                    Text("Günlük Streakat!")
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                }
                .opacity(opacity)
                .offset(y: opacity > 0 ? 0 : 30)
                
                ConfettiView()
                    .scaleEffect(confettiScale)
                    .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) {
                flameScale = 1.0
            }
            
            withAnimation(.spring(response: 0.6, dampingFraction: 0.5).delay(0.2)) {
                numberScale = 1.0
            }
            
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                glowOpacity = 0.7
            }
            
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                opacity = 1.0
            }
            
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.4)) {
                confettiScale = 1.0
            }
        }
    }
}
