import SwiftUI

struct StatsView: View {
    @EnvironmentObject var viewModel: GameViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        StreakStatsSection(longestStreak: viewModel.userProgress.longestStreak)
                            .padding(.horizontal)
                            .padding(.top, 8)
                        
                        PrayerStatsSection(
                            totalPrayers: viewModel.getTotalPrayersCompleted(),
                            prayersThisWeek: viewModel.getPrayersThisWeek(),
                            mostPrayedType: viewModel.getMostPrayedType()
                        )
                        .padding(.horizontal)
                        
                        XPStatsSection(
                            weeklyXP: viewModel.userProgress.weeklyXP,
                            spentXP: viewModel.userProgress.spentXP
                        )
                        .padding(.horizontal)
                        
                        LevelStatsSection(
                            currentLevel: viewModel.userProgress.currentLevel,
                            totalXP: viewModel.userProgress.totalXP
                        )
                        .padding(.horizontal)
                        
                        ProgressStatsSection(
                            monthlyImprovement: viewModel.getMonthlyConsistencyImprovement(),
                            weeklyData: viewModel.getLast7DaysPrayerCounts()
                        )
                        .padding(.horizontal)
                        
                        AchievementsStatsSection(
                            totalPrayers: viewModel.getTotalPrayersCompleted(),
                            currentStreak: viewModel.userProgress.currentStreak,
                            currentLevel: viewModel.userProgress.currentLevel
                        )
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("İstatistikler")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
