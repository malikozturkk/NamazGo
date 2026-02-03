import SwiftUI

struct AbdestCompletionView: View {
    let abdestType: AbdestType
    let onDismiss: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var glowOpacity: Double = 0.3
    @State private var confettiScale: CGFloat = 0
    
    var abdestName: String {
        abdestType == .namaz ? "Namaz Abdesti" : "Gusül Abdesti"
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                ZStack {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        AppColors.primary.opacity(glowOpacity - Double(index) * 0.1),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 30,
                                    endRadius: 120
                                )
                            )
                            .frame(width: 250 + CGFloat(index * 40), height: 250 + CGFloat(index * 40))
                            .blur(radius: 15)
                    }
                    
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
                            .shadow(color: AppColors.primary.opacity(0.6), radius: 25, x: 0, y: 12)
                        
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 90))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(scale)
                }
                
                VStack(spacing: 16) {
                    Text("Harika!")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(opacity)
                    
                    Text("\(abdestName) tamamlandı!")
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .opacity(opacity)
                    
                    Text("Artık namaz kılmaya hazırsın")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .opacity(opacity)
                }
                .offset(y: opacity > 0 ? 0 : 30)
                
                ConfettiView()
                    .scaleEffect(confettiScale)
                    .opacity(opacity)
                
                Button(action: onDismiss) {
                    Text("Devam Et")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [AppColors.secondary, AppColors.primary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: AppColors.primary.opacity(0.4), radius: 12, x: 0, y: 6)
                }
                .padding(.horizontal, 40)
                .opacity(opacity)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(AppColors.cardBackground)
                    .shadow(color: Color.black.opacity(0.3), radius: 30, x: 0, y: 15)
            )
            .padding(40)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                scale = 1.0
                opacity = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                    glowOpacity = 0.7
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                    confettiScale = 1.0
                }
            }
        }
    }
}
