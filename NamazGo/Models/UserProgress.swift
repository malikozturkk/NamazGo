import Foundation

enum DailyGoal: Int, CaseIterable, Codable {
    case one = 1
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    
    var displayName: String {
        switch self {
        case .one: return "1 namaz"
        case .two: return "2 namaz"
        case .three: return "3 namaz"
        case .four: return "4 namaz"
        case .five: return "5 vakit"
        }
    }
}

struct UserProgress: Codable {
    var totalXP: Int
    var currentLevel: Int
    var currentStreak: Int
    var longestStreak: Int
    var streakFreezeCount: Int
    var lastPrayerDate: Date?
    var completedPrayers: [Prayer]
    var currentLeague: League
    var weeklyXP: Int
    var lastWeekReset: Date
    var dailyGoal: DailyGoal
    var spentXP: Int
    var lastStreakRecoveryHandledDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case totalXP, currentLevel, currentStreak, longestStreak, streakFreezeCount
        case lastPrayerDate, completedPrayers, currentLeague, weeklyXP, lastWeekReset, dailyGoal, spentXP
        case lastStreakRecoveryHandledDate
    }
    
    init() {
        self.totalXP = 0
        self.currentLevel = 1
        self.currentStreak = 0
        self.longestStreak = 0
        self.streakFreezeCount = 1
        self.lastPrayerDate = nil
        self.completedPrayers = []
        self.currentLeague = .bronze
        self.weeklyXP = 0
        self.lastWeekReset = Date()
        self.dailyGoal = .one
        self.spentXP = 0
        self.lastStreakRecoveryHandledDate = nil
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        totalXP = try container.decode(Int.self, forKey: .totalXP)
        currentLevel = try container.decode(Int.self, forKey: .currentLevel)
        currentStreak = try container.decode(Int.self, forKey: .currentStreak)
        longestStreak = try container.decode(Int.self, forKey: .longestStreak)
        streakFreezeCount = try container.decode(Int.self, forKey: .streakFreezeCount)
        lastPrayerDate = try container.decodeIfPresent(Date.self, forKey: .lastPrayerDate)
        completedPrayers = try container.decode([Prayer].self, forKey: .completedPrayers)
        currentLeague = try container.decode(League.self, forKey: .currentLeague)
        weeklyXP = try container.decode(Int.self, forKey: .weeklyXP)
        lastWeekReset = try container.decode(Date.self, forKey: .lastWeekReset)
        dailyGoal = try container.decodeIfPresent(DailyGoal.self, forKey: .dailyGoal) ?? .one
        spentXP = try container.decodeIfPresent(Int.self, forKey: .spentXP) ?? 0
        lastStreakRecoveryHandledDate = try container.decodeIfPresent(Date.self, forKey: .lastStreakRecoveryHandledDate)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(totalXP, forKey: .totalXP)
        try container.encode(currentLevel, forKey: .currentLevel)
        try container.encode(currentStreak, forKey: .currentStreak)
        try container.encode(longestStreak, forKey: .longestStreak)
        try container.encode(streakFreezeCount, forKey: .streakFreezeCount)
        try container.encodeIfPresent(lastPrayerDate, forKey: .lastPrayerDate)
        try container.encode(completedPrayers, forKey: .completedPrayers)
        try container.encode(currentLeague, forKey: .currentLeague)
        try container.encode(weeklyXP, forKey: .weeklyXP)
        try container.encode(lastWeekReset, forKey: .lastWeekReset)
        try container.encode(dailyGoal, forKey: .dailyGoal)
        try container.encode(spentXP, forKey: .spentXP)
        try container.encodeIfPresent(lastStreakRecoveryHandledDate, forKey: .lastStreakRecoveryHandledDate)
    }
    
    var xpForNextLevel: Int {
        let baseXP = 100
        return baseXP + (currentLevel * 50)
    }
    
    var currentLevelXP: Int {
        let xpNeededForCurrentLevel = Self.xpRequiredToReachLevel(currentLevel)
        return max(0, totalXP - xpNeededForCurrentLevel)
    }
    
    static func xpRequiredToReachLevel(_ level: Int) -> Int {
        guard level > 1 else { return 0 }
        var total = 0
        for i in 1..<level {
            total += 100 + (i * 50)
        }
        return total
    }
}

enum League: String, CaseIterable, Codable {
    case bronze = "Bronz"
    case silver = "Gümüş"
    case gold = "Altın"
    case diamond = "Elmas"
    
    var displayName: String { rawValue }
    
    var color: String {
        switch self {
        case .bronze: return "#CD7F32"
        case .silver: return "#C0C0C0"
        case .gold: return "#FFD700"
        case .diamond: return "#B9F2FF"
        }
    }
    
    var requiredWeeklyXP: Int {
        switch self {
        case .bronze: return 0
        case .silver: return 200
        case .gold: return 500
        case .diamond: return 1000
        }
    }
}
