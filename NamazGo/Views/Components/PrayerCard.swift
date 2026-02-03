import SwiftUI

struct PrayerCard: View {
    let prayerType: PrayerType
    let isCompleted: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var iconScale: CGFloat = 1.0
    
    private var prayerEmoji: String {
        switch prayerType {
        case .sabah: return "🌅"
        case .ogle: return "☀️"
        case .ikindi: return "🌤"
        case .aksam: return "🌆"
        case .yatsi: return "🌙"
        case .cuma: return "🕌"
        case .bayram: return "🎉"
        case .teravih: return "✨"
        case .kadir: return "⭐"
        }
    }
    
    var body: some View {
        Button(action: {
            action()
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                iconScale = 0.9
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    iconScale = 1.0
                }
            }
        }) {
            HStack(spacing: 16) {
                ZStack {
                    if isCompleted {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 70, height: 70)
                            .shadow(color: AppColors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                    } else {
                        Circle()
                            .fill(
                                AppColors.prayerGradient(for: prayerType)
                            )
                            .frame(width: 70, height: 70)
                            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                    }
                    
                    Image(systemName: isCompleted ? "checkmark.circle.fill" : "moon.stars.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                        .scaleEffect(iconScale)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(prayerType.displayName)
                            .font(AppFonts.headline)
                            .foregroundColor(AppColors.textPrimary)
                        if !isCompleted {
                            Text(prayerEmoji)
                                .font(.system(size: 18))
                        }
                    }
                    
                    Text(isCompleted ? "Tamamlandı ✓" : "\(prayerType.rekats.total) Rekat • Hazır")
                        .font(AppFonts.caption)
                        .foregroundColor(isCompleted ? AppColors.primary : AppColors.textSecondary)
                }
                
                Spacer()
                
                if !isCompleted {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 14))
                        Text("\(prayerType.xpValue)")
                            .font(AppFonts.caption)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            colors: [AppColors.accent, AppColors.amber],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: AppColors.accent.opacity(0.3), radius: 4, x: 0, y: 2)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(AppColors.primary)
                        .shadow(color: AppColors.primary.opacity(0.3), radius: 4, x: 0, y: 2)
                }
            }
            .padding(20)
            .background(
                Group {
                    if isCompleted {
                        LinearGradient(
                            colors: [AppColors.primary.opacity(0.1), AppColors.secondary.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        LinearGradient(
                            colors: [AppColors.cardBackground, AppColors.cardBackground],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        isCompleted ?
                        LinearGradient(
                            colors: [AppColors.primary.opacity(0.5), AppColors.secondary.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.clear, Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isCompleted ? 2 : 0
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}
