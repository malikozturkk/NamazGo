import SwiftUI

struct CompletionCelebrationView: View {
    let xpGained: Int
    
    @State private var scale: CGFloat = 0.5
    @State private var rotation: Double = 0
    @State private var confettiOpacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                ZStack {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        AppColors.primary.opacity(0.3 - Double(index) * 0.1),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 30,
                                    endRadius: 100
                                )
                            )
                            .frame(width: 200 + CGFloat(index * 40), height: 200 + CGFloat(index * 40))
                            .scaleEffect(scale + CGFloat(index) * 0.2)
                    }
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 100))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(scale)
                        .rotationEffect(.degrees(rotation))
                        .shadow(color: AppColors.primary.opacity(0.5), radius: 20, x: 0, y: 10)
                }
                
                VStack(spacing: 12) {
                    Text("Harika!")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 24))
                            .foregroundColor(AppColors.amber)
                        
                        Text("+\(xpGained) XP kazandın")
                            .font(.system(size: 22, weight: .semibold, design: .rounded))
                            .foregroundColor(AppColors.textPrimary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [AppColors.amber.opacity(0.2), AppColors.accent.opacity(0.1)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
                }
            }
            .padding(50)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(AppColors.cardBackground)
                    .shadow(color: Color.black.opacity(0.2), radius: 30, x: 0, y: 15)
            )
            .padding(40)
            .scaleEffect(scale)
            .opacity(confettiOpacity)
            
            ConfettiView()
                .opacity(confettiOpacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                confettiOpacity = 1.0
            }
            
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}
