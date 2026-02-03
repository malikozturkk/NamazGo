import SwiftUI

struct LevelUpAnimationView: View {
    let newLevel: Int
    @State private var scale: CGFloat = 0.3
    @State private var rotation: Double = -180
    @State private var opacity: Double = 0
    @State private var confettiScale: CGFloat = 0
    @State private var glowScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppColors.primary.opacity(0.6),
                                    AppColors.secondary.opacity(0.4),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 20,
                                endRadius: 150
                            )
                        )
                        .frame(width: 300, height: 300)
                        .scaleEffect(glowScale)
                        .blur(radius: 20)
                    
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary, AppColors.purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 180, height: 180)
                            .shadow(color: AppColors.primary.opacity(0.6), radius: 30, x: 0, y: 15)
                        
                        VStack(spacing: 8) {
                            Text("LEVEL")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.9))
                            
                            Text("\(newLevel)")
                                .font(.system(size: 64, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                    }
                    .scaleEffect(scale)
                    .rotationEffect(.degrees(rotation))
                }
                
                VStack(spacing: 12) {
                    Text("Tebrikler!")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Level \(newLevel)'e ulaştın!")
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                }
                .opacity(opacity)
                .offset(y: opacity > 0 ? 0 : 30)
                
                ConfettiView()
                    .scaleEffect(confettiScale)
                    .opacity(opacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                rotation = 0
            }
            
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                glowScale = 1.2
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
