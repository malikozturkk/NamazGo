import SwiftUI

struct OnboardingView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    let onComplete: () -> Void
    
    var body: some View {
        ZStack {
            OnboardingBackgroundGradient(pageIndex: viewModel.currentPage)
                .ignoresSafeArea()
            
            TabView(selection: $viewModel.currentPage) {
                ForEach(0..<viewModel.pages.count, id: \.self) { index in
                    OnboardingPageView(page: viewModel.pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            VStack {
                Spacer()
                
                Button(action: handleButtonTap) {
                    HStack(spacing: 12) {
                        Text(viewModel.isLastPage ? "Başlayalım!" : "İlerle")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                        
                        Image(systemName: viewModel.isLastPage ? "arrow.right.circle.fill" : "chevron.right")
                            .font(.system(size: viewModel.isLastPage ? 22 : 18, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: viewModel.isLastPage
                                ? [AppColors.primary, AppColors.secondary, AppColors.purple]
                                : [Color(hex: viewModel.pages[viewModel.currentPage].color), Color(hex: viewModel.pages[viewModel.currentPage].color).opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
                    .shadow(color: Color(hex: viewModel.pages[viewModel.currentPage].color).opacity(0.4), radius: 15, x: 0, y: 8)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func handleButtonTap() {
        if viewModel.isLastPage {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                viewModel.completeOnboarding()
                onComplete()
            }
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                viewModel.goToNextPage()
            }
        }
    }
}

struct OnboardingBackgroundGradient: View {
    let pageIndex: Int
    
    private let gradients: [(colors: [Color], start: UnitPoint, end: UnitPoint)] = [
        ([Color(hex: "#E8F5E9"), Color(hex: "#C8E6C9"), Color(hex: "#F1F8E9")], .topLeading, .bottomTrailing),
        ([Color(hex: "#FFF3E0"), Color(hex: "#FFE0B2"), Color(hex: "#FFCC80")], .top, .bottom),
        ([Color(hex: "#FFFDE7"), Color(hex: "#FFF9C4"), Color(hex: "#FFECB3")], .topTrailing, .bottomLeading),
        ([Color(hex: "#E3F2FD"), Color(hex: "#BBDEFB"), Color(hex: "#90CAF9")], .leading, .trailing)
    ]
    
    var body: some View {
        LinearGradient(
            colors: gradients[min(pageIndex, gradients.count - 1)].colors,
            startPoint: gradients[min(pageIndex, gradients.count - 1)].start,
            endPoint: gradients[min(pageIndex, gradients.count - 1)].end
        )
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    @State private var iconScale: CGFloat = 0.7
    @State private var iconRotation: Double = -10
    @State private var glowOpacity: Double = 0.3
    @State private var cardOffset: CGFloat = 30
    
    private var accentColor: Color {
        Color(hex: page.color)
    }
    
    var body: some View {
        VStack(spacing: 36) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.15))
                    .frame(width: 280, height: 280)
                    .blur(radius: 40)
                    .opacity(glowOpacity)
                
                RoundedRectangle(cornerRadius: 40)
                    .fill(
                        LinearGradient(
                            colors: [
                                accentColor,
                                accentColor.opacity(0.85)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 200, height: 200)
                    .shadow(color: accentColor.opacity(0.5), radius: 25, x: 0, y: 12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 40)
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    )
                
                Image(systemName: page.icon)
                    .font(.system(size: 80, weight: .medium))
                    .foregroundColor(.white)
                    .scaleEffect(iconScale)
                    .rotationEffect(.degrees(iconRotation))
            }
            .offset(y: cardOffset)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    iconScale = 1.0
                    iconRotation = 0
                    cardOffset = 0
                }
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                    glowOpacity = 0.6
                }
            }
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .lineSpacing(6)
            }
            
            Spacer()
            Spacer()
        }
    }
}
