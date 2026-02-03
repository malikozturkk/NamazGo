import SwiftUI

struct HomeView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State private var showXPAnimation = false
    @State private var showConfetti = false
    @State private var xpGained = 0
    @State private var selectedPrayer: PrayerType?
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        StreakCard(
                            streak: viewModel.userProgress.currentStreak,
                            streakFreezeCount: viewModel.userProgress.streakFreezeCount
                        )
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        LevelCard(
                            level: viewModel.userProgress.currentLevel,
                            currentXP: viewModel.userProgress.currentLevelXP,
                            xpForNext: viewModel.userProgress.xpForNextLevel,
                            totalXP: viewModel.userProgress.totalXP
                        )
                        .padding(.horizontal)
                        
                        LeagueCard(league: viewModel.userProgress.currentLeague)
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Bugünkü Namazlar")
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.textPrimary)
                                .padding(.horizontal)
                            
                            ForEach(viewModel.todaysPrayers, id: \.self) { prayerType in
                                PrayerCard(
                                    prayerType: prayerType,
                                    isCompleted: viewModel.completedPrayersToday.contains(prayerType)
                                ) {
                                    selectedPrayer = prayerType
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(.bottom, 100)
                }
                
                if showXPAnimation {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                        
                        VStack(spacing: 20) {
                            XPAnimationView(xpGained: xpGained)
                            
                            if showConfetti {
                                ConfettiView()
                            }
                        }
                    }
                    .zIndex(1000)
                }
                
                if viewModel.showLevelUp {
                    LevelUpAnimationView(newLevel: viewModel.newLevel)
                        .zIndex(2000)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                viewModel.showLevelUp = false
                            }
                        }
                }
                
                if viewModel.showStreakIncrease {
                    StreakIncreaseAnimationView(newStreak: viewModel.newStreak)
                        .zIndex(2000)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                viewModel.showStreakIncrease = false
                            }
                        }
                }
            }
            .navigationTitle("NamazGo")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedPrayer) { prayer in
                PrayerDetailView(
                    prayerType: prayer,
                    isCompleted: viewModel.completedPrayersToday.contains(prayer),
                    onComplete: {
                        viewModel.completePrayer(prayer)
                        let earned = viewModel.lastEarnedXP
                        
                        showXPAnimation = true
                        showConfetti = true
                        xpGained = earned
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            showXPAnimation = false
                            showConfetti = false
                            selectedPrayer = nil
                        }
                        return earned
                    }
                )
            }
            .onAppear {
                viewModel.checkLeagueUpdate()
            }
        }
    }
}

struct LevelCard: View {
    let level: Int
    let currentXP: Int
    let xpForNext: Int
    let totalXP: Int
    
    @State private var starGlow: Double = 0.3
    
    var progress: Double {
        guard xpForNext > 0 else { return 1.0 }
        return Double(currentXP) / Double(xpForNext)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Level \(level)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.purple, AppColors.pink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    Text("\(totalXP) XP")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [AppColors.amber.opacity(starGlow), Color.clear],
                                center: .center,
                                startRadius: 5,
                                endRadius: 30
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "star.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.amber, AppColors.accent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .onAppear {
                    withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                        starGlow = 0.6
                    }
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [Color.gray.opacity(0.15), Color.gray.opacity(0.1)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 18)
                    
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary, AppColors.purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress, height: 18)
                        .shadow(color: AppColors.primary.opacity(0.5), radius: 8, x: 0, y: 2)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.3), Color.clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                }
            }
            .frame(height: 18)
            
            HStack {
                Text("\(currentXP) / \(xpForNext) XP")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColors.textSecondary)
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [AppColors.cardBackground, AppColors.purple.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [AppColors.purple.opacity(0.3), AppColors.pink.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
        .shadow(color: AppColors.purple.opacity(0.15), radius: 15, x: 0, y: 6)
    }
}

struct LeagueCard: View {
    let league: League
    
    @State private var trophyGlow: Double = 0.4
    
    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: league.color).opacity(trophyGlow), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 50
                        )
                    )
                    .frame(width: 100, height: 100)
                    .blur(radius: 12)
                
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: league.color),
                                Color(hex: league.color).opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: Color(hex: league.color).opacity(0.5), radius: 15, x: 0, y: 5)
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                    trophyGlow = 0.7
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(league.displayName)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hex: league.color),
                                Color(hex: league.color).opacity(0.7)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Lig")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.textSecondary)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [AppColors.cardBackground, Color(hex: league.color).opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(hex: league.color).opacity(0.4),
                            Color(hex: league.color).opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
        .shadow(color: Color(hex: league.color).opacity(0.2), radius: 15, x: 0, y: 6)
    }
}
