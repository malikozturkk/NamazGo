import Foundation
import Combine

class OnboardingViewModel: ObservableObject {
    @Published var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Namaz Alışkanlığı",
            description: "Oyunlaştırılmış sistem ile namaz kılma alışkanlığı kazan",
            icon: "moon.stars.fill",
            color: "#4CAF50"
        ),
        OnboardingPage(
            title: "Streakat Sistemi",
            description: "Her gün namaz kılarak streakat'ini koru ve bonus XP kazan",
            icon: "flame.fill",
            color: "#FF6B35"
        ),
        OnboardingPage(
            title: "Level & League",
            description: "XP kazan, level atla ve liglerde yüksel",
            icon: "trophy.fill",
            color: "#FFC107"
        ),
        OnboardingPage(
            title: "Rehber & Öğren",
            description: "Abdest ve namaz rehberi ile öğrenmeye devam et",
            icon: "book.closed.fill",
            color: "#2196F3"
        )
    ]
    
    func completeOnboarding() {
        PersistenceService.shared.setOnboardingCompleted(true)
    }
    
    var isLastPage: Bool {
        currentPage == pages.count - 1
    }
    
    func goToNextPage() {
        if currentPage < pages.count - 1 {
            currentPage += 1
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    let color: String
}
