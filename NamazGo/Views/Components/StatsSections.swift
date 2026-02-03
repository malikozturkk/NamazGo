import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text(subtitle)
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(AppColors.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct StreakStatsSection: View {
    let longestStreak: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Streakat")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            StatCard(
                title: "En Uzun Streakat",
                value: "\(longestStreak)",
                subtitle: "gün",
                icon: "flame.fill",
                color: .orange
            )
        }
    }
}

struct PrayerStatsSection: View {
    let totalPrayers: Int
    let prayersThisWeek: Int
    let mostPrayedType: PrayerType?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Namaz")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            StatCard(
                title: "Toplam Namaz",
                value: "\(totalPrayers)",
                subtitle: "namaz",
                icon: "moon.fill",
                color: AppColors.primary
            )
            
            StatCard(
                title: "Bu Hafta",
                value: "\(prayersThisWeek)",
                subtitle: "namaz",
                icon: "calendar",
                color: AppColors.secondary
            )
            
            if let mostPrayed = mostPrayedType {
                StatCard(
                    title: "En Çok Kılınan Vakit",
                    value: mostPrayed.displayName,
                    subtitle: "namaz",
                    icon: "moon.stars.fill",
                    color: AppColors.purple
                )
            }
        }
    }
}

struct XPStatsSection: View {
    let weeklyXP: Int
    let spentXP: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("XP")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            StatCard(
                title: "Haftalık XP",
                value: "\(weeklyXP)",
                subtitle: "XP",
                icon: "star.fill",
                color: AppColors.accent
            )
            
            StatCard(
                title: "Harcanan XP",
                value: "\(spentXP)",
                subtitle: "XP",
                icon: "arrow.down.circle.fill",
                color: AppColors.teal
            )
        }
    }
}

struct LevelStatsSection: View {
    let currentLevel: Int
    let totalXP: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Level Bilgisi")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mevcut Level")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.textSecondary)
                    
                    Text("\(currentLevel)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Toplam XP")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.textSecondary)
                    
                    Text("\(totalXP)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.primary)
                }
            }
            .padding()
            .background(AppColors.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }
}

struct ProgressStatsSection: View {
    let monthlyImprovement: Double?
    let weeklyData: [(day: String, count: Int)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("İlerleme")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            if let improvement = monthlyImprovement, improvement != 0 {
                MonthlyImprovementCard(improvement: improvement)
            }
            
            WeeklyChartCard(data: weeklyData)
        }
    }
}

struct AchievementsStatsSection: View {
    let totalPrayers: Int
    let currentStreak: Int
    let currentLevel: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Başarımlar")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            VStack(spacing: 12) {
                AchievementBadge(
                    title: "İlk Namaz",
                    description: "İlk namazını tamamla",
                    icon: "star.fill",
                    isUnlocked: totalPrayers > 0,
                    progress: totalPrayers > 0 ? 1.0 : 0.0
                )
                
                AchievementBadge(
                    title: "7 Gün Streakat",
                    description: "7 gün üst üste namaz kıl",
                    icon: "flame.fill",
                    isUnlocked: currentStreak >= 7,
                    progress: min(Double(currentStreak) / 7.0, 1.0)
                )
                
                AchievementBadge(
                    title: "30 Gün Streakat",
                    description: "30 gün üst üste namaz kıl",
                    icon: "flame.fill",
                    isUnlocked: currentStreak >= 30,
                    progress: min(Double(currentStreak) / 30.0, 1.0)
                )
                
                AchievementBadge(
                    title: "Level 10",
                    description: "Level 10'a ulaş",
                    icon: "arrow.up.circle.fill",
                    isUnlocked: currentLevel >= 10,
                    progress: min(Double(currentLevel) / 10.0, 1.0)
                )
                
                AchievementBadge(
                    title: "100 Namaz",
                    description: "100 namaz tamamla",
                    icon: "moon.fill",
                    isUnlocked: totalPrayers >= 100,
                    progress: min(Double(totalPrayers) / 100.0, 1.0)
                )
            }
        }
    }
}

struct MonthlyImprovementCard: View {
    let improvement: Double
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(improvement >= 0 ? AppColors.primary.opacity(0.2) : Color.orange.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: improvement >= 0 ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: 28))
                    .foregroundColor(improvement >= 0 ? AppColors.primary : .orange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(improvement >= 0 ? "Bu ay daha istikrarlısın!" : "Geçen aya göre")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.textSecondary)
                
                Text("\(Int(abs(improvement)))% \(improvement >= 0 ? "artış" : "azalış")")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(improvement >= 0 ? AppColors.primary : .orange)
            }
            
            Spacer()
        }
        .padding()
        .background(AppColors.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct WeeklyChartCard: View {
    let data: [(day: String, count: Int)]
    
    private var maxCount: Int {
        max(data.map(\.count).max() ?? 1, 1)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Son 7 Gün")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(0..<data.count, id: \.self) { index in
                    VStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(height: max(CGFloat(data[index].count) / CGFloat(maxCount) * 80, data[index].count > 0 ? 8 : 0))
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: data.map(\.count))
                        
                        Text(data[index].day)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(AppColors.textSecondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 120)
        }
        .padding()
        .background(AppColors.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}
