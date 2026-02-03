import Foundation

class PersistenceService {
    static let shared = PersistenceService()
    
    private let userDefaults = UserDefaults.standard
    private let progressKey = "userProgress"
    private let hasCompletedOnboardingKey = "hasCompletedOnboarding"
    
    private init() {}
    
    func saveProgress(_ progress: UserProgress) {
        if let encoded = try? JSONEncoder().encode(progress) {
            userDefaults.set(encoded, forKey: progressKey)
        }
    }
    
    func loadProgress() -> UserProgress {
        guard let data = userDefaults.data(forKey: progressKey),
              let progress = try? JSONDecoder().decode(UserProgress.self, from: data) else {
            return UserProgress()
        }
        return progress
    }
    
    func setOnboardingCompleted(_ completed: Bool) {
        userDefaults.set(completed, forKey: hasCompletedOnboardingKey)
    }
    
    func hasCompletedOnboarding() -> Bool {
        return userDefaults.bool(forKey: hasCompletedOnboardingKey)
    }
    
    func resetAllData() {
        userDefaults.removeObject(forKey: progressKey)
        userDefaults.removeObject(forKey: hasCompletedOnboardingKey)
    }
}
