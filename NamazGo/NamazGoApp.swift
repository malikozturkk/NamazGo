import SwiftUI

@main
struct NamazGoApp: App {
    init() {
        NotificationService.shared.requestAuthorization()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

extension Notification.Name {
    static let appDidReset = Notification.Name("appDidReset")
}

struct RootView: View {
    @State private var hasCompletedOnboarding = PersistenceService.shared.hasCompletedOnboarding()
    @StateObject private var gameViewModel = GameViewModel()
    
    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
                    .environmentObject(gameViewModel)
            } else {
                OnboardingView(
                    viewModel: OnboardingViewModel(),
                    onComplete: {
                        PersistenceService.shared.setOnboardingCompleted(true)
                        hasCompletedOnboarding = true
                    }
                )
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .appDidReset)) { _ in
            hasCompletedOnboarding = false
            gameViewModel.reloadFromPersistence()
        }
    }
}
