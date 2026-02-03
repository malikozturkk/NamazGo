import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var userProgress: UserProgress
    @Published var todaysPrayers: [PrayerType] = []
    @Published var completedPrayersToday: Set<PrayerType> = []
    @Published var showLevelUp: Bool = false
    @Published var newLevel: Int = 1
    @Published var showStreakIncrease: Bool = false
    @Published var newStreak: Int = 0
    @Published var lastEarnedXP: Int = 0
    @Published var showStreakRecoveryDialog: Bool = false
    @Published var streakRecoveryPreviousStreak: Int = 0
    @Published var streakRecoveryDaysMissed: Int = 0
    
    private let persistenceService = PersistenceService.shared
    private var previousLevel: Int = 1
    private var previousStreak: Int = 0
    
    init() {
        let progress = Self.repairProgress(PersistenceService.shared.loadProgress())
        self.userProgress = progress
        self.previousLevel = userProgress.currentLevel
        self.previousStreak = userProgress.currentStreak
        setupTodaysPrayers()
        checkStreak()
        updateCompletedPrayers()
    }
    
    func reloadFromPersistence() {
        let progress = Self.repairProgress(PersistenceService.shared.loadProgress())
        userProgress = progress
        previousLevel = userProgress.currentLevel
        previousStreak = userProgress.currentStreak
        setupTodaysPrayers()
        checkStreak()
        updateCompletedPrayers()
    }
    
    private static func repairProgress(_ progress: UserProgress) -> UserProgress {
        var fixed = progress
        let correctLevel = Self.calculateLevelForXP(progress.totalXP)
        let needsRepair = progress.totalXP < 0 || progress.currentLevel != correctLevel
        if progress.totalXP < 0 {
            fixed.totalXP = 0
        }
        fixed.currentLevel = Self.calculateLevelForXP(fixed.totalXP)
        if needsRepair {
            PersistenceService.shared.saveProgress(fixed)
        }
        return fixed
    }
    
    private static func calculateLevelForXP(_ totalXP: Int) -> Int {
        var level = 1
        let xp = max(0, totalXP)
        while xp >= Self.calculateTotalXPForLevel(level + 1) {
            level += 1
        }
        return max(1, level)
    }
    
    private static func calculateTotalXPForLevel(_ level: Int) -> Int {
        var totalXP = 0
        for i in 1..<level {
            totalXP += 100 + (i * 50)
        }
        return totalXP
    }
    
    private func setupTodaysPrayers() {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        let today = Date()
        
        let islamicCalendar = Calendar(identifier: .islamicCivil)
        let hijriComponents = islamicCalendar.dateComponents([.year, .month, .day], from: today)
        let hijriMonth = hijriComponents.month ?? 0
        let hijriDay = hijriComponents.day ?? 0
        
        var prayers: [PrayerType] = []
        
        if weekday == 6 {
            prayers = [.sabah, .cuma, .ikindi, .aksam, .yatsi]
        } else {
            prayers = [.sabah, .ogle, .ikindi, .aksam, .yatsi]
        }
        
        let isRamazanBayrami = hijriMonth == 10 && hijriDay == 1
        let isKurbanBayrami = hijriMonth == 12 && hijriDay == 10
        if isRamazanBayrami || isKurbanBayrami {
            prayers.append(.bayram)
        }
        
        if hijriMonth == 9 {
            prayers.append(.teravih)
        }
        
        if hijriMonth == 9 && (hijriDay == 26 || hijriDay == 27) {
            prayers.append(.kadir)
        }
        
        todaysPrayers = prayers
    }
    
    func updateCompletedPrayers() {
        let today = Calendar.current.startOfDay(for: Date())
        let completed = userProgress.completedPrayers
            .filter { Calendar.current.startOfDay(for: $0.date) == today }
            .map { $0.type }
        completedPrayersToday = Set(completed)
    }
    
    func checkStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        guard let lastDate = userProgress.lastPrayerDate else {
            return
        }
        
        let lastDay = calendar.startOfDay(for: lastDate)
        let daysDifference = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
        
        if daysDifference == 0 {
            return
        } else if daysDifference == 1 {
            return
        } else if daysDifference >= 2 {
            if userProgress.lastStreakRecoveryHandledDate == nil {
                if userProgress.currentStreak > 0 {
                    streakRecoveryPreviousStreak = userProgress.currentStreak
                    streakRecoveryDaysMissed = daysDifference
                    showStreakRecoveryDialog = true
                } else {
                    resetStreak()
                    userProgress.lastStreakRecoveryHandledDate = Date()
                    saveProgress()
                }
            }
        }
    }
    
    var streakRecoveryFreezesNeeded: Int {
        max(0, streakRecoveryDaysMissed - 1)
    }
    
    func useStreakFreezeToRecover() {
        let needed = streakRecoveryFreezesNeeded
        guard needed > 0, userProgress.streakFreezeCount >= needed else { return }
        let calendar = Calendar.current
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) else { return }
        userProgress.lastPrayerDate = yesterday
        userProgress.streakFreezeCount -= needed
        userProgress.lastStreakRecoveryHandledDate = Date()
        showStreakRecoveryDialog = false
        saveProgress()
    }
    
    func dismissStreakRecovery() {
        resetStreak()
        userProgress.lastStreakRecoveryHandledDate = Date()
        showStreakRecoveryDialog = false
        saveProgress()
    }
    
    func buyAndUseStreakFreezeForRecovery() -> Bool {
        let needed = streakRecoveryFreezesNeeded
        guard needed > 0 else { return false }
        var bought = 0
        while userProgress.streakFreezeCount < needed && buyStreakFreeze() {
            bought += 1
        }
        guard userProgress.streakFreezeCount >= needed else { return false }
        useStreakFreezeToRecover()
        return true
    }
    
    private func resetStreak() {
        if userProgress.currentStreak > userProgress.longestStreak {
            userProgress.longestStreak = userProgress.currentStreak
        }
        userProgress.currentStreak = 0
        saveProgress()
    }
    
    func completePrayer(_ type: PrayerType) {
        let prayer = Prayer(type: type, date: Date(), isCompleted: true)
        userProgress.completedPrayers.append(prayer)
        
        var xpGained = type.xpValue
        
        let streakIncreased = updateStreak()
        
        if streakIncreased {
            newStreak = userProgress.currentStreak
            showStreakIncrease = true
        }
        
        if userProgress.currentStreak > 0 {
            xpGained += userProgress.currentStreak * 2
        }
        
        if type == .sabah {
            xpGained += 20
        }
        
        if type == .yatsi {
            xpGained += 10
        }
        
        userProgress.totalXP += xpGained
        userProgress.weeklyXP += xpGained
        lastEarnedXP = xpGained
        
        checkLevelUp()
        
        updateCompletedPrayers()
        
        if hasReachedDailyGoal() {
            userProgress.lastPrayerDate = Date()
            userProgress.lastStreakRecoveryHandledDate = nil
        }
        
        saveProgress()
    }
    
    private func updateStreak() -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let oldStreak = userProgress.currentStreak
        
        if let lastDate = userProgress.lastPrayerDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            let daysDifference = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            
            if daysDifference == 0 {
                return false
            } else if daysDifference == 1 {
                userProgress.currentStreak += 1
            } else {
                if daysDifference == 2 && userProgress.streakFreezeCount > 0 {
                    userProgress.streakFreezeCount -= 1
                    userProgress.currentStreak += 1
                } else {
                    if userProgress.currentStreak > userProgress.longestStreak {
                        userProgress.longestStreak = userProgress.currentStreak
                    }
                    userProgress.currentStreak = 1
                }
            }
        } else {
            if userProgress.currentStreak == 0 {
                userProgress.currentStreak = 1
            }
        }
        
        if userProgress.currentStreak > userProgress.longestStreak {
            userProgress.longestStreak = userProgress.currentStreak
        }
        
        return userProgress.currentStreak > oldStreak
    }
    
    private func checkLevelUp() {
        let oldLevel = userProgress.currentLevel
        while userProgress.totalXP >= Self.calculateTotalXPForLevel(userProgress.currentLevel + 1) {
            userProgress.currentLevel += 1
        }
        
        if userProgress.currentLevel > oldLevel {
            newLevel = userProgress.currentLevel
            showLevelUp = true
        }
    }
    
    func checkLeagueUpdate() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastReset = calendar.startOfDay(for: userProgress.lastWeekReset)
        
        let daysDifference = calendar.dateComponents([.day], from: lastReset, to: today).day ?? 0
        
        if daysDifference >= 7 {
            updateLeague()
            userProgress.weeklyXP = 0
            userProgress.lastWeekReset = Date()
            saveProgress()
        }
    }
    
    private func updateLeague() {
        let currentLeague = userProgress.currentLeague
        let weeklyXP = userProgress.weeklyXP
        
        switch currentLeague {
        case .bronze:
            if weeklyXP >= League.silver.requiredWeeklyXP {
                userProgress.currentLeague = .silver
            }
        case .silver:
            if weeklyXP >= League.gold.requiredWeeklyXP {
                userProgress.currentLeague = .gold
            } else if weeklyXP < League.silver.requiredWeeklyXP {
                userProgress.currentLeague = .bronze
            }
        case .gold:
            if weeklyXP >= League.diamond.requiredWeeklyXP {
                userProgress.currentLeague = .diamond
            } else if weeklyXP < League.gold.requiredWeeklyXP {
                userProgress.currentLeague = .silver
            }
        case .diamond:
            if weeklyXP < League.diamond.requiredWeeklyXP {
                userProgress.currentLeague = .gold
            }
        }
    }
    
    func buyStreakFreeze() -> Bool {
        let cost = GameConstants.streakFreezeCost
        guard userProgress.totalXP >= cost else { return false }
        var updated = userProgress
        updated.totalXP = max(0, updated.totalXP - cost)
        updated.streakFreezeCount += 1
        updated.spentXP += cost
        updated.currentLevel = Self.calculateLevelForXP(updated.totalXP)
        userProgress = updated
        saveProgress()
        return true
    }
    
    func canAffordStreakFreeze() -> Bool {
        userProgress.totalXP >= GameConstants.streakFreezeCost
    }
    
    func canAffordStreakRecovery() -> Bool {
        let needed = streakRecoveryFreezesNeeded
        return needed > 0 && userProgress.totalXP >= needed * GameConstants.streakFreezeCost
    }
    
    func setDailyGoal(_ goal: DailyGoal) {
        userProgress.dailyGoal = goal
        saveProgress()
    }
    
    func hasReachedDailyGoal() -> Bool {
        let required = userProgress.dailyGoal.rawValue
        let dailyFive: Set<PrayerType> = [.sabah, .ogle, .ikindi, .aksam, .yatsi, .cuma]
        let todaysDaily = Set(todaysPrayers).intersection(dailyFive)
        let completedDaily = completedPrayersToday.intersection(todaysDaily)
        return completedDaily.count >= min(required, todaysDaily.count)
    }
    
    private func saveProgress() {
        persistenceService.saveProgress(userProgress)
    }
    
    func getTotalPrayersCompleted() -> Int {
        return userProgress.completedPrayers.count
    }
    
    func getPrayersThisWeek() -> Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return userProgress.completedPrayers.filter { $0.date >= weekAgo }.count
    }
    
    func getMostPrayedType() -> PrayerType? {
        let farzTypes: [PrayerType] = [.sabah, .ogle, .ikindi, .aksam, .yatsi]
        var counts: [PrayerType: Int] = [:]
        for prayer in userProgress.completedPrayers where farzTypes.contains(prayer.type) {
            counts[prayer.type, default: 0] += 1
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }
    
    func getMonthlyConsistencyImprovement() -> Double? {
        let calendar = Calendar.current
        let now = Date()
        guard let thisMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now)),
              let lastMonthStart = calendar.date(byAdding: .month, value: -1, to: thisMonthStart) else { return nil }
        
        let thisMonthPrayers = userProgress.completedPrayers.filter { $0.date >= thisMonthStart }
        let lastMonthPrayers = userProgress.completedPrayers.filter { $0.date >= lastMonthStart && $0.date < thisMonthStart }
        
        let thisMonthDays = Set(thisMonthPrayers.map { calendar.startOfDay(for: $0.date) })
        let lastMonthDays = Set(lastMonthPrayers.map { calendar.startOfDay(for: $0.date) })
        
        let thisMonthDayCount = thisMonthDays.count
        let lastMonthDayCount = lastMonthDays.count
        
        guard lastMonthDayCount > 0 else { return nil }
        let improvement = (Double(thisMonthDayCount) - Double(lastMonthDayCount)) / Double(lastMonthDayCount) * 100
        return improvement
    }
    
    func getLast7DaysPrayerCounts() -> [(day: String, count: Int)] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        formatter.locale = Locale(identifier: "tr_TR")
        
        var result: [(day: String, count: Int)] = []
        for i in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: Date()) else { continue }
            let dayStart = calendar.startOfDay(for: date)
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
            let count = userProgress.completedPrayers.filter { $0.date >= dayStart && $0.date < dayEnd }.count
            result.append((formatter.string(from: date), count))
        }
        return result
    }
}
