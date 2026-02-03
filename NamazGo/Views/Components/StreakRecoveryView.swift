import SwiftUI

struct StreakRecoveryView: View {
    @ObservedObject var viewModel: GameViewModel
    let onDismiss: () -> Void
    
    private var freezeCount: Int { viewModel.userProgress.streakFreezeCount }
    private var previousStreak: Int { viewModel.streakRecoveryPreviousStreak }
    private var freezesNeeded: Int { viewModel.streakRecoveryFreezesNeeded }
    private var daysMissed: Int { viewModel.streakRecoveryDaysMissed }
    private var hasEnoughFreeze: Bool { freezeCount >= freezesNeeded }
    private var canAffordRecovery: Bool { viewModel.canAffordStreakRecovery() }
    private var totalXPCost: Int { freezesNeeded * GameConstants.streakFreezeCost }
    
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.accent.opacity(0.3), AppColors.amber.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: "flame.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppColors.accent, AppColors.amber],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .padding(.top, 8)
            
            Text("Streak Sıfırlandı!")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.textPrimary)
            
            Text(messageText)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                Button(action: {
                    viewModel.useStreakFreezeToRecover()
                    onDismiss()
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: "snowflake")
                        Text(hasEnoughFreeze ? "Streak Freeze Kullan (\(freezesNeeded) hak)" : "Streak Freeze Kullan (\(freezeCount)/\(freezesNeeded) hak)")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        hasEnoughFreeze
                            ? LinearGradient(colors: [AppColors.teal, AppColors.secondary], startPoint: .leading, endPoint: .trailing)
                            : LinearGradient(colors: [Color.gray.opacity(0.5), Color.gray.opacity(0.4)], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(14)
                }
                .disabled(!hasEnoughFreeze)
                
                Button(action: {
                    if viewModel.buyAndUseStreakFreezeForRecovery() {
                        onDismiss()
                    }
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: "star.fill")
                        Text("XP ile Satın Al (\(totalXPCost) XP)")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        canAffordRecovery
                            ? LinearGradient(colors: [AppColors.amber, AppColors.accent], startPoint: .leading, endPoint: .trailing)
                            : LinearGradient(colors: [Color.gray.opacity(0.5), Color.gray.opacity(0.4)], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(14)
                }
                .disabled(!canAffordRecovery)
                
                if !canAffordRecovery && !hasEnoughFreeze {
                    Text("Yeterli XP yok (\(viewModel.userProgress.totalXP) / \(totalXPCost))")
                        .font(.system(size: 12))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Button(action: {
                    viewModel.dismissStreakRecovery()
                    onDismiss()
                }) {
                    Text("Kabul Et")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity)
        .background(AppColors.cardBackground)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
        .padding(.horizontal, 24)
    }
    
    private var messageText: String {
        let daysText = streakRecoveryDaysText
        if hasEnoughFreeze {
            return "\(daysText) Streak'in sıfırlandı ancak \(freezesNeeded) adet Streak Freeze ile \(previousStreak) günlük streak'ini geri getirebilirsin."
        } else if freezeCount > 0 {
            return "\(daysText) Streak'in sıfırlandı. \(freezesNeeded) freeze gerekli, \(freezeCount) hakkın var. XP ile satın alarak tamamlayabilirsin."
        } else {
            return "\(daysText) Streak'in sıfırlandı. \(freezesNeeded) adet Streak Freeze gerekli. XP ile satın alarak \(previousStreak) günlük streak'ini geri getirebilirsin."
        }
    }
    
    private var streakRecoveryDaysText: String {
        if daysMissed == 2 {
            return "1 gün uygulamaya girmedin. "
        } else {
            return "\(daysMissed - 1) gün uygulamaya girmedin. "
        }
    }
}
